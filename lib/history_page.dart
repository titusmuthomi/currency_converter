import 'package:flutter/material.dart';

import 'history.dart';

class HistoryPage extends StatelessWidget {
  const HistoryPage({
    super.key,
    required this.entries,
    required this.onDelete,
  });

  final List<HistoryEntry> entries;
  final void Function(int index) onDelete;

  @override
  Widget build(BuildContext context) {
    if (entries.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text('No saved conversions yet', textAlign: TextAlign.center),
        ),
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.all(8),
      itemCount: entries.length,
      separatorBuilder: (_, __) => const Divider(height: 1),
      itemBuilder: (context, i) => ListTile(
        key: Key('history-$i'),
        leading: const Icon(Icons.history),
        title: Text(entries[i].title),
        subtitle: Text(entries[i].subtitle),
        trailing: IconButton(
          key: Key('delete-$i'),
          tooltip: 'Delete',
          icon: const Icon(Icons.delete_outline),
          onPressed: () => onDelete(i),
        ),
      ),
    );
  }
}
