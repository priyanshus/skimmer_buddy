import 'package:flutter_test/flutter_test.dart';
import 'package:skimmer_buddy/data/app_database.dart';
import 'package:skimmer_buddy/data/migrations.dart';
import 'package:skimmer_buddy/data/raw_input_store.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  test('saves a quote, ignores blank text', () async {
    final db = await AppDatabase.open(path: inMemoryDatabasePath);
    final store = RawInputStore(db);
    expect(await store.save('  '), isNull);
    final saved = await store.save(' hello ', app: 'Safari');
    expect(saved!.text, 'hello');
    final rows = await store.all();
    expect(rows.single.id, saved.id);
    expect(rows.single.app, 'Safari');
    await db.close();
  });

  test('saves the category with the quote', () async {
    final db = await AppDatabase.open(path: inMemoryDatabasePath);
    final store = RawInputStore(db);
    await store.save('q', categoryId: 2);
    expect((await store.all()).single.categoryId, 2);
    await db.close();
  });

  test(
    'keyword search: substring, case-insensitive, category, wildcards',
    () async {
      final db = await AppDatabase.open(path: inMemoryDatabasePath);
      final store = RawInputStore(db);
      await store.save('An Idea to test', categoryId: 1);
      await store.save('another idea', categoryId: 2);
      await store.save('100% sure');
      await store.save('nothing here');
      expect((await store.keyword('idea')).length, 2);
      expect(
        (await store.keyword('IDEA', categoryId: 2)).single.text,
        'another idea',
      );
      expect((await store.keyword('%')).single.text, '100% sure');
      expect((await store.keyword('_')), isEmpty);
      expect((await store.keyword('')).length, 4);
      await db.close();
    },
  );

  test('upgrade applies only the new migrations and keeps data', () async {
    final db = await databaseFactoryFfi.openDatabase(inMemoryDatabasePath);
    await AppDatabase.migrate(db, 0, 1);
    await db.insert('raw_input', {
      'id': 'a',
      'created_at': 1,
      'updated_at': 1,
      'text': 'kept',
    });
    await AppDatabase.migrate(db, 1, migrations.length);
    expect((await db.query('raw_input')).single['text'], 'kept');
    await db.close();
  });
}
