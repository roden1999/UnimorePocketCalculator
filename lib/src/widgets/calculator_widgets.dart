import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/app_models.dart';
import '../services/app_text.dart';
import '../services/record_service.dart';
import '../theme.dart';

class ResponsivePage extends StatelessWidget {
  const ResponsivePage({required this.child, this.maxWidth = 900, super.key});

  final Widget child;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: child,
      ),
    );
  }
}

class CalculatorPageIntro extends StatelessWidget {
  const CalculatorPageIntro({
    required this.title,
    required this.description,
    super.key,
  });

  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
            color: dark ? Colors.white : navy,
            fontWeight: FontWeight.w900,
            letterSpacing: -.5,
          ),
        ),
        const SizedBox(height: 5),
        Text(description, style: const TextStyle(color: mutedInk, height: 1.4)),
      ],
    );
  }
}

class ResultPanel extends StatelessWidget {
  const ResultPanel({
    required this.title,
    required this.value,
    required this.unit,
    this.icon = Icons.calculate_rounded,
    this.accent = electricBlue,
    super.key,
  });

  final String title;
  final double value;
  final String unit;
  final IconData icon;
  final Color accent;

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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: .18),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(icon, color: accent, size: 24),
              ),
              const SizedBox(width: 12),
              Text(
                title,
                style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: .08),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  unit,
                  style: const TextStyle(
                    color: Colors.white70,
                    fontWeight: FontWeight.w800,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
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
          const SizedBox(height: 3),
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
    );
  }
}

class InputsCard extends StatelessWidget {
  const InputsCard({required this.children, this.footer, super.key});

  final List<Widget> children;
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            for (var index = 0; index < children.length; index++) ...[
              children[index],
              if (index != children.length - 1) const SizedBox(height: 12),
            ],
            if (footer != null) ...[const SizedBox(height: 14), footer!],
          ],
        ),
      ),
    );
  }
}

class NumericInput extends StatelessWidget {
  const NumericInput({
    required this.controller,
    required this.label,
    required this.unit,
    required this.onChanged,
    this.icon = Icons.straighten_rounded,
    super.key,
  });

  final TextEditingController controller;
  final String label;
  final String unit;
  final IconData icon;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return TextField(
      controller: controller,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      textInputAction: TextInputAction.next,
      onChanged: onChanged,
      style: TextStyle(
        color: dark ? Colors.white : navy,
        fontWeight: FontWeight.w800,
      ),
      decoration: InputDecoration(
        labelText: label,
        suffixText: unit,
        suffixStyle: const TextStyle(
          color: mutedInk,
          fontWeight: FontWeight.w800,
        ),
        prefixIcon: Padding(
          padding: const EdgeInsets.all(10),
          child: Container(
            decoration: BoxDecoration(
              color: const Color(0xFFE0F2FE),
              borderRadius: BorderRadius.circular(11),
            ),
            child: Icon(icon, color: const Color(0xFF0284C7), size: 20),
          ),
        ),
      ),
    );
  }
}

class CalculatorActions extends StatelessWidget {
  const CalculatorActions({
    required this.onClear,
    required this.onCompute,
    super.key,
  });

  final VoidCallback onClear;
  final VoidCallback onCompute;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton.icon(
            onPressed: onClear,
            icon: const Icon(Icons.refresh_rounded),
            label: Text(tr(context, 'Reset')),
            style: OutlinedButton.styleFrom(
              foregroundColor: navy,
              padding: const EdgeInsets.symmetric(vertical: 15),
              side: const BorderSide(color: Color(0xFFCBD5E1)),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          flex: 2,
          child: FilledButton.icon(
            onPressed: onCompute,
            icon: const Icon(Icons.bolt_rounded),
            label: Text(tr(context, 'Calculate')),
          ),
        ),
      ],
    );
  }
}

class DensityPill extends StatelessWidget {
  const DensityPill({
    this.density = 7.85,
    this.material = 'Carbon steel',
    super.key,
  });

  final double density;
  final String material;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 9),
      decoration: BoxDecoration(
        color: const Color(0xFFF1F5F9),
        borderRadius: BorderRadius.circular(30),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.science_outlined, color: mutedInk, size: 17),
          const SizedBox(width: 7),
          Text(
            '$material  ${density.toStringAsFixed(2)} g/cm³',
            style: const TextStyle(
              color: mutedInk,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class MaterialDensitySelector extends StatelessWidget {
  const MaterialDensitySelector({
    required this.selectedIndex,
    required this.customDensityController,
    required this.onChanged,
    super.key,
  });

  final int selectedIndex;
  final TextEditingController customDensityController;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        DropdownButtonFormField<int>(
          initialValue: selectedIndex,
          decoration: const InputDecoration(
            labelText: 'Material',
            prefixIcon: Icon(Icons.layers_rounded),
          ),
          items: [
            for (var index = 0; index < materialOptions.length; index++)
              DropdownMenuItem(
                value: index,
                child: Text(materialOptions[index].name),
              ),
          ],
          onChanged: (value) {
            if (value != null) onChanged(value);
          },
        ),
        if (selectedIndex == materialOptions.length - 1) ...[
          const SizedBox(height: 12),
          NumericInput(
            controller: customDensityController,
            label: 'Custom density',
            unit: 'g/cm³',
            icon: Icons.science_rounded,
            onChanged: (_) => onChanged(selectedIndex),
          ),
        ],
      ],
    );
  }
}

class ResultTools extends StatelessWidget {
  const ResultTools({
    required this.recordBuilder,
    this.enabled = true,
    super.key,
  });

  final CalculationRecord Function(String project) recordBuilder;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton.icon(
            onPressed: enabled ? () => _save(context) : null,
            icon: const Icon(Icons.bookmark_add_rounded),
            label: Text(tr(context, 'Save result')),
          ),
        ),
        const SizedBox(width: 8),
        IconButton.filledTonal(
          tooltip: tr(context, 'Copy'),
          onPressed: enabled
              ? () => RecordService.copy(context, recordBuilder(''))
              : null,
          icon: const Icon(Icons.copy_rounded),
        ),
        const SizedBox(width: 8),
        IconButton.filledTonal(
          tooltip: tr(context, 'Share'),
          onPressed: enabled
              ? () => RecordService.shareText(context, recordBuilder(''))
              : null,
          icon: const Icon(Icons.share_rounded),
        ),
      ],
    );
  }

  Future<void> _save(BuildContext context) async {
    final controller = TextEditingController();
    final project = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(tr(context, 'Save result')),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: InputDecoration(
            labelText: tr(context, 'Project name'),
            hintText: 'Optional',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, controller.text.trim()),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (project == null || !context.mounted) return;
    await RecordService.save(context, recordBuilder(project));
  }
}

double parseInput(TextEditingController controller) {
  final text = controller.text.trim().replaceAll(',', '');
  return text.isEmpty ? 0 : double.parse(text);
}

void showCalculationError(BuildContext context, Object error) {
  final message = error is FormatException
      ? error.message
      : 'Enter valid numeric values.';
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message.toString())));
}
