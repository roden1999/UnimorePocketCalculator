import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:intl/intl.dart' show NumberFormat;

import '../models/app_models.dart';
import '../services/calculation_service.dart';
import '../services/record_service.dart';
import '../services/unit_service.dart';
import '../state/app_controller.dart';
import '../theme.dart';
import '../widgets/app_scaffold.dart';
import '../widgets/calculator_widgets.dart';

enum _RoofMode { original, estimator }

class RoofLengthScreen extends StatefulWidget {
  const RoofLengthScreen({super.key});

  @override
  State<RoofLengthScreen> createState() => _RoofLengthScreenState();
}

class _RoofLengthScreenState extends State<RoofLengthScreen> {
  final _height = TextEditingController();
  final _base = TextEditingController();
  final _buildingLength = TextEditingController();
  final _panelWidth = TextEditingController(text: '1000');
  final _overlap = TextEditingController(text: '100');
  final _waste = TextEditingController(text: '10');
  final _thickness = TextEditingController(text: '0.5');
  _RoofMode _mode = _RoofMode.original;
  bool _singlePitch = true;
  double _slopeBase = 0;
  UnitSystem? _lastUnits;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final units = AppScope.of(context).unitSystem;
    if (_lastUnits == null && units == UnitSystem.imperial) {
      for (final controller in [_panelWidth, _overlap, _thickness]) {
        final value = double.tryParse(controller.text) ?? 0;
        controller.text = NumberFormat('0.####')
            .format(UnitService.lengthFromMm(value, units));
      }
    }
    if (_lastUnits != null && _lastUnits != units) {
      for (final controller in [
        _height,
        _base,
        _buildingLength,
        _panelWidth,
        _overlap,
        _thickness,
      ]) {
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
    for (final controller in [
      _height,
      _base,
      _buildingLength,
      _panelWidth,
      _overlap,
      _waste,
      _thickness,
    ]) {
      controller.dispose();
    }
    super.dispose();
  }

  double _read(TextEditingController controller) =>
      double.tryParse(controller.text.replaceAll(',', '').trim()) ?? 0;

  double _readMm(TextEditingController controller, UnitSystem units) =>
      UnitService.lengthToMm(_read(controller), units);

  void _compute({bool reportError = true}) {
    try {
      final units = AppScope.of(context, listen: false).unitSystem;
      final height = _readMm(_height, units);
      final base = _readMm(_base, units);
      if (height < 0 || base < 0) {
        throw const FormatException('Values cannot be negative.');
      }
      setState(() {
        _slopeBase = CalculationService.roofLength(height, base);
      });
    } catch (error) {
      if (reportError) showCalculationError(context, error);
    }
  }

  void _clear() {
    _height.clear();
    _base.clear();
    if (_mode == _RoofMode.estimator) _buildingLength.clear();
    setState(() => _slopeBase = 0);
  }

  double get _pitchDegrees {
    final base = _read(_base);
    return base == 0 ? 0 : math.atan(_read(_height) / base) * 180 / math.pi;
  }

  double get _slopePercent {
    final base = _read(_base);
    return base == 0 ? 0 : _read(_height) / base * 100;
  }

  double _roofAreaSquareMm(UnitSystem units) =>
      _slopeBase * _readMm(_buildingLength, units) * (_singlePitch ? 1 : 2);

  int _panelCount(UnitSystem units) {
    final usable = math.max(
      1,
      _readMm(_panelWidth, units) - _readMm(_overlap, units),
    );
    final countAcross = (_readMm(_buildingLength, units) / usable).ceil();
    final withWaste = countAcross * (_singlePitch ? 1 : 2);
    return (withWaste * (1 + _read(_waste) / 100)).ceil();
  }

  double _roofWeightKg(UnitSystem units) => CalculationService.weight(
    length: _slopeBase,
    width: _readMm(_buildingLength, units) * (_singlePitch ? 1 : 2),
    thickness: _readMm(_thickness, units),
  );

  @override
  Widget build(BuildContext context) {
    final units = AppScope.of(context).unitSystem;
    final lengthUnit = UnitService.lengthUnit(units);
    final slope = UnitService.lengthFromMm(_slopeBase, units);
    final area = UnitService.areaFromSquareMm(_roofAreaSquareMm(units), units);
    final weight = UnitService.weightFromKg(_roofWeightKg(units), units);
    final estimator = _mode == _RoofMode.estimator;

    return AppScaffold(
      title: 'Roof Length',
      currentRoute: '/roof-length',
      body: ResponsivePage(
        child: ListView(
          padding: const EdgeInsets.all(18),
          children: [
            CalculatorPageIntro(
              title: estimator
                  ? 'Roof material estimator'
                  : 'Original roof length calculator',
              description: estimator
                  ? 'Plan slope, pitch, roof area, panel quantity, waste, and steel weight.'
                  : 'Find hypotenuse C from the original Height A and Base B roof formula.',
            ),
            const SizedBox(height: 18),
            SegmentedButton<_RoofMode>(
              segments: const [
                ButtonSegment(
                  value: _RoofMode.original,
                  icon: Icon(Icons.calculate_outlined),
                  label: Text('Original'),
                ),
                ButtonSegment(
                  value: _RoofMode.estimator,
                  icon: Icon(Icons.construction_outlined),
                  label: Text('Material estimator'),
                ),
              ],
              selected: {_mode},
              onSelectionChanged: (value) =>
                  setState(() => _mode = value.first),
            ),
            const SizedBox(height: 12),
            SegmentedButton<bool>(
              segments: const [
                ButtonSegment(value: true, label: Text('Single Aguas')),
                ButtonSegment(value: false, label: Text('Dos Aguas')),
              ],
              selected: {_singlePitch},
              onSelectionChanged: (value) =>
                  setState(() => _singlePitch = value.first),
            ),
            const SizedBox(height: 16),
            _RoofResultPanel(
              value: slope,
              unit: lengthUnit,
              singleAguas: _singlePitch,
            ),
            if (estimator) ...[
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _MetricCard(
                      label: 'Pitch angle',
                      value: '${_pitchDegrees.toStringAsFixed(1)}°',
                      icon: Icons.change_history_rounded,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _MetricCard(
                      label: 'Slope',
                      value: '${_slopePercent.toStringAsFixed(1)}%',
                      icon: Icons.percent_rounded,
                    ),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 18),
            InputsCard(
              children: [
                NumericInput(
                  controller: _height,
                  label: estimator ? 'Rise / height (a)' : 'Height (a)',
                  unit: lengthUnit,
                  icon: Icons.height_rounded,
                  onChanged: (_) => _compute(reportError: false),
                ),
                NumericInput(
                  controller: _base,
                  label: estimator ? 'Horizontal base (b)' : 'Base (b)',
                  unit: lengthUnit,
                  onChanged: (_) => _compute(reportError: false),
                ),
                if (estimator)
                  NumericInput(
                    controller: _buildingLength,
                    label: 'Building / roof length',
                    unit: lengthUnit,
                    onChanged: (_) => setState(() {}),
                  ),
              ],
            ),
            if (!estimator) ...[
              const SizedBox(height: 12),
              _OriginalRoofNote(units: units),
            ],
            if (estimator) ...[
              const SizedBox(height: 16),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Panel planning',
                        style: Theme.of(context).textTheme.titleLarge
                            ?.copyWith(fontWeight: FontWeight.w900),
                      ),
                      const SizedBox(height: 14),
                      NumericInput(
                        controller: _panelWidth,
                        label: 'Panel width',
                        unit: lengthUnit,
                        onChanged: (_) => setState(() {}),
                      ),
                      const SizedBox(height: 12),
                      NumericInput(
                        controller: _overlap,
                        label: 'Side overlap',
                        unit: lengthUnit,
                        onChanged: (_) => setState(() {}),
                      ),
                      const SizedBox(height: 12),
                      NumericInput(
                        controller: _waste,
                        label: 'Waste allowance',
                        unit: '%',
                        icon: Icons.recycling_rounded,
                        onChanged: (_) => setState(() {}),
                      ),
                      const SizedBox(height: 12),
                      NumericInput(
                        controller: _thickness,
                        label: 'Steel thickness',
                        unit: lengthUnit,
                        onChanged: (_) => setState(() {}),
                      ),
                      const SizedBox(height: 16),
                      _summaryLine(
                        'Roof area',
                        '${NumberFormat('#,##0.00').format(area)} ${UnitService.areaUnit(units)}',
                      ),
                      _summaryLine(
                        'Panels required',
                        '${_panelCount(units)} pc/s',
                      ),
                      _summaryLine(
                        'Estimated steel weight',
                        '${NumberFormat('#,##0.00').format(weight)} ${UnitService.weightUnit(units)}',
                      ),
                    ],
                  ),
                ),
              ),
            ],
            const SizedBox(height: 16),
            CalculatorActions(onClear: _clear, onCompute: _compute),
            const SizedBox(height: 12),
            ResultTools(
              enabled: _slopeBase > 0,
              recordBuilder: (project) => RecordService.create(
                title: estimator ? 'Roof Material Estimate' : 'Roof Length',
                category: 'Roof',
                project: project,
                summary: estimator
                    ? '${_panelCount(units)} panels • ${NumberFormat('#,##0.00').format(area)} ${UnitService.areaUnit(units)}'
                    : 'C = ${NumberFormat('#,##0.00').format(slope)} $lengthUnit',
                details: {
                  'Mode': estimator ? 'Material estimator' : 'Original',
                  'Roof type': _singlePitch ? 'Single Aguas' : 'Dos Aguas',
                  'Height (a)': '${_read(_height)} $lengthUnit',
                  'Base (b)': '${_read(_base)} $lengthUnit',
                  'Hypotenuse (c)':
                      '${NumberFormat('#,##0.00').format(slope)} $lengthUnit',
                  if (estimator) ...{
                    'Pitch': '${_pitchDegrees.toStringAsFixed(1)}°',
                    'Slope': '${_slopePercent.toStringAsFixed(1)}%',
                    'Estimated weight':
                        '${NumberFormat('#,##0.00').format(weight)} ${UnitService.weightUnit(units)}',
                  },
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _summaryLine(String label, String value) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 5),
    child: Row(
      children: [
        Expanded(child: Text(label)),
        Text(value, style: const TextStyle(fontWeight: FontWeight.w900)),
      ],
    ),
  );
}

class _RoofResultPanel extends StatelessWidget {
  const _RoofResultPanel({
    required this.value,
    required this.unit,
    required this.singleAguas,
  });

  final double value;
  final String unit;
  final bool singleAguas;

  @override
  Widget build(BuildContext context) {
    final formatted = NumberFormat('#,##0.00')
        .format(value.isFinite ? value : 0);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [deepNavy, navy, Color(0xFF164E63)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(26),
        boxShadow: [
          BoxShadow(
            color: deepNavy.withValues(alpha: .14),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        color: electricBlue.withValues(alpha: .18),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Icon(
                        Icons.roofing_rounded,
                        color: electricBlue,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 10),
                    const Expanded(
                      child: Text(
                        'C · Hypotenuse',
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    formatted,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 40,
                      fontWeight: FontWeight.w900,
                      letterSpacing: -1.2,
                    ),
                  ),
                ),
                Text(
                  unit,
                  style: const TextStyle(
                    color: Colors.white60,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 5),
                const Text(
                  'CALCULATED RESULT',
                  style: TextStyle(
                    color: Colors.white38,
                    fontSize: 10,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.2,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Semantics(
            image: true,
            label: singleAguas
                ? 'Single Aguas right triangle: c equals square root of a squared plus b squared'
                : 'Dos Aguas roof: each slope c uses height a and half-base b',
            child: Container(
              width: 136,
              height: 132,
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: .08),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: Colors.white12),
              ),
              child: CustomPaint(painter: _RoofFormulaPainter(singleAguas)),
            ),
          ),
        ],
      ),
    );
  }
}

class _RoofFormulaPainter extends CustomPainter {
  const _RoofFormulaPainter(this.singleAguas);

  final bool singleAguas;

  @override
  void paint(Canvas canvas, Size size) {
    final line = Paint()
      ..color = const Color(0xFF38BDF8)
      ..strokeWidth = 4
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final guide = Paint()
      ..color = Colors.white54
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;
    final fill = Paint()
      ..color = const Color(0xFF0EA5E9).withValues(alpha: .16)
      ..style = PaintingStyle.fill;

    if (singleAguas) {
      final path = Path()
        ..moveTo(16, 77)
        ..lineTo(16, 18)
        ..lineTo(size.width - 10, 77)
        ..close();
      canvas.drawPath(path, fill);
      canvas.drawPath(path, line);
      canvas.drawRect(const Rect.fromLTWH(16, 65, 12, 12), guide);
      _label(canvas, 'a', const Offset(2, 42));
      _label(canvas, 'b', Offset(size.width / 2, 76));
      _label(canvas, 'c', Offset(size.width / 2 + 8, 31));
    } else {
      final center = size.width / 2;
      final path = Path()
        ..moveTo(7, 77)
        ..lineTo(center, 18)
        ..lineTo(size.width - 7, 77)
        ..close();
      canvas.drawPath(path, fill);
      canvas.drawPath(path, line);
      canvas.drawLine(Offset(center, 18), Offset(center, 77), guide);
      canvas.drawRect(Rect.fromLTWH(center, 65, 12, 12), guide);
      _label(canvas, 'a', Offset(center - 17, 43));
      _label(canvas, 'b', Offset(center + 22, 76));
      _label(canvas, 'c', Offset(center + 29, 35));
    }
    _label(
      canvas,
      'c = √(a² + b²)',
      Offset(size.width / 2, size.height - 16),
      centered: true,
      size: 12,
    );
  }

  void _label(
    Canvas canvas,
    String text,
    Offset offset, {
    bool centered = false,
    double size = 14,
  }) {
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          color: Colors.white,
          fontSize: size,
          fontWeight: FontWeight.w800,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    painter.paint(
      canvas,
      centered
          ? offset - Offset(painter.width / 2, painter.height / 2)
          : offset,
    );
  }

  @override
  bool shouldRepaint(covariant _RoofFormulaPainter oldDelegate) =>
      oldDelegate.singleAguas != singleAguas;
}

class _OriginalRoofNote extends StatelessWidget {
  const _OriginalRoofNote({required this.units});

  final UnitSystem units;

  @override
  Widget build(BuildContext context) {
    final residential = units == UnitSystem.metric ? '50 mm' : '2 in';
    final warehouse = units == UnitSystem.metric ? '75 mm' : '3 in';
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF7ED),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFFED7AA)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.info_outline_rounded, color: Color(0xFFEA580C)),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'Original note: For a residential house, add $residential to the length. For a warehouse, add $warehouse.',
              style: const TextStyle(
                color: Color(0xFF7C2D12),
                fontWeight: FontWeight.w700,
                height: 1.35,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({
    required this.label,
    required this.value,
    required this.icon,
  });

  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          Icon(icon),
          const SizedBox(width: 9),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: const TextStyle(fontSize: 11)),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}
