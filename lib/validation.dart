const double maxAmount = 1e12;

/// Parses a non-negative, finite amount; null when invalid.
double? parseAmount(String text) {
  final v = double.tryParse(text.trim());
  if (v == null || !v.isFinite || v < 0) return null;
  return v;
}

/// Error message for the amount field, or null when valid.
String? validateAmount(String text) {
  if (text.trim().isEmpty) return 'Enter an amount';
  final v = parseAmount(text);
  if (v == null) return 'Enter a valid number';
  if (v > maxAmount) return 'Amount is too large';
  return null;
}

/// Formats with thousands separators, e.g. 1234567.891 -> 1,234,567.89.
String formatNumber(double v, {int decimals = 2}) {
  final parts = v.toStringAsFixed(decimals).split('.');
  final whole = parts[0]
      .replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (m) => ',');
  return parts.length > 1 ? '$whole.${parts[1]}' : whole;
}
