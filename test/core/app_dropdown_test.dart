import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:skimmer_buddy/core/app_dropdown.dart';

void main() {
  Future<void> pump(
    WidgetTester tester, {
    String? nullLabel,
    String? selected,
    required ValueChanged<String?> onChanged,
  }) => tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: AppDropdown<String>(
          items: const ['red', 'green'],
          selected: selected,
          labelOf: (s) => s.toUpperCase(),
          nullLabel: nullLabel,
          onChanged: onChanged,
        ),
      ),
    ),
  );

  testWidgets('picks an item and shows its label', (tester) async {
    String? got = 'unset';
    await pump(tester, selected: 'red', onChanged: (v) => got = v);
    expect(find.text('RED'), findsOneWidget);
    await tester.tap(find.text('RED'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('GREEN'));
    expect(got, 'green');
  });

  testWidgets('nullLabel entry reports null', (tester) async {
    String? got = 'unset';
    await pump(tester, nullLabel: 'Any', onChanged: (v) => got = v);
    expect(find.text('Any'), findsOneWidget);
    await tester.tap(find.text('Any'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('GREEN'));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(AppDropdown<String>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Any').last);
    expect(got, isNull);
  });
}
