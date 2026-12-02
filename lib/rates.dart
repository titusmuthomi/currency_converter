import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

/// Static fallback rates, expressed as units per 1 USD.
const Map<String, double> fallbackRates = {
  'USD': 1.0,
  'EUR': 0.92,
  'GBP': 0.79,
  'JPY': 150.0,
  'CAD': 1.36,
  'AUD': 1.52,
  'CHF': 0.88,
  'INR': 83.0,
};

const Map<String, String> currencyNames = {
  'USD': 'US Dollar',
  'EUR': 'Euro',
  'GBP': 'British Pound',
  'JPY': 'Japanese Yen',
  'CAD': 'Canadian Dollar',
  'AUD': 'Australian Dollar',
  'CHF': 'Swiss Franc',
  'INR': 'Indian Rupee',
};

const String ratesUrl = 'https://open.er-api.com/v6/latest/USD';
const String ratesCacheKey = 'rates_cache';

enum RateSource { live, cached, builtIn }

class RatesResult {
  const RatesResult(this.rates, this.source, [this.updated]);

  final Map<String, double> rates;
  final RateSource source;
  final DateTime? updated;

  String get label => switch (source) {
        RateSource.live => 'Live rates',
        RateSource.cached => 'Cached rates (offline)',
        RateSource.builtIn => 'Built-in rates (offline)',
      };
}

const RatesResult builtInRates = RatesResult(fallbackRates, RateSource.builtIn);

/// Converts [amount] from [from] to [to] using rates per 1 USD.
double convert(
    double amount, String from, String to, Map<String, double> rates) {
  final fromRate = rates[from];
  final toRate = rates[to];
  if (fromRate == null || toRate == null || fromRate == 0) {
    throw ArgumentError('Unknown currency');
  }
  return amount / fromRate * toRate;
}

/// Extracts the supported currencies from an API response body.
/// Returns null if the body is malformed or lacks a supported currency.
Map<String, double>? parseRates(String body) {
  try {
    final data = jsonDecode(body) as Map<String, dynamic>;
    final raw = data['rates'] as Map<String, dynamic>;
    final live = <String, double>{};
    for (final code in fallbackRates.keys) {
      final v = raw[code];
      if (v is num && v > 0) live[code] = v.toDouble();
    }
    return live.length == fallbackRates.length ? live : null;
  } catch (_) {
    return null;
  }
}

/// Reads previously stored live rates, if any.
RatesResult? cachedRates(SharedPreferences? prefs) {
  final raw = prefs?.getString(ratesCacheKey);
  if (raw == null) return null;
  try {
    final data = jsonDecode(raw) as Map<String, dynamic>;
    final rates = parseRates(jsonEncode({'rates': data['rates']}));
    if (rates == null) return null;
    return RatesResult(
        rates, RateSource.cached, DateTime.tryParse('${data['updated']}'));
  } catch (_) {
    return null;
  }
}

/// Tries a free, key-less API; on failure uses cached rates, then the static
/// table. Never throws.
Future<RatesResult> loadRates({
  http.Client? client,
  SharedPreferences? prefs,
}) async {
  final c = client ?? http.Client();
  try {
    final res = await c
        .get(Uri.parse(ratesUrl))
        .timeout(const Duration(seconds: 5));
    if (res.statusCode == 200) {
      final live = parseRates(res.body);
      if (live != null) {
        final now = DateTime.now();
        try {
          await prefs?.setString(ratesCacheKey,
              jsonEncode({'updated': now.toIso8601String(), 'rates': live}));
        } catch (_) {}
        return RatesResult(live, RateSource.live, now);
      }
    }
  } catch (_) {
    // Offline, timeout, bad response: fall through to the fallbacks.
  } finally {
    if (client == null) c.close();
  }
  return cachedRates(prefs) ?? builtInRates;
}
