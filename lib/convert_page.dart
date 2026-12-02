import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'history.dart';
import 'rates.dart';
import 'theme.dart';
import 'validation.dart';

class ConvertPage extends StatefulWidget {
  const ConvertPage({
    super.key,
    required this.rates,
    required this.loading,
    required this.onRefresh,
    required this.onSave,
  });

  final RatesResult rates;
  final bool loading;
  final VoidCallback onRefresh;
  final void Function(HistoryEntry entry) onSave;

  @override
  State<ConvertPage> createState() => _ConvertPageState();
}

class _ConvertPageState extends State<ConvertPage> {
  final _controller = TextEditingController(text: '100');
  String _from = 'USD';
  String _to = 'EUR';

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _save(double amount, double result) {
    widget.onSave(HistoryEntry(
      amount: amount,
      from: _from,
      to: _to,
      result: result,
      time: DateTime.now(),
    ));
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(const SnackBar(content: Text('Saved to history')));
  }

  Widget _dropdown(String value, ValueChanged<String> onChanged) {
    return DropdownButton<String>(
      isExpanded: true,
      value: value,
      items: [
        for (final c in widget.rates.rates.keys)
          DropdownMenuItem(value: c, child: Text(c)),
      ],
      onChanged: (v) {
        if (v != null) onChanged(v);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final rates = widget.rates.rates;
    final error = validateAmount(_controller.text);
    final amount = error == null ? parseAmount(_controller.text) : null;
    final result =
        amount == null ? null : convert(amount, _from, _to, rates);
    final scheme = Theme.of(context).colorScheme;
    final updated = widget.rates.updated;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        TextField(
          key: const Key('amount'),
          controller: _controller,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.]'))],
          decoration: InputDecoration(
            labelText: 'Amount',
            errorText: error,
            border: kFieldBorder,
          ),
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(child: _dropdown(_from, (v) => setState(() => _from = v))),
            IconButton(
              key: const Key('swap'),
              tooltip: 'Swap currencies',
              icon: const Icon(Icons.swap_horiz),
              onPressed: () => setState(() {
                final t = _from;
                _from = _to;
                _to = t;
              }),
            ),
            Expanded(child: _dropdown(_to, (v) => setState(() => _to = v))),
          ],
        ),
        const SizedBox(height: 8),
        Card(
          color: scheme.primaryContainer,
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                Semantics(
                  liveRegion: true,
                  child: Text(
                    result == null
                        ? 'Enter a valid amount'
                        : '${formatNumber(result)} $_to',
                    key: const Key('result'),
                    textAlign: TextAlign.center,
                    style:
                        Theme.of(context).textTheme.headlineMedium?.copyWith(
                              color: scheme.onPrimaryContainer,
                            ),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '1 $_from = ${formatNumber(convert(1, _from, _to, rates), decimals: 4)} $_to',
                  key: const Key('rate'),
                  style: TextStyle(color: scheme.onPrimaryContainer),
                ),
                const SizedBox(height: 12),
                FilledButton.icon(
                  key: const Key('save'),
                  onPressed:
                      result == null ? null : () => _save(amount!, result),
                  icon: const Icon(Icons.bookmark_add_outlined),
                  label: const Text('Save to history'),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Icon(
              widget.rates.source == RateSource.live
                  ? Icons.cloud_done_outlined
                  : Icons.cloud_off_outlined,
              size: 18,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                updated == null
                    ? widget.rates.label
                    : '${widget.rates.label} · ${formatTimestamp(updated)}',
                key: const Key('source'),
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
            widget.loading
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : IconButton(
                    key: const Key('refresh'),
                    tooltip: 'Refresh rates',
                    icon: const Icon(Icons.refresh),
                    onPressed: widget.onRefresh,
                  ),
          ],
        ),
        const Divider(),
        Text('Amount in other currencies',
            style: Theme.of(context).textTheme.titleMedium),
        for (final code in rates.keys)
          if (code != _from)
            ListTile(
              key: Key('other-$code'),
              dense: true,
              title: Text(code),
              subtitle: Text(currencyNames[code] ?? code),
              trailing: Text(
                amount == null
                    ? '-'
                    : formatNumber(convert(amount, _from, code, rates)),
                style: Theme.of(context).textTheme.titleMedium,
              ),
              onTap: () => setState(() => _to = code),
            ),
      ],
    );
  }
}
