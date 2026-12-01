import 'package:flutter/material.dart';

import 'rates.dart';

void main() => runApp(const CurrencyApp());

class CurrencyApp extends StatelessWidget {
  const CurrencyApp({super.key, this.loader = loadRates});

  /// Injectable for tests.
  final Future<Map<String, double>> Function() loader;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Currency Converter',
      theme: ThemeData(colorSchemeSeed: Colors.teal, useMaterial3: true),
      home: ConverterPage(loader: loader),
    );
  }
}

class ConverterPage extends StatefulWidget {
  const ConverterPage({super.key, required this.loader});

  final Future<Map<String, double>> Function() loader;

  @override
  State<ConverterPage> createState() => _ConverterPageState();
}

class _ConverterPageState extends State<ConverterPage> {
  final _controller = TextEditingController(text: '100');
  Map<String, double> _rates = fallbackRates;
  String _from = 'USD';
  String _to = 'EUR';

  @override
  void initState() {
    super.initState();
    widget.loader().then((r) {
      if (mounted) setState(() => _rates = r);
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final amount = double.tryParse(_controller.text);
    final result =
        amount == null ? null : convert(amount, _from, _to, _rates);
    final codes = _rates.keys.toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Currency Converter')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _controller,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(
                labelText: 'Amount',
                border: OutlineInputBorder(),
              ),
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: DropdownButton<String>(
                    isExpanded: true,
                    value: _from,
                    items: [
                      for (final c in codes)
                        DropdownMenuItem(value: c, child: Text(c)),
                    ],
                    onChanged: (v) => setState(() => _from = v!),
                  ),
                ),
                IconButton(
                  tooltip: 'Swap',
                  icon: const Icon(Icons.swap_horiz),
                  onPressed: () => setState(() {
                    final t = _from;
                    _from = _to;
                    _to = t;
                  }),
                ),
                Expanded(
                  child: DropdownButton<String>(
                    isExpanded: true,
                    value: _to,
                    items: [
                      for (final c in codes)
                        DropdownMenuItem(value: c, child: Text(c)),
                    ],
                    onChanged: (v) => setState(() => _to = v!),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            Text(
              result == null
                  ? 'Enter a valid amount'
                  : '${result.toStringAsFixed(2)} $_to',
              key: const Key('result'),
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.headlineMedium,
            ),
          ],
        ),
      ),
    );
  }
}
