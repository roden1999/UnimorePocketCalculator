import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/app_models.dart';
import '../services/calculation_service.dart';
import '../services/record_service.dart';
import '../services/unit_service.dart';
import '../state/app_controller.dart';
import '../widgets/calculator_widgets.dart';

enum MaterialShape { plate, roundBar, squareBar, pipe, angle, channel }

class MaterialShapesScreen extends StatefulWidget {
  const MaterialShapesScreen({super.key});

  @override
  State<MaterialShapesScreen> createState() => _MaterialShapesScreenState();
}

class _MaterialShapesScreenState extends State<MaterialShapesScreen> {
  final _length = TextEditingController(text: '6000');
  final _a = TextEditingController();
  final _b = TextEditingController();
  final _c = TextEditingController();
  final _d = TextEditingController();
  final _customDensity = TextEditingController(text: '7.85');
  MaterialShape _shape = MaterialShape.plate;
  int _materialIndex = 0;
  double _resultKg = 0;
  UnitSystem? _lastUnits;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final units = AppScope.of(context).unitSystem;
    if (_lastUnits == null && units == UnitSystem.imperial) {
      _length.text = NumberFormat('0.###')
          .format(UnitService.lengthFromMm(6000, units));
    }
    if (_lastUnits != null && _lastUnits != units) {
      for (final controller in [_length, _a, _b, _c, _d]) {
        final value = double.tryParse(controller.text);
        if (value == null) continue;
        final mm = UnitService.lengthToMm(value, _lastUnits!);
        controller.text = NumberFormat('0.###')
            .format(UnitService.lengthFromMm(mm, units));
      }
      _compute();
    }
    _lastUnits = units;
  }

  @override
  void dispose() {
    for (final controller in [_length, _a, _b, _c, _d, _customDensity]) {
      controller.dispose();
    }
    super.dispose();
  }

  String get _shapeName => switch (_shape) {
    MaterialShape.plate => 'Sheet / flat bar',
    MaterialShape.roundBar => 'Round bar',
    MaterialShape.squareBar => 'Square bar',
    MaterialShape.pipe => 'Pipe / tube',
    MaterialShape.angle => 'Angle bar',
    MaterialShape.channel => 'Channel',
  };

  double get _density {
    if (_materialIndex == materialOptions.length - 1) {
      return double.tryParse(_customDensity.text) ?? 7.85;
    }
    return materialOptions[_materialIndex].density;
  }

  double _readMm(TextEditingController controller, UnitSystem units) =>
      UnitService.lengthToMm(
        double.tryParse(controller.text.replaceAll(',', '')) ?? 0,
        units,
      );

  void _compute() {
    final units = AppScope.of(context, listen: false).unitSystem;
    final a = _readMm(_a, units);
    final b = _readMm(_b, units);
    final c = _readMm(_c, units);
    final d = _readMm(_d, units);
    final double area = switch (_shape) {
      MaterialShape.plate => a * b,
      MaterialShape.roundBar => math.pi * a * a / 4,
      MaterialShape.squareBar => a * a,
      MaterialShape.pipe => math.pi * math.max(0.0, a * a - b * b) / 4,
      MaterialShape.angle => c * math.max(0.0, a + b - c),
      MaterialShape.channel => math.max(0.0, (a - 2 * d) * c + 2 * b * d),
    };
    setState(() {
      _resultKg = CalculationService.profileWeight(
        crossSectionAreaMm2: area,
        lengthMm: _readMm(_length, units),
        density: _density,
      );
    });
  }

  void _changeShape(MaterialShape value) {
    for (final controller in [_a, _b, _c, _d]) {
      controller.clear();
    }
    setState(() {
      _shape = value;
      _resultKg = 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    final units = AppScope.of(context).unitSystem;
    final lengthUnit = UnitService.lengthUnit(units);
    final result = UnitService.weightFromKg(_resultKg, units);
    return Scaffold(
      appBar: AppBar(title: const Text('Material Shapes')),
      body: SafeArea(
        child: ResponsivePage(
          child: ListView(
            padding: const EdgeInsets.all(18),
            children: [
              const CalculatorPageIntro(
                title: 'Profile weight calculator',
                description: 'Estimate six common metal profiles using material-specific density.',
              ),
              const SizedBox(height: 18),
              ResultPanel(
                title: '$_shapeName weight',
                value: result,
                unit: UnitService.weightUnit(units),
                icon: Icons.view_in_ar_rounded,
              ),
              const SizedBox(height: 18),
              DropdownButtonFormField<MaterialShape>(
                initialValue: _shape,
                decoration: const InputDecoration(
                  labelText: 'Profile shape',
                  prefixIcon: Icon(Icons.category_rounded),
                ),
                items: [
                  for (final shape in MaterialShape.values)
                    DropdownMenuItem(
                      value: shape,
                      child: Text(_nameFor(shape)),
                    ),
                ],
                onChanged: (value) {
                  if (value != null) _changeShape(value);
                },
              ),
              const SizedBox(height: 14),
              InputsCard(
                footer: MaterialDensitySelector(
                  selectedIndex: _materialIndex,
                  customDensityController: _customDensity,
                  onChanged: (index) {
                    setState(() => _materialIndex = index);
                    _compute();
                  },
                ),
                children: [
                  NumericInput(
                    controller: _length,
                    label: 'Material length',
                    unit: lengthUnit,
                    onChanged: (_) => _compute(),
                  ),
                  ..._dimensionInputs(lengthUnit),
                ],
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  ActionChip(
                    label: const Text('6 m'),
                    onPressed: () => _preset(6000),
                  ),
                  ActionChip(
                    label: const Text('12 ft'),
                    onPressed: () => _preset(3657.6),
                  ),
                  ActionChip(
                    label: const Text('20 ft'),
                    onPressed: () => _preset(6096),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              CalculatorActions(
                onClear: () {
                  for (final controller in [_a, _b, _c, _d]) {
                    controller.clear();
                  }
                  setState(() => _resultKg = 0);
                },
                onCompute: _compute,
              ),
              const SizedBox(height: 12),
              ResultTools(
                enabled: _resultKg > 0,
                recordBuilder: (project) => RecordService.create(
                  title: '$_shapeName Weight',
                  category: 'Material shape',
                  project: project,
                  summary:
                      '${NumberFormat('#,##0.00').format(result)} ${UnitService.weightUnit(units)}',
                  details: {
                    'Shape': _shapeName,
                    'Material': materialOptions[_materialIndex].name,
                    'Density': '${_density.toStringAsFixed(2)} g/cm³',
                    'Length': '${_length.text} $lengthUnit',
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _dimensionInputs(String unit) {
    final fields = switch (_shape) {
      MaterialShape.plate => [(_a, 'Width'), (_b, 'Thickness')],
      MaterialShape.roundBar => [(_a, 'Diameter')],
      MaterialShape.squareBar => [(_a, 'Side')],
      MaterialShape.pipe => [(_a, 'Outside diameter'), (_b, 'Inside diameter')],
      MaterialShape.angle => [(_a, 'Leg A'), (_b, 'Leg B'), (_c, 'Thickness')],
      MaterialShape.channel => [
        (_a, 'Overall height'),
        (_b, 'Flange width'),
        (_c, 'Web thickness'),
        (_d, 'Flange thickness'),
      ],
    };
    return [
      for (final field in fields)
        NumericInput(
          controller: field.$1,
          label: field.$2,
          unit: unit,
          onChanged: (_) => _compute(),
        ),
    ];
  }

  void _preset(double mm) {
    final units = AppScope.of(context, listen: false).unitSystem;
    _length.text = NumberFormat('0.###')
        .format(UnitService.lengthFromMm(mm, units));
    _compute();
  }

  String _nameFor(MaterialShape shape) => switch (shape) {
    MaterialShape.plate => 'Sheet / flat bar',
    MaterialShape.roundBar => 'Round bar',
    MaterialShape.squareBar => 'Square bar',
    MaterialShape.pipe => 'Pipe / tube',
    MaterialShape.angle => 'Angle bar',
    MaterialShape.channel => 'Channel',
  };
}
