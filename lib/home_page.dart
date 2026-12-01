import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'convert_page.dart';
import 'history.dart';
import 'history_page.dart';
import 'rates.dart';
import 'store.dart';
import 'theme.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({
    super.key,
    required this.prefs,
    required this.loader,
    required this.themeMode,
    required this.onCycleTheme,
  });

  final SharedPreferences prefs;
  final Future<RatesResult> Function() loader;
  final ThemeMode themeMode;
  final VoidCallback onCycleTheme;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  late final ListStore<HistoryEntry> _store = ListStore(
    prefs: widget.prefs,
    key: 'history',
    fromJson: HistoryEntry.fromJson,
    toJson: (e) => e.toJson(),
  );
  late List<HistoryEntry> _history = _store.load();
  RatesResult _rates = builtInRates;
  bool _loading = true;
  int _tab = 0;

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  Future<void> _refresh() async {
    if (!_loading) setState(() => _loading = true);
    try {
      final r = await widget.loader();
      if (mounted) setState(() => _rates = r);
    } catch (_) {
      // Keep whatever rates we already have.
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _add(HistoryEntry e) {
    setState(() => _history = [e, ..._history]);
    _store.save(_history);
  }

  void _delete(int i) {
    setState(() => _history = [..._history]..removeAt(i));
    _store.save(_history);
  }

  Future<void> _confirmClear() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Clear history?'),
        content: const Text('All saved conversions will be removed.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            key: const Key('confirm-clear'),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Clear'),
          ),
        ],
      ),
    );
    if (ok == true) {
      setState(() => _history = []);
      await _store.save(_history);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_tab == 0 ? 'Currency Converter' : 'History'),
        actions: [
          if (_tab == 1 && _history.isNotEmpty)
            IconButton(
              key: const Key('clear'),
              tooltip: 'Clear history',
              icon: const Icon(Icons.delete_sweep_outlined),
              onPressed: _confirmClear,
            ),
          ThemeToggleButton(
              mode: widget.themeMode, onPressed: widget.onCycleTheme),
        ],
      ),
      body: IndexedStack(
        index: _tab,
        children: [
          ConvertPage(
            rates: _rates,
            loading: _loading,
            onRefresh: _refresh,
            onSave: _add,
          ),
          HistoryPage(entries: _history, onDelete: _delete),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (i) => setState(() => _tab = i),
        destinations: const [
          NavigationDestination(
            key: Key('nav-convert'),
            icon: Icon(Icons.currency_exchange),
            label: 'Convert',
          ),
          NavigationDestination(
            key: Key('nav-history'),
            icon: Icon(Icons.history),
            label: 'History',
          ),
        ],
      ),
    );
  }
}
