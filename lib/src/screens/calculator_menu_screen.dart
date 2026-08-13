import 'package:flutter/material.dart';

import '../services/app_text.dart';
import '../state/app_controller.dart';
import '../theme.dart';
import '../widgets/app_scaffold.dart';

const calculatorItems = <CalculatorItem>[
  CalculatorItem(
    'Basic Calculator',
    'Quick everyday arithmetic',
    '/calculator',
    'assets/images/default.png',
    Color(0xFFE0F2FE),
    Color(0xFF0284C7),
  ),
  CalculatorItem(
    'Coil Weight',
    'Estimate weight from coil dimensions',
    '/coil-weight',
    'assets/images/coil.png',
    Color(0xFFE2E8F0),
    Color(0xFF475569),
  ),
  CalculatorItem(
    'Weight',
    'Calculate sheet or plate weight',
    '/weight',
    'assets/images/weight.png',
    Color(0xFFFFEDD5),
    Color(0xFFEA580C),
  ),
  CalculatorItem(
    'Length',
    'Find material length and piece count',
    '/length',
    'assets/images/length.png',
    Color(0xFFCCFBF1),
    Color(0xFF0F766E),
  ),
  CalculatorItem(
    'Width',
    'Solve material width from weight',
    '/width',
    'assets/images/width.png',
    Color(0xFFEDE9FE),
    Color(0xFF7C3AED),
  ),
  CalculatorItem(
    'Thickness',
    'Solve required material thickness',
    '/thickness',
    'assets/images/thickness.png',
    Color(0xFFFFF7ED),
    Color(0xFFF97316),
  ),
  CalculatorItem(
    'Material Shapes',
    'Bars, pipe, angle, channel, and plate',
    '/shapes',
    'assets/images/weight.png',
    Color(0xFFF1F5F9),
    Color(0xFF0F766E),
  ),
  CalculatorItem(
    'Currency',
    'Live and cached exchange rates',
    '/currency',
    'assets/images/currency-v2.png',
    Color(0xFFECFDF5),
    Color(0xFF059669),
  ),
  CalculatorItem(
    'Age',
    'Calculate age on any selected date',
    '/age',
    'assets/images/age-v2.png',
    Color(0xFFFFF7ED),
    Color(0xFFD97706),
  ),
];

class CalculatorMenuScreen extends StatefulWidget {
  const CalculatorMenuScreen({super.key});

  @override
  State<CalculatorMenuScreen> createState() => _CalculatorMenuScreenState();
}

class _CalculatorMenuScreenState extends State<CalculatorMenuScreen> {
  final _search = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = AppScope.of(context);
    final items =
        calculatorItems
            .where(
              (item) => '${item.title} ${item.description}'
                  .toLowerCase()
                  .contains(_query.toLowerCase()),
            )
            .toList()
          ..sort((a, b) {
            final aFavorite = controller.favorites.contains(a.route);
            final bFavorite = controller.favorites.contains(b.route);
            if (aFavorite == bFavorite) return 0;
            return aFavorite ? -1 : 1;
          });
    final dark = Theme.of(context).brightness == Brightness.dark;
    return AppScaffold(
      title: tr(context, 'Calculator Menu'),
      currentRoute: '/calculators',
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1000),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 24, 20, 18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        tr(context, 'What do you need to calculate?'),
                        style: Theme.of(context).textTheme.headlineMedium
                            ?.copyWith(
                              color: dark ? Colors.white : navy,
                              height: 1.08,
                              fontWeight: FontWeight.w900,
                              letterSpacing: -.7,
                            ),
                      ),
                      const SizedBox(height: 10),
                      const Text(
                        'Choose a tool below. Results update while you type.',
                        style: TextStyle(color: mutedInk, height: 1.4),
                      ),
                      const SizedBox(height: 16),
                      TextField(
                        controller: _search,
                        decoration: InputDecoration(
                          labelText: tr(context, 'Search calculators'),
                          prefixIcon: const Icon(Icons.search_rounded),
                          suffixIcon: _query.isEmpty
                              ? null
                              : IconButton(
                                  onPressed: () {
                                    _search.clear();
                                    setState(() => _query = '');
                                  },
                                  icon: const Icon(Icons.close_rounded),
                                ),
                        ),
                        onChanged: (value) =>
                            setState(() => _query = value.trim()),
                      ),
                      if (controller.favorites.isNotEmpty) ...[
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            const Icon(Icons.star_rounded, color: amber),
                            const SizedBox(width: 7),
                            Text(
                              tr(context, 'Favorites'),
                              style: const TextStyle(
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
          if (items.isEmpty)
            const SliverFillRemaining(
              hasScrollBody: false,
              child: Center(child: Text('No calculator matches your search.')),
            )
          else
            SliverPadding(
              padding: EdgeInsets.symmetric(
                horizontal: MediaQuery.sizeOf(context).width > 1000
                    ? (MediaQuery.sizeOf(context).width - 1000) / 2 + 16
                    : 16,
              ).copyWith(bottom: 26),
              sliver: SliverLayoutBuilder(
                builder: (context, constraints) {
                  final columns = constraints.crossAxisExtent >= 900
                      ? 4
                      : constraints.crossAxisExtent >= 600
                      ? 3
                      : 2;
                  return SliverGrid.builder(
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: columns,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      childAspectRatio: columns == 2 ? .73 : .80,
                    ),
                    itemCount: items.length,
                    itemBuilder: (context, index) => CalculatorTile(
                      item: items[index],
                      favorite: controller.favorites.contains(
                        items[index].route,
                      ),
                      onFavorite: () =>
                          controller.toggleFavorite(items[index].route),
                    ),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}

class CalculatorTile extends StatelessWidget {
  const CalculatorTile({
    required this.item,
    required this.favorite,
    required this.onFavorite,
    super.key,
  });

  final CalculatorItem item;
  final bool favorite;
  final VoidCallback onFavorite;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () {
          AppScope.of(context, listen: false).recordRoute(item.route);
          Navigator.pushNamed(context, item.route);
        },
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Stack(
                  children: [
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: item.softColor,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Hero(
                        tag: item.route,
                        child: Image.asset(item.asset, fit: BoxFit.contain),
                      ),
                    ),
                    Positioned(
                      right: 5,
                      top: 5,
                      child: IconButton.filled(
                        tooltip: favorite
                            ? 'Remove from favorites'
                            : 'Add to favorites',
                        onPressed: onFavorite,
                        style: IconButton.styleFrom(
                          backgroundColor: Colors.white.withValues(alpha: .92),
                          foregroundColor: favorite ? amber : mutedInk,
                        ),
                        icon: Icon(
                          favorite
                              ? Icons.star_rounded
                              : Icons.star_border_rounded,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Text(
                tr(context, item.title),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: dark ? Colors.white : navy,
                  fontSize: 15,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                item.description,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: mutedInk,
                  fontSize: 11,
                  height: 1.3,
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Text(
                    'OPEN',
                    style: TextStyle(
                      color: item.accent,
                      fontSize: 11,
                      fontWeight: FontWeight.w900,
                      letterSpacing: .8,
                    ),
                  ),
                  const Spacer(),
                  Container(
                    width: 30,
                    height: 30,
                    decoration: BoxDecoration(
                      color: item.accent,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.arrow_forward_rounded,
                      color: Colors.white,
                      size: 17,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class CalculatorItem {
  const CalculatorItem(
    this.title,
    this.description,
    this.route,
    this.asset,
    this.softColor,
    this.accent,
  );

  final String title;
  final String description;
  final String route;
  final String asset;
  final Color softColor;
  final Color accent;
}
