import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/app_models.dart';
import '../services/calculation_service.dart';
import '../services/record_service.dart';
import '../services/unit_service.dart';
import '../state/app_controller.dart';
import '../widgets/calculator_widgets.dart';

enum MetalValue { weight, length, width, thickness }

class MetalCalculatorScreen extends StatefulWidget {
  const MetalCalculatorScreen({
    required this.kind,
    this.initialThicknessMm,
    super.key,
  });

  final MetalValue kind;
  final double? initialThicknessMm;

  @override
  State<MetalCalculatorScreen> createState() => _MetalCalculatorScreenState();
}

class _MetalCalculatorScreenState extends State<MetalCalculatorScreen> {
  final _first = TextEditingController();
  final _second = TextEditingController();
  final _third = TextEditingController();
  final _commercial = TextEditingController();
  final _customDensity = TextEditingController(text: '7.85');
  double _resultBase = 0;
  int _materialIndex = 0;
  UnitSystem? _lastUnits;
  bool _appliedGauge = false;

  String get _title => switch (widget.kind) {
    MetalValue.weight => 'Weight',
    MetalValue.length => 'Length',
    MetalValue.width => 'Width',
    MetalValue.thickness => 'Thickness',
  };

  List<String> get _fieldNames => switch (widget.kind) {
    MetalValue.weight => ['Length', 'Width', 'Thickness'],
    MetalValue.length => ['Weight', 'Width', 'Thickness'],
    MetalValue.width => ['Weight', 'Length', 'Thickness'],
    MetalValue.thickness => ['Weight', 'Length', 'Width'],
  };

