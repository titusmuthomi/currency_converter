import 'dart:convert';

import 'package:currency_converter/rates.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

String body() => jsonEncode({
      'result': 'success',
      'rates': {...fallbackRates, 'EUR': 0.5, 'ZZZ': 3},
    });

void main() {
  test('convert uses USD-based rates', () {
    expect(convert(100, 'USD', 'EUR', fallbackRates), closeTo(92, 1e-9));
    expect(convert(92, 'EUR', 'USD', fallbackRates), closeTo(100, 1e-9));
    expect(convert(0, 'USD', 'JPY', fallbackRates), 0);
    expect(() => convert(1, 'USD', 'XXX', fallbackRates), throwsArgumentError);
  });

  test('parseRates accepts good bodies and rejects bad ones', () {
    expect(parseRates(body())!['EUR'], 0.5);
    expect(parseRates('not json'), isNull);
    expect(parseRates('{"rates": {"EUR": 1}}'), isNull);
  });

  test('loadRates returns live rates and caches them', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final client = MockClient((_) async => http.Response(body(), 200));
    final r = await loadRates(client: client, prefs: prefs);
    expect(r.source, RateSource.live);
    expect(r.rates['EUR'], 0.5);
    expect(cachedRates(prefs)!.rates['EUR'], 0.5);
  });

  test('loadRates falls back to cache, then built-in', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final failing = MockClient((_) async => throw Exception('offline'));
    expect((await loadRates(client: failing, prefs: prefs)).source,
        RateSource.builtIn);

    final ok = MockClient((_) async => http.Response(body(), 200));
    await loadRates(client: ok, prefs: prefs);
    final r = await loadRates(client: failing, prefs: prefs);
    expect(r.source, RateSource.cached);
    expect(r.rates['EUR'], 0.5);

    final bad = MockClient((_) async => http.Response('oops', 500));
    expect((await loadRates(client: bad)).source, RateSource.builtIn);
  });
}
