import 'theme.dart';
import 'validation.dart';

class HistoryEntry {
  const HistoryEntry({
    required this.amount,
    required this.from,
    required this.to,
    required this.result,
    required this.time,
  });

  final double amount;
  final String from;
  final String to;
  final double result;
  final DateTime time;

  String get title =>
      '${formatNumber(amount)} $from → ${formatNumber(result)} $to';

  String get subtitle => formatTimestamp(time);

  Map<String, dynamic> toJson() => {
        'amount': amount,
        'from': from,
        'to': to,
        'result': result,
        'time': time.toIso8601String(),
      };

  factory HistoryEntry.fromJson(Map<String, dynamic> j) => HistoryEntry(
        amount: (j['amount'] as num).toDouble(),
        from: j['from'] as String,
        to: j['to'] as String,
        result: (j['result'] as num).toDouble(),
        time: DateTime.parse(j['time'] as String),
      );
}
