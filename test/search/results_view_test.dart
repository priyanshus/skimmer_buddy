import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:skimmer_buddy/data/category_store.dart';
import 'package:skimmer_buddy/data/raw_input_store.dart';
import 'package:skimmer_buddy/search/results_view.dart';
import 'package:skimmer_buddy/search/search_box.dart';
import 'package:skimmer_buddy/search/search_service.dart';

RawInput _q(String id, String text, {int? cat, String? app}) => RawInput(
  id: id,
  createdAt: DateTime(2026, 11, 12),
  updatedAt: DateTime(2026, 11, 12),
  text: text,
  app: app,
  categoryId: cat,
);

void main() {
  const ai = Category(id: 1, name: 'AI best practices');

  test('attributedQuote has quote, app and date', () {
    expect(
      attributedQuote(_q('1', 'hi', app: 'Chrome')),
      '“hi”\n— Chrome · 12 Nov 2026',
    );
  });

  testWidgets('shows count, Enter copies the selected result and closes', (
    tester,
  ) async {
    String? copied;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') {
          copied = (call.arguments as Map)['text'] as String;
        }
        return null;
      },
    );
    var closed = false;
    await tester.pumpWidget(
      MaterialApp(
        home: ResultsView(
          results: SearchResults(
            query: const SearchQuery(
              text: 'idea',
              category: ai,
              mode: MatchMode.keyword,
            ),
            quotes: [
              _q('1', 'First idea here', cat: 1, app: 'Chrome'),
              _q('2', 'Second idea here', cat: 1),
            ],
          ),
          categories: const [ai],
          onChangeFilters: () {},
          onClose: () => closed = true,
        ),
      ),
    );
    expect(
      find.text('2 results in AI best practices containing “idea”'),
      findsOneWidget,
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pump();
    expect(copied, '“Second idea here”\n— 12 Nov 2026');
    expect(closed, isTrue);
  });

  testWidgets('back button returns to search', (tester) async {
    var back = false;
    await tester.pumpWidget(
      MaterialApp(
        home: ResultsView(
          results: SearchResults(
            query: const SearchQuery(text: 'x', mode: MatchMode.keyword),
            quotes: const [],
          ),
          categories: const [],
          onChangeFilters: () => back = true,
          onClose: () {},
        ),
      ),
    );
    await tester.tap(find.byTooltip('Back to search'));
    expect(back, isTrue);
  });
}
