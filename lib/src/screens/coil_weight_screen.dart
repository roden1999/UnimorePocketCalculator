import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/app_models.dart';
import '../services/calculation_service.dart';
import '../services/record_service.dart';
import '../services/unit_service.dart';
import '../state/app_controller.dart';
import '../widgets/calculator_widgets.dart';

class CoilWeightScreen extends StatefulWidget {
  const CoilWeightScreen({super.key});

  @override
  State<CoilWeightScreen> createState() => _CoilWeightScreenState();
}

class _CoilWeightScreenState extends State<CoilWeightScreen> {
  final _outside = TextEditingController();
  final _inside = TextEditingController();
  final _width = TextEditingController();
  final _customDensity = TextEditingController(text: '7.85');
  double _resultKg = 0;
  int _materialIndex = 0;
  UnitSystem? _lastUnits;

  double get _density => _materialIndex == materialOptions.length - 1
      ? double.tryParse(_customDensity.text) ?? 7.85
      : materialOptions[_materialIndex].density;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final units = AppScope.of(context).unitSystem;
    if (_lastUnits != null && _lastUnits != units) {
      for (final controller in [_outside, _inside, _width]) {
        final value = double.tryParse(controller.text);
        if (value == null) continue;
        controller.text = NumberFormat('0.####').format(
          UnitService.lengthFromMm(
            UnitService.lengthToMm(value, _lastUnits!),
            units,
          ),
        );
      }
      _compute(reportError: false);
    }
    _lastUnits = units;
  }

  @override
  void dispose() {
    _outside.dispose();
    _inside.dispose();
    _width.dispose();
    _customDensity.dispose();
    super.dispose();
  }

  double _readMm(TextEditingController controller, UnitSystem units) =>
      UnitService.lengthToMm(
        double.tryParse(controller.text.replaceAll(',', '')) ?? 0,
        units,
      );

  void _compute({bool reportError = true}) {
    try {
      final units = AppScope.of(context, listen: false).unitSystem;
      final outside = _readMm(_outside, units);
      final inside = _readMm(_inside, units);
      final width = _readMm(_width, units);
      if (!reportError && (outside == 0 || width == 0)) {
        setState(() => _resultKg = 0);
        return;
      }
      setState(() {
        _resultKg = CalculationService.coilWeight(
          outsideDiameter: outside,
          insideDiameter: inside,
          width: width,
          density: _density,
        );
      });
    } catch (error) {
      if (reportError) showCalculationError(context, error);
    }
  }

  @override
  Widget build(BuildContext context) {
    final units = AppScope.of(context).unitSystem;
    final unit = UnitService.lengthUnit(units);
    final result = UnitService.weightFromKg(_resultKg, units);
    return Scaffold(
      appBar: AppBar(title: const Text('Coil Weight')),
      body: SafeArea(
        child: ResponsivePage(
          child: ListView(
            padding: const EdgeInsets.all(18),
            children: [
              const CalculatorPageIntro(
                title: 'Coil estimator',
                description: 'Calculate coil weight using your preferred material and measurement system.',
              ),
              const SizedBox(height: 18),
              ResultPanel(
                title: 'Coil Weight',
                value: result,
                unit: UnitService.weightUnit(units),
                icon: Icons.donut_large_rounded,
              ),
              const SizedBox(height: 18),
              InputsCard(
                footer: MaterialDensitySelector(
                  selectedIndex: _materialIndex,
                  customDensityController: _customDensity,
                  onChanged: (index) {
                    setState(() => _materialIndex = index);
                    _compute(reportError: false);
                  },
                ),
                children: [
                  NumericInput(
                    controller: _outside,
                    label: 'Outside diameter',
                    unit: unit,
                    icon: Icons.radio_button_unchecked_rounded,
                    onChanged: (_) => _compute(reportError: false),
                  ),
                  NumericInput(
                    controller: _inside,
                    label: 'Inside diameter',
                    unit: unit,
                    icon: Icons.adjust_rounded,
                    onChanged: (_) => _compute(reportError: false),
                  ),
                  NumericInput(
                    controller: _width,
                    label: 'Coil width',
                    unit: unit,
                    onChanged: (_) => _compute(reportError: false),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  ActionChip(
                    label: const Text('1000 × 500 × 1200 mm'),
                    onPressed: () => _preset(1000, 500, 1200, units),
                  ),
                  ActionChip(
                    label: const Text('48 × 20 × 48 in'),
                    onPressed: () => _preset(1219.2, 508, 1219.2, units),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              CalculatorActions(
                onClear: () {
                  _outside.clear();
                  _inside.clear();
                  _width.clear();
                  setState(() => _resultKg = 0);
                },
                onCompute: _compute,
              ),
              const SizedBox(height: 12),
              ResultTools(
                enabled: _resultKg > 0,
                recordBuilder: (project) => RecordService.create(
                  title: 'Coil Weight',
                  category: 'Metal',
                  project: project,
                  summary:
                      '${NumberFormat('#,##0.00').format(result)} ${UnitService.weightUnit(units)}',
                  details: {
                    'Outside diameter': '${_outside.text} $unit',
                    'Inside diameter': '${_inside.text} $unit',
                    'Coil width': '${_width.text} $unit',
                    'Material': materialOptions[_materialIndex].name,
                    'Density': '${_density.toStringAsFixed(2)} g/cm³',
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _preset(
    double outsideMm,
    double insideMm,
    double widthMm,
    UnitSystem units,
  ) {
    final values = [outsideMm, insideMm, widthMm];
    final controllers = [_outside, _inside, _width];
    for (var index = 0; index < values.length; index++) {
      controllers[index].text = NumberFormat('0.###')
          .format(UnitService.lengthFromMm(values[index], units));
    }
    _compute();
  }
}
