import 'package:currency_converter/main.dart';
import 'package:currency_converter/rates.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('convert uses USD-based rates', () {
    expect(convert(100, 'USD', 'EUR', fallbackRates), closeTo(92, 1e-9));
    expect(convert(92, 'EUR', 'USD', fallbackRates), closeTo(100, 1e-9));
  });

  testWidgets('shows converted amount using fallback rates', (tester) async {
    await tester.pumpWidget(
      CurrencyApp(loader: () async => fallbackRates),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('result')), findsOneWidget);
    expect(find.text('92.00 EUR'), findsOneWidget);
  });
}