  double get _density => _materialIndex == materialOptions.length - 1
      ? double.tryParse(_customDensity.text) ?? 7.85
      : materialOptions[_materialIndex].density;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final units = AppScope.of(context).unitSystem;
    if (_lastUnits != null && _lastUnits != units) _convertFields(units);
    _lastUnits = units;
    if (!_appliedGauge && widget.initialThicknessMm != null) {
      _appliedGauge = true;
      final index = _fieldNames.indexOf('Thickness');
      if (index >= 0) {
        [_first, _second, _third][index].text = NumberFormat(
          '0.####',
        ).format(UnitService.lengthFromMm(widget.initialThicknessMm!, units));
      }
    }
  }

  @override
  void dispose() {
    for (final controller in [
      _first,
      _second,
      _third,
      _commercial,
      _customDensity,
    ]) {
      controller.dispose();
    }
    super.dispose();
  }

  double _read(TextEditingController controller) =>
      double.tryParse(controller.text.trim().replaceAll(',', '')) ?? 0;

  double _fieldBase(
    TextEditingController controller,
    String name,
    UnitSystem units,
  ) => name == 'Weight'
      ? UnitService.weightToKg(_read(controller), units)
      : UnitService.lengthToMm(_read(controller), units);

  void _compute({bool reportError = true}) {
    try {
      final units = AppScope.of(context, listen: false).unitSystem;
      final names = _fieldNames;
      final a = _fieldBase(_first, names[0], units);
      final b = _fieldBase(_second, names[1], units);
      final c = _fieldBase(_third, names[2], units);
      if (a < 0 || b < 0 || c < 0) {
        throw const FormatException('Values cannot be negative.');
      }
      if (!reportError && (a == 0 || b == 0 || c == 0)) {
        setState(() => _resultBase = 0);
        return;
      }
      final value = switch (widget.kind) {
        MetalValue.weight => CalculationService.weight(
          length: a,
          width: b,
          thickness: c,
          density: _density,
        ),
        MetalValue.length => CalculationService.length(
          weight: a,
          width: b,
          thickness: c,
          density: _density,
        ),
        MetalValue.width => CalculationService.width(
          weight: a,
          length: b,
          thickness: c,
          density: _density,
        ),
        MetalValue.thickness => CalculationService.thickness(
          weight: a,
          length: b,
          width: c,
          density: _density,
        ),
      };
      setState(() => _resultBase = value);
    } catch (error) {
      if (reportError) showCalculationError(context, error);
    }
  }

  void _clear() {
    for (final controller in [_first, _second, _third, _commercial]) {
      controller.clear();
    }
    setState(() => _resultBase = 0);
  }

  double _displayResult(UnitSystem units) => widget.kind == MetalValue.weight
      ? UnitService.weightFromKg(_resultBase, units)
      : UnitService.lengthFromMm(_resultBase, units);

  String _resultUnit(UnitSystem units) => widget.kind == MetalValue.weight
      ? UnitService.weightUnit(units)
      : UnitService.lengthUnit(units);

  @override
  Widget build(BuildContext context) {
    final units = AppScope.of(context).unitSystem;
    final names = _fieldNames;
    final controllers = [_first, _second, _third];
    final result = _displayResult(units);
    return Scaffold(
      appBar: AppBar(title: Text('$_title Calculator')),
      body: SafeArea(
        child: ResponsivePage(
          child: ListView(
            padding: const EdgeInsets.all(18),
            children: [
              CalculatorPageIntro(
                title: 'Calculate ${_title.toLowerCase()}',
                description:
                    'Use ${units.name} measurements and a material-specific density to solve for ${_title.toLowerCase()}.',
              ),
              const SizedBox(height: 18),
              ResultPanel(
                title: _title,
                value: result,
                unit: _resultUnit(units),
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
                  for (var index = 0; index < 3; index++)
                    NumericInput(
                      controller: controllers[index],
                      label: names[index],
                      unit: names[index] == 'Weight'
                          ? UnitService.weightUnit(units)
                          : UnitService.lengthUnit(units),
                      icon: names[index] == 'Weight'
                          ? Icons.monitor_weight_rounded
                          : Icons.straighten_rounded,
                      onChanged: (_) => _compute(reportError: false),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              _presets(units),
              const SizedBox(height: 16),
              CalculatorActions(onClear: _clear, onCompute: _compute),
              const SizedBox(height: 12),
              ResultTools(
                enabled: _resultBase > 0,
                recordBuilder: (project) => _record(project, units),
              ),
              if (widget.kind == MetalValue.length) ...[
                const SizedBox(height: 22),
                _commercialLengths(units),
              ],
              if (widget.kind == MetalValue.weight) ...[
                const SizedBox(height: 22),
                _commercialWeight(units),
              ],
            ],
          ),
        ),
      ),
    );
  }

  CalculationRecord _record(String project, UnitSystem units) {
    final controllers = [_first, _second, _third];
    final names = _fieldNames;
    return RecordService.create(
      title: '$_title Calculator',
      category: 'Metal',
      project: project,
      summary:
          '${NumberFormat('#,##0.00').format(_displayResult(units))} ${_resultUnit(units)}',
      details: {
        for (var index = 0; index < names.length; index++)
          names[index]:
              '${controllers[index].text} ${names[index] == 'Weight' ? UnitService.weightUnit(units) : UnitService.lengthUnit(units)}',
        'Material': materialOptions[_materialIndex].name,
        'Density': '${_density.toStringAsFixed(2)} g/cm³',
      },
    );
  }

  Widget _presets(UnitSystem units) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        const Padding(
          padding: EdgeInsets.only(right: 3),
          child: Chip(
            avatar: Icon(Icons.auto_awesome_rounded, size: 17),
            label: Text('Presets'),
          ),
        ),
        ActionChip(
          label: const Text('4 × 8 ft'),
          onPressed: () => _applySheetPreset(1219.2, 2438.4, units),
        ),
        ActionChip(
          label: const Text('4 × 10 ft'),
          onPressed: () => _applySheetPreset(1219.2, 3048, units),
        ),
        ActionChip(
          label: const Text('5 × 10 ft'),
          onPressed: () => _applySheetPreset(1524, 3048, units),
        ),
      ],
    );
  }

  void _applySheetPreset(double widthMm, double lengthMm, UnitSystem units) {
    final names = _fieldNames;
    final controllers = [_first, _second, _third];
    for (var index = 0; index < names.length; index++) {
      final mm = names[index] == 'Length'
          ? lengthMm
          : names[index] == 'Width'
          ? widthMm
          : null;
      if (mm != null) {
        controllers[index].text = NumberFormat('0.###')
            .format(UnitService.lengthFromMm(mm, units));
      }
    }
    _compute(reportError: false);
  }

  void _convertFields(UnitSystem units) {
    final names = _fieldNames;
    final controllers = [_first, _second, _third];
    for (var index = 0; index < names.length; index++) {
      final value = double.tryParse(controllers[index].text);
      if (value == null) continue;
      final converted = names[index] == 'Weight'
          ? UnitService.weightFromKg(
              UnitService.weightToKg(value, _lastUnits!),
              units,
            )
          : UnitService.lengthFromMm(
              UnitService.lengthToMm(value, _lastUnits!),
              units,
            );
      controllers[index].text = NumberFormat('0.####').format(converted);
    }
    _compute(reportError: false);
  }

  Widget _commercialLengths(UnitSystem units) {
    const lengths = <(String, double)>[
      ('2440 mm (8 ft)', 2440),
      ('3050 mm (10 ft)', 3050),
      ('3660 mm (12 ft)', 3660),
      ('4000 mm', 4000),
      ('5000 mm', 5000),
      ('6000 mm', 6000),
    ];
    return _SectionCard(
      title: 'Commercial Length',
      child: _resultBase <= 0
          ? const Text('Calculate a length to view piece counts.')
          : Column(
              children: [
                for (final item in lengths)
                  ListTile(
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    title: Text(item.$1),
                    trailing: Text(
                      '${NumberFormat('#,##0.00').format(_resultBase / item.$2)} pc/s',
                    ),
                  ),
                const Divider(),
                NumericInput(
                  controller: _commercial,
                  label: 'Custom commercial length',
                  unit: UnitService.lengthUnit(units),
                  onChanged: (_) => setState(() {}),
                ),
                const SizedBox(height: 12),
                Align(
                  alignment: Alignment.centerRight,
                  child: Chip(label: Text(_customLengthPieces(units))),
                ),
              ],
            ),
    );
  }

  String _customLengthPieces(UnitSystem units) {
    final length = UnitService.lengthToMm(_read(_commercial), units);
    return length > 0
        ? '${NumberFormat('#,##0.00').format(_resultBase / length)} pc/s'
        : 'Enter a length';
  }

  Widget _commercialWeight(UnitSystem units) {
    return _SectionCard(
      title: 'Commercial Weight',
      child: _resultBase <= 0
          ? const Text('Calculate a weight to view a multi-piece total.')
          : Column(
              children: [
                NumericInput(
                  controller: _commercial,
                  label: 'Number of pieces',
                  unit: 'pc/s',
                  onChanged: (_) => setState(() {}),
                ),
                const SizedBox(height: 12),
                Align(
                  alignment: Alignment.centerRight,
                  child: Chip(label: Text(_customWeight(units))),
                ),
              ],
            ),
    );
  }

  String _customWeight(UnitSystem units) {
    final pieces = _read(_commercial);
    final total = UnitService.weightFromKg(pieces * _resultBase, units);
    return pieces > 0
        ? '${NumberFormat('#,##0.00').format(total)} ${UnitService.weightUnit(units)}'
        : 'Enter pieces';
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: Theme.of(context).textTheme.titleLarge
                  ?.copyWith(fontWeight: FontWeight.w900),
            ),
            const SizedBox(height: 14),
            child,
          ],
        ),
      ),
    );
  }
}
