import 'package:flutter_test/flutter_test.dart';
import 'package:skimmer_buddy/data/app_database.dart';
import 'package:skimmer_buddy/data/category_store.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  test('seeded, add, rename, delete, duplicate rejected', () async {
    final db = await AppDatabase.open(path: inMemoryDatabasePath);
    final store = CategoryStore(db);
    await store.load();
    List<String> names() => [for (final c in store.categories.value) c.name];
    expect(names(), hasLength(10));
    expect(names(), contains('Programming'));

    await store.add(' Health ');
    expect(names().last, 'Health');
    await expectLater(
      store.add('health'),
      throwsA(isA<CategoryExistsException>()),
    );

    final id = store.categories.value.last.id;
    await store.rename(id, 'Management');
    expect(names().last, 'Management');
    await store.delete(id);
    expect(names(), isNot(contains('Management')));
    await db.close();
  });
}
