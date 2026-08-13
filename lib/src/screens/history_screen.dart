import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../services/app_text.dart';
import '../services/record_service.dart';
import '../state/app_controller.dart';
import '../theme.dart';
import '../widgets/app_scaffold.dart';
import '../widgets/calculator_widgets.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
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
    final records = controller.history.where((record) {
      final source = '${record.title} ${record.project} ${record.summary}'
          .toLowerCase();
      return source.contains(_query.toLowerCase());
    }).toList();
    return AppScaffold(
      title: tr(context, 'History'),
      currentRoute: '/history',
      actions: [
        if (controller.history.isNotEmpty)
          IconButton(
            tooltip: 'Clear history',
            onPressed: () => _confirmClear(context, controller),
            icon: const Icon(Icons.delete_sweep_rounded),
          ),
      ],
      body: ResponsivePage(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 18, 18, 12),
              child: TextField(
                controller: _search,
                decoration: const InputDecoration(
                  labelText: 'Search projects and results',
                  prefixIcon: Icon(Icons.search_rounded),
                ),
                onChanged: (value) => setState(() => _query = value.trim()),
              ),
            ),
            Expanded(
              child: records.isEmpty
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(32),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.history_toggle_off_rounded,
                              size: 58,
                              color: mutedInk,
                            ),
                            const SizedBox(height: 14),
                            Text(
                              tr(context, 'No saved calculations yet.'),
                              textAlign: TextAlign.center,
                              style: const TextStyle(color: mutedInk),
                            ),
                          ],
                        ),
                      ),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(18, 4, 18, 24),
                      itemCount: records.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 10),
                      itemBuilder: (context, index) {
                        final record = records[index];
                        final actualIndex = controller.history.indexOf(record);
                        return Dismissible(
                          key: ValueKey(record.id),
                          direction: DismissDirection.endToStart,
                          background: Container(
                            alignment: Alignment.centerRight,
                            padding: const EdgeInsets.only(right: 24),
                            decoration: BoxDecoration(
                              color: Colors.red.shade700,
                              borderRadius: BorderRadius.circular(24),
                            ),
                            child: const Icon(
                              Icons.delete_rounded,
                              color: Colors.white,
                            ),
                          ),
                          onDismissed: (_) async {
                            await controller.deleteCalculation(actualIndex);
                            if (!context.mounted) return;
                            ScaffoldMessenger.of(context)
                              ..hideCurrentSnackBar()
                              ..showSnackBar(
                                SnackBar(
                                  content: const Text('Calculation deleted.'),
                                  action: SnackBarAction(
                                    label: 'UNDO',
                                    onPressed: controller.undoDelete,
                                  ),
                                ),
                              );
                          },
                          child: Card(
                            child: ExpansionTile(
                              leading: CircleAvatar(
                                backgroundColor: electricBlue.withValues(
                                  alpha: .12,
                                ),
                                child: const Icon(Icons.calculate_rounded),
                              ),
                              title: Text(
                                record.project.isEmpty
                                    ? record.title
                                    : record.project,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                              subtitle: Text(
                                '${record.title} • ${DateFormat('MMM d, y • h:mm a').format(record.createdAt)}',
                              ),
                              trailing: Text(
                                record.summary,
                                style: const TextStyle(
                                  color: electricBlue,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                              childrenPadding: const EdgeInsets.fromLTRB(
                                18,
                                0,
                                18,
                                14,
                              ),
                              children: [
                                for (final detail in record.details.entries)
                                  Padding(
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 3,
                                    ),
                                    child: Row(
                                      children: [
                                        Expanded(child: Text(detail.key)),
                                        Text(
                                          detail.value,
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w800,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                const SizedBox(height: 10),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.end,
                                  children: [
                                    IconButton.filledTonal(
                                      tooltip: 'Copy',
                                      onPressed: () =>
                                          RecordService.copy(context, record),
                                      icon: const Icon(Icons.copy_rounded),
                                    ),
                                    const SizedBox(width: 8),
                                    IconButton.filledTonal(
                                      tooltip: 'Share',
                                      onPressed: () => RecordService.shareText(
                                        context,
                                        record,
                                      ),
                                      icon: const Icon(Icons.share_rounded),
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

  Future<void> _confirmClear(
    BuildContext context,
    AppController controller,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear calculation history?'),
        content: const Text('This cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Clear'),
          ),
        ],
      ),
    );
    if (confirmed == true) await controller.clearHistory();
  }
}
