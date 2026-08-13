import 'package:flutter/material.dart';

import '../models/app_models.dart';
import '../services/app_text.dart';
import '../state/app_controller.dart';
import '../theme.dart';
import '../widgets/app_scaffold.dart';
import '../widgets/calculator_widgets.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = AppScope.of(context);
    return AppScaffold(
      title: tr(context, 'Settings'),
      currentRoute: '/settings',
      body: ResponsivePage(
        child: ListView(
          padding: const EdgeInsets.all(18),
          children: [
            const CalculatorPageIntro(
              title: 'Make it yours',
              description: 'Choose your appearance, language, and preferred measurement system.',
            ),
            const SizedBox(height: 18),
            Card(
              child: Column(
                children: [
                  SwitchListTile(
                    secondary: const Icon(Icons.dark_mode_rounded),
                    title: Text(tr(context, 'Dark mode')),
                    subtitle: const Text(
                      'Use a darker interface in low light.',
                    ),
                    value: controller.themeMode == ThemeMode.dark,
                    onChanged: (enabled) => controller.setThemeMode(
                      enabled ? ThemeMode.dark : ThemeMode.light,
                    ),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.language_rounded),
                    title: Text(tr(context, 'Language')),
                    subtitle: SegmentedButton<AppLanguage>(
                      segments: const [
                        ButtonSegment(
                          value: AppLanguage.english,
                          label: Text('English'),
                        ),
                        ButtonSegment(
                          value: AppLanguage.filipino,
                          label: Text('Filipino'),
                        ),
                      ],
                      selected: {controller.language},
                      onSelectionChanged: (value) =>
                          controller.setLanguage(value.first),
                    ),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.straighten_rounded),
                    title: Text(tr(context, 'Unit system')),
                    subtitle: Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: SegmentedButton<UnitSystem>(
                        segments: [
                          ButtonSegment(
                            value: UnitSystem.metric,
                            label: Text(tr(context, 'Metric')),
                          ),
                          ButtonSegment(
                            value: UnitSystem.imperial,
                            label: Text(tr(context, 'Imperial')),
                          ),
                        ],
                        selected: {controller.unitSystem},
                        onSelectionChanged: (value) =>
                            controller.setUnitSystem(value.first),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Card(
              child: const ListTile(
                leading: Icon(Icons.verified_rounded, color: electricBlue),
                title: Text('Unimore Pocket Calculator'),
                subtitle: Text('Version 1.2.1 (6) • Target API 36'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
