import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'home_page.dart';
import 'rates.dart';
import 'theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  runApp(CurrencyApp(prefs: prefs));
}

class CurrencyApp extends StatefulWidget {
  const CurrencyApp({super.key, required this.prefs, this.loader});

  final SharedPreferences prefs;

  /// Injectable for tests; defaults to the network/cache/static loader.
  final Future<RatesResult> Function()? loader;

  @override
  State<CurrencyApp> createState() => _CurrencyAppState();
}

class _CurrencyAppState extends State<CurrencyApp> {
  late ThemeMode _mode = themeModeFromName(widget.prefs.getString(kThemeKey));

  void _cycleTheme() {
    final next = nextThemeMode(_mode);
    setState(() => _mode = next);
    widget.prefs.setString(kThemeKey, next.name);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Currency Converter',
      theme: buildTheme(Colors.teal, Brightness.light),
      darkTheme: buildTheme(Colors.teal, Brightness.dark),
      themeMode: _mode,
      home: HomeShell(
        prefs: widget.prefs,
        loader: widget.loader ?? () => loadRates(prefs: widget.prefs),
        themeMode: _mode,
        onCycleTheme: _cycleTheme,
      ),
    );
  }
}
