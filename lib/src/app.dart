import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'models/app_models.dart';
import 'screens/age_screen.dart';
import 'screens/basic_calculator_screen.dart';
import 'screens/calculator_menu_screen.dart';
import 'screens/coil_weight_screen.dart';
import 'screens/currency_screen.dart';
import 'screens/gauge_chart_screen.dart';
import 'screens/history_screen.dart';
import 'screens/home_screen.dart';
import 'screens/material_shapes_screen.dart';
import 'screens/metal_calculator_screen.dart';
import 'screens/quotation_screen.dart';
import 'screens/roof_length_screen.dart';
import 'screens/settings_screen.dart';
import 'state/app_controller.dart';
import 'theme.dart';

class UnimoreApp extends StatefulWidget {
  const UnimoreApp({this.controller, super.key});

  final AppController? controller;

  @override
  State<UnimoreApp> createState() => _UnimoreAppState();
}

class _UnimoreAppState extends State<UnimoreApp> {
  late final AppController _controller = widget.controller ?? AppController();

  @override
  void initState() {
    super.initState();
    if (widget.controller == null) _controller.load();
  }

  @override
  void dispose() {
    if (widget.controller == null) _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppScope(
      controller: _controller,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) => MaterialApp(
          title: 'Unimore Pocket Calculator',
          debugShowCheckedModeBanner: false,
          theme: buildTheme(),
          darkTheme: buildTheme(brightness: Brightness.dark),
          themeMode: _controller.themeMode,
          locale: _controller.language == AppLanguage.filipino
              ? const Locale('fil')
              : const Locale('en'),
          supportedLocales: const [Locale('en'), Locale('fil')],
          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          initialRoute: '/',
          routes: {
            '/': (_) => const HomeScreen(),
            '/calculators': (_) => const CalculatorMenuScreen(),
            '/calculator': (_) => const BasicCalculatorScreen(),
            '/coil-weight': (_) => const CoilWeightScreen(),
            '/weight': (context) => MetalCalculatorScreen(
              kind: MetalValue.weight,
              initialThicknessMm: _gaugeArgument(context),
            ),
            '/length': (context) => MetalCalculatorScreen(
              kind: MetalValue.length,
              initialThicknessMm: _gaugeArgument(context),
            ),
            '/width': (context) => MetalCalculatorScreen(
              kind: MetalValue.width,
              initialThicknessMm: _gaugeArgument(context),
            ),
            '/thickness': (_) =>
                const MetalCalculatorScreen(kind: MetalValue.thickness),
            '/shapes': (_) => const MaterialShapesScreen(),
            '/currency': (_) => const CurrencyScreen(),
            '/age': (_) => const AgeScreen(),
            '/gauge-chart': (_) => const GaugeChartScreen(),
            '/roof-length': (_) => const RoofLengthScreen(),
            '/history': (_) => const HistoryScreen(),
            '/quotation': (_) => const QuotationScreen(),
            '/settings': (_) => const SettingsScreen(),
          },
        ),
      ),
    );
  }

  double? _gaugeArgument(BuildContext context) {
    final arguments = ModalRoute.of(context)?.settings.arguments;
    if (arguments is Map && arguments['gaugeMm'] is num) {
      return (arguments['gaugeMm'] as num).toDouble();
    }
    return null;
  }
}
