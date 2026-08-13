import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../services/calculation_service.dart';
import '../services/record_service.dart';
import '../theme.dart';
import '../widgets/calculator_widgets.dart';

class AgeScreen extends StatefulWidget {
  const AgeScreen({super.key});

  @override
  State<AgeScreen> createState() => _AgeScreenState();
}

class _AgeScreenState extends State<AgeScreen> {
  DateTime _birthDate = DateUtils.dateOnly(DateTime.now());
  DateTime _comparisonDate = DateUtils.dateOnly(DateTime.now());

  int get _age => CalculationService.ageOn(_birthDate, _comparisonDate);
  int get _days => _comparisonDate.difference(_birthDate).inDays;

  int get _daysToBirthday {
    var birthday = DateTime(
      _comparisonDate.year,
      _birthDate.month,
      _birthDate.day,
    );
    if (birthday.isBefore(_comparisonDate)) {
      birthday = DateTime(
        _comparisonDate.year + 1,
        _birthDate.month,
        _birthDate.day,
      );
    }
    return birthday.difference(_comparisonDate).inDays;
  }

  Future<void> _pickBirthDate() async {
    final selected = await showDatePicker(
      context: context,
      initialDate: _birthDate,
      firstDate: DateTime(1900),
      lastDate: _comparisonDate,
    );
    if (selected != null) setState(() => _birthDate = selected);
  }

  Future<void> _pickComparisonDate() async {
    final selected = await showDatePicker(
      context: context,
      initialDate: _comparisonDate.isBefore(_birthDate)
          ? _birthDate
          : _comparisonDate,
      firstDate: _birthDate,
      lastDate: DateTime(2200),
    );
    if (selected != null) setState(() => _comparisonDate = selected);
  }

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('MMM d, yyyy');
    return Scaffold(
      appBar: AppBar(title: const Text('Age Calculator')),
      body: SafeArea(
        child: ResponsivePage(
          child: ListView(
            padding: const EdgeInsets.all(18),
            children: [
              const CalculatorPageIntro(
                title: 'Your age, clearly calculated',
                description: 'Choose a birth date and any comparison date to see the result instantly.',
              ),
              const SizedBox(height: 18),
              Container(
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [deepNavy, Color(0xFF164E63)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(28),
                  boxShadow: [
                    BoxShadow(
                      color: navy.withValues(alpha: .16),
                      blurRadius: 26,
                      offset: const Offset(0, 12),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Container(
                      width: 98,
                      height: 98,
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(24),
                      ),
                      child: Image.asset('assets/images/age-v2.png'),
                    ),
                    const SizedBox(width: 18),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'AGE ON SELECTED DATE',
                            style: TextStyle(
                              color: teal,
                              fontSize: 10,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 1.1,
                            ),
                          ),
                          const SizedBox(height: 4),
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerLeft,
                            child: Text(
                              '$_age',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 52,
                                height: 1,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ),
                          Text(
                            _age == 1 ? 'year old' : 'years old',
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  Expanded(
                    child: _StatCard(
                      icon: Icons.calendar_view_month_rounded,
                      value: NumberFormat('#,##0').format(_days),
                      label: 'days lived',
                      color: electricBlue,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _StatCard(
                      icon: Icons.celebration_rounded,
                      value: NumberFormat('#,##0').format(_daysToBirthday),
                      label: 'days to birthday',
                      color: amber,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Card(
                child: Column(
                  children: [
                    _DateTile(
                      icon: Icons.cake_outlined,
                      label: 'Date of birth',
                      value: dateFormat.format(_birthDate),
                      onTap: _pickBirthDate,
                    ),
                    const Divider(height: 1, indent: 72),
                    _DateTile(
                      icon: Icons.event_available_rounded,
                      label: 'Calculate age on',
                      value: dateFormat.format(_comparisonDate),
                      onTap: _pickComparisonDate,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              ResultTools(
                recordBuilder: (project) => RecordService.create(
                  title: 'Age Calculator',
                  category: 'Date',
                  project: project,
                  summary: '$_age years old',
                  details: {
                    'Date of birth': dateFormat.format(_birthDate),
                    'Comparison date': dateFormat.format(_comparisonDate),
                    'Days lived': NumberFormat('#,##0').format(_days),
                    'Days to birthday': NumberFormat('#,##0')
                        .format(_daysToBirthday),
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.icon,
    required this.value,
    required this.label,
    required this.color,
  });

  final IconData icon;
  final String value;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color),
            const SizedBox(height: 10),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                value,
                style: const TextStyle(
                  color: navy,
                  fontSize: 24,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
            Text(label, style: const TextStyle(color: mutedInk, fontSize: 12)),
          ],
        ),
      ),
    );
  }
}

class _DateTile extends StatelessWidget {
  const _DateTile({
    required this.icon,
    required this.label,
    required this.value,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final String value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      leading: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: const Color(0xFFE0F2FE),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Icon(icon, color: electricBlue),
      ),
      title: Text(label, style: const TextStyle(color: mutedInk, fontSize: 12)),
      subtitle: Text(
        value,
        style: const TextStyle(
          color: navy,
          fontSize: 16,
          fontWeight: FontWeight.w900,
        ),
      ),
      trailing: const Icon(Icons.edit_calendar_rounded, color: electricBlue),
      onTap: onTap,
    );
  }
}
