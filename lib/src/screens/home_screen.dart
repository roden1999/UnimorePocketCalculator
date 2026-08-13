import 'package:flutter/material.dart';

import '../services/app_text.dart';
import '../state/app_controller.dart';
import '../theme.dart';
import '../widgets/app_scaffold.dart';
import 'calculator_menu_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = AppScope.of(context);
    final favoriteItems = calculatorItems
        .where((item) => controller.favorites.contains(item.route))
        .toList();
    final recentItems = controller.recentRoutes
        .map((route) => calculatorItems.where((item) => item.route == route))
        .where((items) => items.isNotEmpty)
        .map((items) => items.first)
        .take(4)
        .toList();
    return AppScaffold(
      title: 'Unimore Pocket Calculator',
      currentRoute: '/',
      actions: [
        IconButton(
          tooltip: tr(context, 'Settings'),
          onPressed: () => Navigator.pushNamed(context, '/settings'),
          icon: const Icon(Icons.settings_rounded),
        ),
      ],
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [deepNavy, Color(0xFF0C4A6E), Color(0xFF0E7490)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Stack(
          children: [
            const Positioned(top: -80, right: -70, child: _Glow(size: 240)),
            const Positioned(bottom: 80, left: -100, child: _Glow(size: 260)),
            SafeArea(
              top: false,
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final compact = constraints.maxHeight < 720;
                  return SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(22, 28, 22, 22),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight: constraints.maxHeight - 50,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const _Eyebrow(),
                          SizedBox(height: compact ? 18 : 28),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Work smarter.\nMeasure faster.',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: compact ? 34 : 42,
                                        height: 1.05,
                                        fontWeight: FontWeight.w900,
                                        letterSpacing: -1.3,
                                      ),
                                    ),
                                    const SizedBox(height: 14),
                                    const Text(
                                      'Practical metal, measurement, and daily tools built for work on the floor.',
                                      style: TextStyle(
                                        color: Colors.white70,
                                        fontSize: 15,
                                        height: 1.5,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 12),
                              Container(
                                width: compact ? 118 : 148,
                                height: compact ? 118 : 148,
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: .10),
                                  borderRadius: BorderRadius.circular(38),
                                  border: Border.all(
                                    color: Colors.white.withValues(alpha: .14),
                                  ),
                                ),
                                child: Image.asset('assets/images/upc.png'),
                              ),
                            ],
                          ),
                          SizedBox(height: compact ? 24 : 38),
                          SizedBox(
                            width: double.infinity,
                            child: FilledButton.icon(
                              onPressed: () =>
                                  Navigator.pushNamed(context, '/calculators'),
                              icon: const Icon(Icons.calculate_rounded),
                              label: Text(tr(context, 'Explore calculators')),
                              style: FilledButton.styleFrom(
                                backgroundColor: Colors.white,
                                foregroundColor: const Color(0xFF075985),
                                padding: const EdgeInsets.symmetric(
                                  vertical: 17,
                                ),
                                textStyle: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 14),
                          Row(
                            children: [
                              Expanded(
                                child: _QuickLink(
                                  icon: Icons.table_chart_rounded,
                                  label: 'Gauge chart',
                                  route: '/gauge-chart',
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: _QuickLink(
                                  icon: Icons.roofing_rounded,
                                  label: 'Roof length',
                                  route: '/roof-length',
                                ),
                              ),
                            ],
                          ),
                          if (favoriteItems.isNotEmpty) ...[
                            const SizedBox(height: 20),
                            _ToolStrip(
                              title: tr(context, 'Favorites'),
                              icon: Icons.star_rounded,
                              items: favoriteItems,
                            ),
                          ],
                          if (recentItems.isNotEmpty) ...[
                            const SizedBox(height: 16),
                            _ToolStrip(
                              title: tr(context, 'Recent tools'),
                              icon: Icons.history_rounded,
                              items: recentItems,
                            ),
                          ],
                          SizedBox(height: compact ? 24 : 40),
                          const Divider(color: Colors.white24),
                          const SizedBox(height: 14),
                          const Row(
                            children: [
                              Icon(
                                Icons.shield_outlined,
                                color: Colors.white54,
                                size: 18,
                              ),
                              SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  'Built for Unimore • Copyright © 2021',
                                  style: TextStyle(
                                    color: Colors.white60,
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                              Text(
                                'v1.2.1',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ToolStrip extends StatelessWidget {
  const _ToolStrip({
    required this.title,
    required this.icon,
    required this.items,
  });

  final String title;
  final IconData icon;
  final List<CalculatorItem> items;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, color: const Color(0xFF7DD3FC), size: 19),
            const SizedBox(width: 7),
            Text(
              title,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w900,
              ),
            ),
          ],
        ),
        const SizedBox(height: 9),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              for (final item in items)
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ActionChip(
                    avatar: const Icon(Icons.calculate_rounded, size: 17),
                    label: Text(item.title),
                    onPressed: () {
                      AppScope.of(
                        context,
                        listen: false,
                      ).recordRoute(item.route);
                      Navigator.pushNamed(context, item.route);
                    },
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Eyebrow extends StatelessWidget {
  const _Eyebrow();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: .10),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: Colors.white.withValues(alpha: .14)),
      ),
      child: const Text(
        'METAL  •  MEASURE  •  CONVERT',
        style: TextStyle(
          color: Color(0xFFBAE6FD),
          fontSize: 11,
          fontWeight: FontWeight.w900,
          letterSpacing: 1.2,
        ),
      ),
    );
  }
}

class _QuickLink extends StatelessWidget {
  const _QuickLink({
    required this.icon,
    required this.label,
    required this.route,
  });

  final IconData icon;
  final String label;
  final String route;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white.withValues(alpha: .09),
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () => Navigator.pushNamed(context, route),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 15),
          child: Row(
            children: [
              Icon(icon, color: const Color(0xFF7DD3FC), size: 22),
              const SizedBox(width: 9),
              Expanded(
                child: Text(
                  label,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const Icon(
                Icons.arrow_forward_rounded,
                color: Colors.white54,
                size: 18,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Glow extends StatelessWidget {
  const _Glow({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: electricBlue.withValues(alpha: .10),
        ),
      ),
    );
  }
}
