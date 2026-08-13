import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../services/currency_service.dart';
import '../models/app_models.dart';
import '../state/app_controller.dart';
import '../services/record_service.dart';
import '../theme.dart';
import '../widgets/calculator_widgets.dart';

class CurrencyScreen extends StatefulWidget {
  const CurrencyScreen({super.key});

  @override
  State<CurrencyScreen> createState() => _CurrencyScreenState();
}

class _CurrencyScreenState extends State<CurrencyScreen> {
  static const currencies = [
    'USD',
    'EUR',
    'GBP',
    'JPY',
    'AUD',
    'CAD',
    'CHF',
    'CNY',
    'PHP',
  ];

  final _service = CurrencyService();
  final _fromController = TextEditingController(text: '100');
  final _toController = TextEditingController(text: '0');
  String _from = 'USD';
  String _to = 'EUR';
  CurrencySnapshot? _snapshot;
  bool _loading = false;
  bool _editing = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _service.close();
    _fromController.dispose();
    _toController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final snapshot = await _service.load(_from, _to);
      if (!mounted) return;
      setState(() => _snapshot = snapshot);
      await AppScope.of(context, listen: false).cacheCurrency(
        CurrencyCacheEntry(
          from: _from,
          to: _to,
          rate: snapshot.rate,
          updatedAt: snapshot.updatedAt ?? DateTime.now(),
        ),
      );
      _convertForward();
    } catch (error) {
      if (!mounted) return;
      final cached = AppScope.of(
        context,
        listen: false,
      ).cachedCurrency(_from, _to);
      if (cached != null) {
        setState(() {
          _snapshot = CurrencySnapshot(
            rate: cached.rate,
            history: const [],
            updatedAt: cached.updatedAt,
            fromCache: true,
          );
          _error = null;
        });
        _convertForward();
      } else {
        setState(() {
          _error = error is FormatException
              ? error.message
              : 'Check your connection and try again.';
        });
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  double _read(TextEditingController controller) =>
      double.tryParse(controller.text.trim().replaceAll(',', '')) ?? 0;

  void _convertForward() {
    if (_editing || _snapshot == null) return;
    _editing = true;
    _toController.text = _format(_read(_fromController) * _snapshot!.rate);
    _editing = false;
    setState(() {});
  }

  void _convertReverse() {
    if (_editing || _snapshot == null || _snapshot!.rate == 0) return;
    _editing = true;
    _fromController.text = _format(_read(_toController) / _snapshot!.rate);
    _editing = false;
    setState(() {});
  }

  void _swap() {
    setState(() {
      final oldFrom = _from;
      _from = _to;
      _to = oldFrom;
      final oldAmount = _fromController.text;
      _fromController.text = _toController.text;
      _toController.text = oldAmount;
    });
    _load();
  }

  String _format(double value) => NumberFormat('0.####').format(value);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Currency Converter')),
      body: SafeArea(
        child: ResponsivePage(
          child: ListView(
            padding: const EdgeInsets.all(18),
            children: [
              const CalculatorPageIntro(
                title: 'Convert with live rates',
                description: 'Compare major currencies with a clear 30-day market trend.',
              ),
              const SizedBox(height: 18),
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [deepNavy, navy, Color(0xFF075985)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(28),
                  boxShadow: [
                    BoxShadow(
                      color: navy.withValues(alpha: .18),
                      blurRadius: 26,
                      offset: const Offset(0, 12),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 52,
                          height: 52,
                          padding: const EdgeInsets.all(7),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Image.asset('assets/images/currency-v2.png'),
                        ),
                        const SizedBox(width: 12),
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'LIVE EXCHANGE',
                                style: TextStyle(
                                  color: electricBlue,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: 1.2,
                                ),
                              ),
                              SizedBox(height: 3),
                              Text(
                                'Send from one currency to another',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    _CurrencyField(
                      controller: _fromController,
                      selected: _from,
                      label: 'You have',
                      currencies: currencies,
                      onTextChanged: (_) => _convertForward(),
                      onCurrencyChanged: (value) {
                        setState(() => _from = value);
                        _load();
                      },
                    ),
                    Transform.translate(
                      offset: const Offset(0, 1),
                      child: IconButton.filled(
                        onPressed: _loading ? null : _swap,
                        tooltip: 'Swap currencies',
                        style: IconButton.styleFrom(
                          backgroundColor: electricBlue,
                          foregroundColor: Colors.white,
                          side: const BorderSide(color: navy, width: 5),
                        ),
                        icon: const Icon(Icons.swap_vert_rounded),
                      ),
                    ),
                    _CurrencyField(
                      controller: _toController,
                      selected: _to,
                      label: 'You receive',
                      currencies: currencies,
                      onTextChanged: (_) => _convertReverse(),
                      onCurrencyChanged: (value) {
                        setState(() => _to = value);
                        _load();
                      },
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _snapshot == null
                                    ? 'Rate unavailable'
                                    : '1 $_from = ${_format(_snapshot!.rate)} $_to',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              if (_snapshot?.updatedAt != null)
                                Text(
                                  '${_snapshot!.fromCache ? 'OFFLINE • ' : ''}Updated ${DateFormat('MMM d, h:mm a').format(_snapshot!.updatedAt!)}',
                                  style: TextStyle(
                                    color: _snapshot!.fromCache
                                        ? amber
                                        : Colors.white54,
                                    fontSize: 10,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                            ],
                          ),
                        ),
                        FilledButton.tonalIcon(
                          onPressed: _loading ? null : _load,
                          icon: _loading
                              ? const SizedBox.square(
                                  dimension: 16,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Icon(Icons.refresh_rounded, size: 18),
                          label: Text(_loading ? 'Updating' : 'Refresh'),
                          style: FilledButton.styleFrom(
                            backgroundColor: Colors.white,
                            foregroundColor: navy,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              if (_error != null) ...[
                const SizedBox(height: 14),
                Card(
                  color: Theme.of(context).colorScheme.errorContainer,
                  child: ListTile(
                    leading: const Icon(Icons.cloud_off_rounded),
                    title: Text(_error!),
                    trailing: IconButton(
                      onPressed: _load,
                      icon: const Icon(Icons.refresh_rounded),
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 18),
              Card(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(18, 18, 18, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.show_chart_rounded, color: teal),
                          const SizedBox(width: 10),
                          Text(
                            '30-day trend',
                            style: Theme.of(context).textTheme.titleLarge
                                ?.copyWith(fontWeight: FontWeight.w900),
                          ),
                          const Spacer(),
                          Text(
                            '$_from → $_to',
                            style: const TextStyle(
                              color: mutedInk,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),
                      SizedBox(height: 230, child: _chart()),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              ResultTools(
                enabled: _snapshot != null,
                recordBuilder: (project) => RecordService.create(
                  title: 'Currency Conversion',
                  category: 'Currency',
                  project: project,
                  summary: '${_toController.text} $_to',
                  details: {
                    'From': '${_fromController.text} $_from',
                    'Rate': _snapshot == null
                        ? 'Unavailable'
                        : '1 $_from = ${_format(_snapshot!.rate)} $_to',
                    'Updated': _snapshot?.updatedAt == null
                        ? 'Unknown'
                        : DateFormat('MMM d, y h:mm a')
                              .format(_snapshot!.updatedAt!),
                  },
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'Rates are supplied by Frankfurter and may differ from bank or card-provider rates.',
                textAlign: TextAlign.center,
                style: TextStyle(color: mutedInk, fontSize: 12),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _chart() {
    final points = _snapshot?.history ?? const <CurrencyPoint>[];
    if (_loading && points.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }
    if (points.length < 2) {
      return const Center(
        child: Text('Trend data will appear when available.'),
      );
    }
    final spots = [
      for (var index = 0; index < points.length; index++)
        FlSpot(index.toDouble(), points[index].rate),
    ];
    return LineChart(
      LineChartData(
        gridData: FlGridData(
          drawVerticalLine: false,
          getDrawingHorizontalLine: (_) =>
              const FlLine(color: Color(0xFFE5EDF4), strokeWidth: 1),
        ),
        borderData: FlBorderData(show: false),
        titlesData: FlTitlesData(
          topTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          rightTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 30,
              interval: 7,
              getTitlesWidget: (value, meta) {
                final index = value.toInt().clamp(0, points.length - 1);
                return SideTitleWidget(
                  meta: meta,
                  child: Text(
                    DateFormat('M/d').format(points[index].date),
                    style: const TextStyle(fontSize: 10, color: mutedInk),
                  ),
                );
              },
            ),
          ),
          leftTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: true, reservedSize: 48),
          ),
        ),
        lineTouchData: LineTouchData(
          touchTooltipData: LineTouchTooltipData(
            getTooltipItems: (spots) => [
              for (final spot in spots)
                LineTooltipItem(
                  '${DateFormat('MMM d').format(points[spot.x.toInt()].date)}\n${spot.y.toStringAsFixed(4)}',
                  const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                  ),
                ),
            ],
          ),
        ),
        lineBarsData: [
          LineChartBarData(
            spots: spots,
            color: teal,
            barWidth: 4,
            isCurved: true,
            dotData: const FlDotData(show: false),
            belowBarData: BarAreaData(
              show: true,
              color: teal.withValues(alpha: .12),
            ),
          ),
        ],
      ),
    );
  }
}

class _CurrencyField extends StatelessWidget {
  const _CurrencyField({
    required this.controller,
    required this.selected,
    required this.label,
    required this.currencies,
    required this.onTextChanged,
    required this.onCurrencyChanged,
  });

  final TextEditingController controller;
  final String selected;
  final String label;
  final List<String> currencies;
  final ValueChanged<String> onTextChanged;
  final ValueChanged<String> onCurrencyChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 10, 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: controller,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              onChanged: onTextChanged,
              style: const TextStyle(
                color: navy,
                fontSize: 24,
                fontWeight: FontWeight.w900,
              ),
              decoration: InputDecoration(
                labelText: label,
                fillColor: Colors.transparent,
                contentPadding: EdgeInsets.zero,
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
              ),
            ),
          ),
          const SizedBox(width: 8),
          DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: selected,
              borderRadius: BorderRadius.circular(18),
              style: const TextStyle(
                color: navy,
                fontSize: 16,
                fontWeight: FontWeight.w900,
              ),
              items: [
                for (final currency in currencies)
                  DropdownMenuItem(value: currency, child: Text(currency)),
              ],
              onChanged: (value) {
                if (value != null) onCurrencyChanged(value);
              },
            ),
          ),
        ],
      ),
    );
  }
}
