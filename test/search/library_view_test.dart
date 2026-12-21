import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:skimmer_buddy/data/app_database.dart';
import 'package:skimmer_buddy/data/category_store.dart';
import 'package:skimmer_buddy/data/raw_input_store.dart';
import 'package:skimmer_buddy/search/library_view.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  testWidgets('shows all quotes, tapping a category filters them', (
    tester,
  ) async {
    late Database db;
    late RawInputStore store;
    await tester.runAsync(() async {
      db = await AppDatabase.open(path: inMemoryDatabasePath);
      store = RawInputStore(db);
      await store.save('about ai', categoryId: 1);
      await store.save('about qa', categoryId: 4);
    });
    await tester.pumpWidget(
      MaterialApp(
        home: LibraryView(
          quotes: store,
          categories: const [
            Category(id: 1, name: 'AI'),
            Category(id: 4, name: 'QA'),
          ],
          onClose: () {},
          onDelete: (q) => store.delete(q.id),
        ),
      ),
    );
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    await tester.pump();
    expect(find.text('about ai'), findsOneWidget);
    expect(find.text('about qa'), findsOneWidget);

    await tester.tap(find.text('All'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('QA').last);
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 100)),
    );
    await tester.pump();
    expect(find.text('about ai'), findsNothing);
    expect(find.text('about qa'), findsOneWidget);
    await tester.runAsync(db.close);
  });

  testWidgets('delete asks first, then removes the quote', (tester) async {
    late Database db;
    late RawInputStore store;
    await tester.runAsync(() async {
      db = await AppDatabase.open(path: inMemoryDatabasePath);
      store = RawInputStore(db);
      await store.save('keep me');
      // Distinct timestamps, so "delete me" reliably sorts first (newest).
      await Future<void>.delayed(const Duration(milliseconds: 5));
      await store.save('delete me');
    });
    await tester.pumpWidget(
      MaterialApp(
        home: LibraryView(
          quotes: store,
          categories: const [],
          onClose: () {},
          onDelete: (q) => store.delete(q.id),
        ),
      ),
    );
    Future<void> settle() async {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 100)),
      );
      await tester.pump();
    }

    await settle();
    // Newest first: "delete me" is the first row.
    await tester.tap(find.byTooltip('Delete').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(find.text('delete me'), findsOneWidget);

    await tester.tap(find.byTooltip('Delete').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    // Delete + reload run on real async DB calls: wait until the row is gone.
    for (
      var i = 0;
      i < 20 && find.text('delete me').evaluate().isNotEmpty;
      i++
    ) {
      await settle();
    }
    expect(find.text('delete me'), findsNothing);
    expect(find.text('keep me'), findsOneWidget);
    expect(await tester.runAsync(store.count), 1);
    await tester.runAsync(db.close);
  });
}
