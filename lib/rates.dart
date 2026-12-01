import 'dart:convert';

import 'package:http/http.dart' as http;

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

/// Converts [amount] from [from] to [to] using rates per 1 USD.
double convert(double amount, String from, String to, Map<String, double> rates) {
  final fromRate = rates[from];
  final toRate = rates[to];
  if (fromRate == null || toRate == null || fromRate == 0) {
    throw ArgumentError('Unknown currency');
  }
  return amount / fromRate * toRate;
}

/// Tries to fetch live rates from a free, key-less API.
/// Returns [fallbackRates] on any failure.
Future<Map<String, double>> loadRates({http.Client? client}) async {
  final c = client ?? http.Client();
  try {
    final res = await c
        .get(Uri.parse('https://open.er-api.com/v6/latest/USD'))
        .timeout(const Duration(seconds: 5));
    if (res.statusCode != 200) return fallbackRates;
    final data = jsonDecode(res.body) as Map<String, dynamic>;
    final raw = data['rates'] as Map<String, dynamic>;
    final live = <String, double>{};
    for (final code in fallbackRates.keys) {
      final v = raw[code];
      if (v is num) live[code] = v.toDouble();
    }
    return live.length == fallbackRates.length ? live : fallbackRates;
  } catch (_) {
    return fallbackRates;
  } finally {
    if (client == null) c.close();
  }
}
