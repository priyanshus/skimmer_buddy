import 'package:flutter/foundation.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

class Category {
  const Category({required this.id, required this.name});

  final int id;
  final String name;

  // Value equality, so a reloaded list still matches a remembered selection.
  @override
  bool operator ==(Object other) =>
      other is Category && other.id == id && other.name == name;

  @override
  int get hashCode => Object.hash(id, name);
}

class CategoryExistsException implements Exception {
  const CategoryExistsException();
}

/// CRUD for categories. [categories] always mirrors the DB so UI that shows
/// the list (search chips, settings) rebuilds on any change.
class CategoryStore {
  CategoryStore(this._db);

  final Database _db;
  final categories = ValueNotifier<List<Category>>(const []);

  Future<void> load() async {
    final rows = await _db.query('categories', orderBy: 'id');
    categories.value = [
      for (final r in rows)
        Category(id: r['id'] as int, name: r['name'] as String),
    ];
  }

  /// Throws [CategoryExistsException] if [name] is taken (any letter case).
  Future<void> add(String name) =>
      _write(() => _db.insert('categories', {'name': name.trim()}));

  Future<void> rename(int id, String name) => _write(
    () => _db.update(
      'categories',
      {'name': name.trim()},
      where: 'id = ?',
      whereArgs: [id],
    ),
  );

  Future<void> delete(int id) =>
      _write(() => _db.delete('categories', where: 'id = ?', whereArgs: [id]));

  Future<void> _write(Future<Object?> Function() op) async {
    try {
      await op();
    } on DatabaseException catch (e) {
      if (e.isUniqueConstraintError()) throw const CategoryExistsException();
      rethrow;
    }
    await load();
  }
}
