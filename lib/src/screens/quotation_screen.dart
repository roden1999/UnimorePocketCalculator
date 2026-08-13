import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:intl/intl.dart';
import 'package:share_plus/share_plus.dart';

import '../models/app_models.dart';
import '../services/app_text.dart';
import '../services/record_service.dart';
import '../widgets/app_scaffold.dart';
import '../widgets/calculator_widgets.dart';

class QuotationScreen extends StatefulWidget {
  const QuotationScreen({super.key});

  @override
  State<QuotationScreen> createState() => _QuotationScreenState();
}

class _QuotationScreenState extends State<QuotationScreen> {
  final _project = TextEditingController();
  final _description = TextEditingController(text: 'Metal material');
  final _quantity = TextEditingController(text: '1');
  final _unitPrice = TextEditingController();
  final _labor = TextEditingController();
  final _delivery = TextEditingController();
  final _markup = TextEditingController();
  final _tax = TextEditingController();
  String _currency = 'PHP';
  final _quotationImageKey = GlobalKey();

  double _read(TextEditingController controller) =>
      double.tryParse(controller.text.replaceAll(',', '').trim()) ?? 0;

  double get _materialCost => _read(_quantity) * _read(_unitPrice);
  double get _subtotal => _materialCost + _read(_labor) + _read(_delivery);
  double get _markedUp => _subtotal * (1 + _read(_markup) / 100);
  double get _total => _markedUp * (1 + _read(_tax) / 100);

  NumberFormat get _money => NumberFormat.currency(
    symbol: switch (_currency) {
      'PHP' => '₱',
      'USD' => r'$',
      'EUR' => '€',
      _ => '$_currency ',
    },
    decimalDigits: 2,
  );

  @override
  void dispose() {
    for (final controller in [
      _project,
      _description,
      _quantity,
      _unitPrice,
      _labor,
      _delivery,
      _markup,
      _tax,
    ]) {
      controller.dispose();
    }
    super.dispose();
  }

  CalculationRecord _record([String? project]) => RecordService.create(
    title: 'Material Quotation',
    category: 'Quotation',
    project: project ?? _project.text.trim(),
    summary: _money.format(_total),
    details: {
      'Description': _description.text.trim(),
      'Quantity': _quantity.text.trim(),
      'Unit price': _money.format(_read(_unitPrice)),
      'Material cost': _money.format(_materialCost),
      'Labor': _money.format(_read(_labor)),
      'Delivery': _money.format(_read(_delivery)),
      'Markup': '${_read(_markup).toStringAsFixed(2)}%',
      'Tax': '${_read(_tax).toStringAsFixed(2)}%',
    },
  );

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      title: tr(context, 'Quotation'),
      currentRoute: '/quotation',
      body: ResponsivePage(
        child: ListView(
          padding: const EdgeInsets.all(18),
          children: [
            const CalculatorPageIntro(
              title: 'Build a quick quotation',
              description: 'Combine materials, labor, delivery, markup, and tax into a shareable estimate.',
            ),
            const SizedBox(height: 18),
            ResultPanel(
              title: 'Quotation total',
              value: _total,
              unit: _currency,
              icon: Icons.request_quote_rounded,
            ),
            const SizedBox(height: 18),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    TextField(
                      controller: _project,
                      decoration: InputDecoration(
                        labelText: tr(context, 'Project name'),
                        prefixIcon: const Icon(Icons.work_rounded),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _description,
                      decoration: const InputDecoration(
                        labelText: 'Material or service description',
                        prefixIcon: Icon(Icons.description_rounded),
                      ),
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      initialValue: _currency,
                      decoration: const InputDecoration(
                        labelText: 'Currency',
                        prefixIcon: Icon(Icons.payments_rounded),
                      ),
                      items: const [
                        DropdownMenuItem(
                          value: 'PHP',
                          child: Text('PHP — Peso'),
                        ),
                        DropdownMenuItem(
                          value: 'USD',
                          child: Text('USD — Dollar'),
                        ),
                        DropdownMenuItem(
                          value: 'EUR',
                          child: Text('EUR — Euro'),
                        ),
                      ],
                      onChanged: (value) => setState(() => _currency = value!),
                    ),
                    const SizedBox(height: 12),
                    _number(_quantity, 'Quantity', 'unit/s'),
                    const SizedBox(height: 12),
                    _number(_unitPrice, 'Price per unit', _currency),
                    const SizedBox(height: 12),
                    _number(_labor, 'Labor', _currency),
                    const SizedBox(height: 12),
                    _number(_delivery, 'Delivery / other costs', _currency),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(child: _number(_markup, 'Markup', '%')),
                        const SizedBox(width: 12),
                        Expanded(child: _number(_tax, 'Tax', '%')),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            RepaintBoundary(
              key: _quotationImageKey,
              child: Card(
                child: ColoredBox(
                  color: Theme.of(context).cardColor,
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            const Icon(
                              Icons.request_quote_rounded,
                              color: Colors.blue,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                _project.text.trim().isEmpty
                                    ? 'UNIMORE QUOTATION'
                                    : _project.text.trim(),
                                style: const TextStyle(
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const Divider(height: 24),
                        _line('Material', _money.format(_materialCost)),
                        _line('Labor', _money.format(_read(_labor))),
                        _line('Delivery', _money.format(_read(_delivery))),
                        const Divider(height: 24),
                        _line('Total', _money.format(_total), strong: true),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            ResultTools(recordBuilder: (project) => _record(project)),
            const SizedBox(height: 10),
            Builder(
              builder: (buttonContext) => FilledButton.icon(
                onPressed: () async {
                  await RecordService.save(context, _record());
                  if (!buttonContext.mounted) return;
                  await RecordService.shareQuotationPdf(
                    buttonContext,
                    _record(),
                  );
                },
                icon: const Icon(Icons.picture_as_pdf_rounded),
                label: const Text('Save and share PDF quotation'),
              ),
            ),
            const SizedBox(height: 10),
            Builder(
              builder: (buttonContext) => OutlinedButton.icon(
                onPressed: () => _shareImage(buttonContext),
                icon: const Icon(Icons.image_rounded),
                label: const Text('Share quotation as image'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _shareImage(BuildContext buttonContext) async {
    final boundary =
        _quotationImageKey.currentContext?.findRenderObject()
            as RenderRepaintBoundary?;
    if (boundary == null) return;
    final image = await boundary.toImage(pixelRatio: 2.5);
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    if (data == null || !buttonContext.mounted) return;
    final box = buttonContext.findRenderObject() as RenderBox?;
    await SharePlus.instance.share(
      ShareParams(
        title: 'Unimore quotation',
        files: [
          XFile.fromData(data.buffer.asUint8List(), mimeType: 'image/png'),
        ],
        fileNameOverrides: const ['unimore-quotation.png'],
        sharePositionOrigin: box == null
            ? null
            : box.localToGlobal(Offset.zero) & box.size,
      ),
    );
  }

  Widget _number(TextEditingController controller, String label, String unit) {
    return TextField(
      controller: controller,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      onChanged: (_) => setState(() {}),
      decoration: InputDecoration(labelText: label, suffixText: unit),
    );
  }

  Widget _line(String label, String value, {bool strong = false}) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              fontWeight: strong ? FontWeight.w900 : FontWeight.w500,
            ),
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: strong ? 19 : 14,
            fontWeight: strong ? FontWeight.w900 : FontWeight.w700,
          ),
        ),
      ],
    ),
  );
}
