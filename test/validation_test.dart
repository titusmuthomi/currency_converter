import 'package:currency_converter/history.dart';
import 'package:currency_converter/store.dart';
import 'package:currency_converter/validation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('validateAmount', () {
    expect(validateAmount(''), 'Enter an amount');
    expect(validateAmount('  '), 'Enter an amount');
    expect(validateAmount('1.2.3'), 'Enter a valid number');
    expect(validateAmount('.'), 'Enter a valid number');
    expect(validateAmount('1e13'), 'Amount is too large');
    expect(validateAmount('12.5'), isNull);
    expect(parseAmount('12.5'), 12.5);
    expect(parseAmount('-1'), isNull);
  });

  test('formatNumber groups thousands', () {
    expect(formatNumber(92), '92.00');
    expect(formatNumber(1234567.891), '1,234,567.89');
    expect(formatNumber(999.999), '1,000.00');
    expect(formatNumber(0.92, decimals: 4), '0.9200');
  });

  test('history entries round-trip through the store', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final store = ListStore<HistoryEntry>(
      prefs: prefs,
      key: 'h',
      fromJson: HistoryEntry.fromJson,
      toJson: (e) => e.toJson(),
      maxItems: 2,
    );
    expect(store.load(), isEmpty);
    final e = HistoryEntry(
        amount: 100,
        from: 'USD',
        to: 'EUR',
        result: 92,
        time: DateTime(2026, 1, 2, 3, 4));
    await store.save([e, e, e]);
    final loaded = store.load();
    expect(loaded, hasLength(2));
    expect(loaded.first.title, '100.00 USD → 92.00 EUR');
    expect(loaded.first.subtitle, '2026-01-02 03:04');
  });

  test('corrupt stored data is ignored', () async {
    SharedPreferences.setMockInitialValues({'h': '{broken'});
    final prefs = await SharedPreferences.getInstance();
    final store = ListStore<HistoryEntry>(
      prefs: prefs,
      key: 'h',
      fromJson: HistoryEntry.fromJson,
      toJson: (e) => e.toJson(),
    );
    expect(store.load(), isEmpty);
  });
}
