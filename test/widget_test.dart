import 'package:currency_converter/main.dart';
import 'package:currency_converter/rates.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<SharedPreferences> pumpApp(
  WidgetTester tester, {
  Map<String, Object> initial = const {},
}) async {
  SharedPreferences.setMockInitialValues(initial);
  final prefs = await SharedPreferences.getInstance();
  tester.view.physicalSize = const Size(900, 1800);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(CurrencyApp(
    prefs: prefs,
    loader: () async => builtInRates,
  ));
  await tester.pumpAndSettle();
  return prefs;
}

void main() {
  testWidgets('shows converted amount using fallback rates', (tester) async {
    await pumpApp(tester);
    expect(find.text('92.00 EUR'), findsOneWidget);
    expect(find.text('1 USD = 0.9200 EUR'), findsOneWidget);
    expect(find.text('Built-in rates (offline)'), findsOneWidget);
  });

  testWidgets('updates result when amount changes', (tester) async {
    await pumpApp(tester);
    await tester.enterText(find.byKey(const Key('amount')), '1000');
    await tester.pump();
    expect(find.text('920.00 EUR'), findsOneWidget);
  });

  testWidgets('swap exchanges currencies', (tester) async {
    await pumpApp(tester);
    await tester.tap(find.byKey(const Key('swap')));
    await tester.pump();
    expect(find.text('108.70 USD'), findsOneWidget);
  });

  testWidgets('invalid input shows an error and disables save',
      (tester) async {
    await pumpApp(tester);
    await tester.enterText(find.byKey(const Key('amount')), '1.2.3');
    await tester.pump();
    expect(find.text('Enter a valid number'), findsOneWidget);
    expect(find.text('Enter a valid amount'), findsOneWidget);
    final save = tester.widget<ButtonStyleButton>(find.byKey(const Key('save')));
    expect(save.onPressed, isNull);

    await tester.enterText(find.byKey(const Key('amount')), '');
    await tester.pump();
    expect(find.text('Enter an amount'), findsOneWidget);
  });

  testWidgets('saving adds to history, persists, and can be deleted',
      (tester) async {
    final prefs = await pumpApp(tester);
    await tester.tap(find.byKey(const Key('save')));
    await tester.pump();
    expect(find.text('Saved to history'), findsOneWidget);
    expect(prefs.getString('history'), contains('"EUR"'));

    await tester.tap(find.byKey(const Key('nav-history')));
    await tester.pumpAndSettle();
    expect(find.text('100.00 USD → 92.00 EUR'), findsOneWidget);

    await tester.tap(find.byKey(const Key('delete-0')));
    await tester.pumpAndSettle();
    expect(find.text('No saved conversions yet'), findsOneWidget);
    expect(prefs.getString('history'), '[]');
  });

  testWidgets('history is restored on launch and can be cleared',
      (tester) async {
    await pumpApp(tester, initial: {
      'history':
          '[{"amount":5,"from":"GBP","to":"JPY","result":949.37,"time":"2026-01-02T03:04:00.000"}]',
    });
    await tester.tap(find.byKey(const Key('nav-history')));
    await tester.pumpAndSettle();
    expect(find.text('5.00 GBP → 949.37 JPY'), findsOneWidget);

    await tester.tap(find.byKey(const Key('clear')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('confirm-clear')));
    await tester.pumpAndSettle();
    expect(find.text('No saved conversions yet'), findsOneWidget);
  });

  testWidgets('theme toggle cycles and persists', (tester) async {
    final prefs = await pumpApp(tester);
    ThemeMode mode() =>
        tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode!;
    expect(mode(), ThemeMode.system);
    await tester.tap(find.byKey(const Key('theme')));
    await tester.pump();
    expect(mode(), ThemeMode.light);
    expect(prefs.getString('theme_mode'), 'light');
    await tester.tap(find.byKey(const Key('theme')));
    await tester.pump();
    expect(mode(), ThemeMode.dark);
  });

  testWidgets('saved theme is applied on launch', (tester) async {
    await pumpApp(tester, initial: {'theme_mode': 'dark'});
    expect(
      tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode,
      ThemeMode.dark,
    );
  });

  testWidgets('tapping another currency row selects it as target',
      (tester) async {
    await pumpApp(tester);
    await tester.tap(find.byKey(const Key('other-GBP')));
    await tester.pump();
    expect(find.text('79.00 GBP'), findsOneWidget);
  });
}
