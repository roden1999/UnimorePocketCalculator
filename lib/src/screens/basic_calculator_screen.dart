import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

import '../models/app_models.dart';
import '../services/expression_parser.dart';
import '../services/record_service.dart';
import '../theme.dart';

class BasicCalculatorScreen extends StatefulWidget {
  const BasicCalculatorScreen({super.key});

  @override
  State<BasicCalculatorScreen> createState() => _BasicCalculatorScreenState();
}

class _BasicCalculatorScreenState extends State<BasicCalculatorScreen> {
  final _parser = ExpressionParser();
  String _expression = '';
  String _result = '0';

  void _press(String key) {
    HapticFeedback.selectionClick();
    setState(() {
      if (key == 'AC') {
        _expression = '';
        _result = '0';
      } else if (key == 'C') {
        if (_expression.isNotEmpty) {
          _expression = _expression.substring(0, _expression.length - 1);
        }
      } else if (key == '=') {
        try {
          final value = _parser.evaluate(_expression);
          _result = NumberFormat('#,##0.########').format(value);
        } on FormatException catch (error) {
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text(error.message)));
        }
      } else {
        _expression += key;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: deepNavy,
        appBar: AppBar(
          toolbarHeight: 68,
          title: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Basic Calculator',
                style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800),
              ),
              Text(
                'Everyday arithmetic',
                style: TextStyle(
                  fontSize: 11,
                  color: Colors.white54,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ],
          ),
          actions: [
            IconButton(
              tooltip: 'Save result',
              onPressed: _expression.isEmpty ? null : _save,
              icon: const Icon(Icons.bookmark_add_rounded),
            ),
            IconButton(
              tooltip: 'Copy result',
              onPressed: _expression.isEmpty
                  ? null
                  : () => RecordService.copy(context, _record('')),
              icon: const Icon(Icons.copy_rounded),
            ),
            Builder(
              builder: (buttonContext) => IconButton(
                tooltip: 'Share result',
                onPressed: _expression.isEmpty
                    ? null
                    : () => RecordService.shareText(buttonContext, _record('')),
                icon: const Icon(Icons.share_rounded),
              ),
            ),
          ],
        ),
        body: SafeArea(
          top: false,
          child: Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [navy, deepNavy],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
              child: Column(
                children: [
                  Expanded(
                    flex: 2,
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.fromLTRB(22, 18, 22, 20),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: .055),
                        borderRadius: BorderRadius.circular(28),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: .07),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Text(
                            _expression.isEmpty ? 'Ready' : _expression,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: _expression.isEmpty
                                  ? Colors.white38
                                  : Colors.white60,
                              fontSize: 22,
                              height: 1.2,
                            ),
                          ),
                          const SizedBox(height: 8),
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerRight,
                            child: Text(
                              _result,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 52,
                                fontWeight: FontWeight.w300,
                                letterSpacing: -1.5,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Expanded(
                    flex: 5,
                    child: Column(
                      children: [
                        _keyRow(const ['AC', 'C', '.', '\u00F7']),
                        _keyRow(const ['7', '8', '9', '\u00D7']),
                        _keyRow(const ['4', '5', '6', '-']),
                        _keyRow(const ['1', '2', '3', '+']),
                        _keyRow(const ['0', '=']),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  CalculationRecord _record(String project) => RecordService.create(
    title: 'Basic Calculator',
    category: 'Arithmetic',
    project: project,
    summary: _result,
    details: {'Expression': _expression},
  );

  Future<void> _save() async {
    await RecordService.save(context, _record(''));
  }

  Widget _keyRow(List<String> keys) {
    return Expanded(child: Row(children: [for (final key in keys) _key(key)]));
  }

  Widget _key(String key) {
    final utility = key == 'AC' || key == 'C';
    final operation = const {'\u00F7', '\u00D7', '-', '+'}.contains(key);
    final equals = key == '=';
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.all(5),
        child: FilledButton(
          onPressed: () => _press(key),
          style: FilledButton.styleFrom(
            padding: EdgeInsets.zero,
            backgroundColor: equals
                ? electricBlue
                : operation
                ? const Color(0xFF0C4A6E)
                : utility
                ? Colors.white.withValues(alpha: .12)
                : Colors.white.withValues(alpha: .075),
            foregroundColor: utility || operation
                ? const Color(0xFF7DD3FC)
                : Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(22),
            ),
            side: BorderSide(color: Colors.white.withValues(alpha: .045)),
          ),
          child: Text(
            key,
            style: TextStyle(
              fontSize: equals ? 27 : 21,
              fontWeight: equals ? FontWeight.w900 : FontWeight.w700,
            ),
          ),
        ),
      ),
    );
  }
}
