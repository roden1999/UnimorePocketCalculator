import 'package:flutter/material.dart';

import '../services/app_text.dart';
import '../state/app_controller.dart';
import '../theme.dart';

class AppScaffold extends StatelessWidget {
  const AppScaffold({
    required this.title,
    required this.body,
    this.currentRoute,
    this.actions,
    this.darkHeader = true,
    super.key,
  });

  final String title;
  final Widget body;
  final String? currentRoute;
  final List<Widget>? actions;
  final bool darkHeader;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: false,
      appBar: AppBar(
        backgroundColor: darkHeader ? navy : surfaceBlue,
        foregroundColor: darkHeader ? Colors.white : navy,
        toolbarHeight: 72,
        titleSpacing: 4,
        title: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: darkHeader ? .10 : 1),
                borderRadius: BorderRadius.circular(13),
              ),
              child: Image.asset('assets/images/upc.png'),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ],
        ),
        actions: actions,
      ),
      drawer: _NavigationDrawer(currentRoute: currentRoute),
      body: SafeArea(top: false, child: body),
    );
  }
}

class _NavigationDrawer extends StatelessWidget {
  const _NavigationDrawer({this.currentRoute});

  final String? currentRoute;

  @override
  Widget build(BuildContext context) {
    return Drawer(
      width: MediaQuery.sizeOf(context).width.clamp(280, 340).toDouble(),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.horizontal(right: Radius.circular(30)),
      ),
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(24, 58, 24, 26),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [deepNavy, Color(0xFF075985), electricBlue],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.only(bottomRight: Radius.circular(32)),
            ),
            child: Row(
              children: [
                Container(
                  width: 82,
                  height: 82,
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: .12),
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: .16),
                    ),
                  ),
                  child: Image.asset('assets/images/upc.png'),
                ),
                const SizedBox(width: 16),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'UNIMORE',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 1.4,
                        ),
                      ),
                      SizedBox(height: 3),
                      Text(
                        'Pocket Calculator',
                        style: TextStyle(color: Colors.white70, fontSize: 13),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(12, 18, 12, 8),
              children: [
                const Padding(
                  padding: EdgeInsets.fromLTRB(14, 0, 14, 8),
                  child: Text(
                    'EXPLORE',
                    style: TextStyle(
                      color: mutedInk,
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.4,
                    ),
                  ),
                ),
                _item(context, '/', Icons.home_rounded, 'Home'),
                _item(
                  context,
                  '/calculators',
                  Icons.calculate_rounded,
                  'Calculator Menu',
                ),
                _item(
                  context,
                  '/gauge-chart',
                  Icons.table_chart_rounded,
                  'Gauge Chart',
                ),
                _item(
                  context,
                  '/roof-length',
                  Icons.roofing_rounded,
                  'Roof Length',
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 8),
                  child: Divider(),
                ),
                _item(context, '/history', Icons.history_rounded, 'History'),
                _item(
                  context,
                  '/quotation',
                  Icons.request_quote_rounded,
                  'Quotation',
                ),
                _item(context, '/settings', Icons.settings_rounded, 'Settings'),
              ],
            ),
          ),
          Container(
            margin: const EdgeInsets.all(18),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: surfaceBlue,
              borderRadius: BorderRadius.circular(18),
            ),
            child: const Row(
              children: [
                Icon(Icons.verified_rounded, color: electricBlue, size: 20),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Version 1.2.1',
                    style: TextStyle(color: navy, fontWeight: FontWeight.w800),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _item(
    BuildContext context,
    String route,
    IconData icon,
    String label,
  ) {
    final selected = route == currentRoute;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: ListTile(
        selected: selected,
        selectedColor: const Color(0xFF0369A1),
        selectedTileColor: const Color(0xFFE0F2FE),
        leading: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: selected ? Colors.white : surfaceBlue,
            borderRadius: BorderRadius.circular(13),
          ),
          child: Icon(icon, size: 21),
        ),
        title: Text(
          tr(context, label),
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        trailing: selected ? const Icon(Icons.chevron_right_rounded) : null,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        onTap: () {
          Navigator.pop(context);
          if (!selected) {
            AppScope.of(context, listen: false).recordRoute(route);
            Navigator.pushNamedAndRemoveUntil(context, route, (_) => false);
          }
        },
      ),
    );
  }
}
