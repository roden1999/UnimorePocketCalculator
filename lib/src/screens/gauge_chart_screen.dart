import 'package:flutter/material.dart';

import '../models/gauge_data.dart';
import '../models/gauge_entry.dart';
import '../theme.dart';
import '../widgets/app_scaffold.dart';
import '../widgets/calculator_widgets.dart';

class GaugeChartScreen extends StatefulWidget {
  const GaugeChartScreen({super.key});

  @override
  State<GaugeChartScreen> createState() => _GaugeChartScreenState();
}

class _GaugeChartScreenState extends State<GaugeChartScreen> {
  static const _columnWidths = <int, TableColumnWidth>{
    0: FlexColumnWidth(1.05),
    1: FlexColumnWidth(1),
    2: FlexColumnWidth(1),
    3: FlexColumnWidth(1.18),
    4: FlexColumnWidth(1.18),
  };

  final _search = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final rows = gaugeData.where((row) => row.gauge.contains(_query)).toList();
    return AppScaffold(
      title: 'Gauge Size Standard',
      currentRoute: '/gauge-chart',
      body: ResponsivePage(
        maxWidth: 1000,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 18, 16, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const CalculatorPageIntro(
                title: 'Sheet metal gauge chart',
                description: 'Search a gauge and compare thickness and weight across common units.',
              ),
              const SizedBox(height: 14),
              TextField(
                controller: _search,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: 'Find gauge number',
                  prefixIcon: const Icon(Icons.search_rounded),
                  suffixIcon: _query.isEmpty
                      ? null
                      : IconButton(
                          tooltip: 'Clear search',
                          onPressed: () {
                            _search.clear();
                            setState(() => _query = '');
                          },
                          icon: const Icon(Icons.close_rounded),
                        ),
                ),
                onChanged: (value) => setState(() => _query = value.trim()),
              ),
              const SizedBox(height: 14),
              Expanded(
                child: Card(
                  clipBehavior: Clip.antiAlias,
                  child: Column(
                    children: [
                      const _GaugeHeader(columnWidths: _columnWidths),
                      Expanded(
                        child: rows.isEmpty
                            ? const Center(
                                child: Text(
                                  'No matching gauge found.',
                                  style: TextStyle(color: mutedInk),
                                ),
                              )
                            : Scrollbar(
                                child: ListView.separated(
                                  padding: EdgeInsets.zero,
                                  itemCount: rows.length,
                                  separatorBuilder: (_, _) => const Divider(
                                    height: 1,
                                    color: Color(0xFFE8EEF4),
                                  ),
                                  itemBuilder: (context, index) => _GaugeRow(
                                    entry: rows[index],
                                    shaded: index.isOdd,
                                    columnWidths: _columnWidths,
                                    onTap: () =>
                                        _useGauge(context, rows[index]),
                                  ),
                                ),
                              ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _useGauge(BuildContext context, GaugeEntry entry) async {
    final route = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 0, 18, 18),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Use gauge ${entry.gauge} (${entry.mm} mm)',
                style: Theme.of(context).textTheme.titleLarge
                    ?.copyWith(fontWeight: FontWeight.w900),
              ),
              const SizedBox(height: 6),
              const Text('Send this thickness to a material calculator.'),
              const SizedBox(height: 14),
              for (final item in const [
                ('Weight Calculator', '/weight'),
                ('Length Calculator', '/length'),
                ('Width Calculator', '/width'),
              ])
                ListTile(
                  leading: const Icon(Icons.calculate_rounded),
                  title: Text(item.$1),
                  trailing: const Icon(Icons.arrow_forward_rounded),
                  onTap: () => Navigator.pop(context, item.$2),
                ),
            ],
          ),
        ),
      ),
    );
    if (route == null || !context.mounted) return;
    Navigator.pushNamed(
      context,
      route,
      arguments: {'gaugeMm': double.parse(entry.mm)},
    );
  }
}

class _GaugeHeader extends StatelessWidget {
  const _GaugeHeader({required this.columnWidths});

  final Map<int, TableColumnWidth> columnWidths;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: navy,
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 6),
      child: Table(
        columnWidths: columnWidths,
        defaultVerticalAlignment: TableCellVerticalAlignment.middle,
        children: const [
          TableRow(
            children: [
              _HeaderCell('Gauge'),
              _HeaderCell('in'),
              _HeaderCell('mm'),
              _HeaderCell('lb/ft²'),
              _HeaderCell('kg/m²'),
            ],
          ),
        ],
      ),
    );
  }
}

class _GaugeRow extends StatelessWidget {
  const _GaugeRow({
    required this.entry,
    required this.shaded,
    required this.columnWidths,
    required this.onTap,
  });

  final GaugeEntry entry;
  final bool shaded;
  final Map<int, TableColumnWidth> columnWidths;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: shaded ? const Color(0xFFF7FAFC) : Colors.white,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 13, horizontal: 6),
          child: Table(
            columnWidths: columnWidths,
            defaultVerticalAlignment: TableCellVerticalAlignment.middle,
            children: [
              TableRow(
                children: [
                  _DataCell(entry.gauge, strong: true),
                  _DataCell(entry.inches),
                  _DataCell(entry.mm),
                  _DataCell(entry.lbFt2),
                  _DataCell(entry.kgM2),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HeaderCell extends StatelessWidget {
  const _HeaderCell(this.value);

  final String value;

  @override
  Widget build(BuildContext context) {
    return Text(
      value,
      textAlign: TextAlign.center,
      style: const TextStyle(
        color: Colors.white,
        fontSize: 11,
        fontWeight: FontWeight.w900,
      ),
    );
  }
}

class _DataCell extends StatelessWidget {
  const _DataCell(this.value, {this.strong = false});

  final String value;
  final bool strong;

  @override
  Widget build(BuildContext context) {
    return Text(
      value,
      textAlign: TextAlign.center,
      style: TextStyle(
        color: strong ? navy : const Color(0xFF334155),
        fontSize: 12,
        fontWeight: strong ? FontWeight.w900 : FontWeight.w600,
      ),
    );
  }
}
