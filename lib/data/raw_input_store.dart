import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:uuid/uuid.dart';

/// A captured quote, as stored in `raw_input`.
class RawInput {
  const RawInput({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    required this.text,
    this.source,
    this.app,
    this.whyNote,
    this.categoryId,
  });

  final String id;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String text;
  final String? source;
  final String? app;
  final String? whyNote;
  final int? categoryId;

  Map<String, Object?> toMap() => {
    'id': id,
    'created_at': createdAt.millisecondsSinceEpoch,
    'updated_at': updatedAt.millisecondsSinceEpoch,
    'text': text,
    'source': source,
    'app': app,
    'why_note': whyNote,
    'category_id': categoryId,
  };

  factory RawInput.fromMap(Map<String, Object?> m) => RawInput(
    id: m['id'] as String,
    createdAt: DateTime.fromMillisecondsSinceEpoch(m['created_at'] as int),
    updatedAt: DateTime.fromMillisecondsSinceEpoch(m['updated_at'] as int),
    text: m['text'] as String,
    source: m['source'] as String?,
    app: m['app'] as String?,
    whyNote: m['why_note'] as String?,
    categoryId: m['category_id'] as int?,
  );
}

class RawInputStore {
  RawInputStore(this._db);

  final Database _db;

  /// Saves [text] as a new record. Returns null if it is blank.
  Future<RawInput?> save(
    String text, {
    String? source,
    String? app,
    String? whyNote,
    int? categoryId,
  }) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return null;
    final now = DateTime.now();
    final record = RawInput(
      id: const Uuid().v4(),
      createdAt: now,
      updatedAt: now,
      text: trimmed,
      source: source,
      app: app,
      whyNote: whyNote,
      categoryId: categoryId,
    );
    await _db.insert('raw_input', record.toMap());
    return record;
  }

  Future<List<RawInput>> all() async => [
    for (final m in await _db.query('raw_input', orderBy: 'created_at DESC'))
      RawInput.fromMap(m),
  ];

  /// Quotes containing [text] (case-insensitive), newest first, optionally
  /// limited to [categoryId]. Blank [text] matches every quote.
  // ponytail: LIKE scan; move to SQLite FTS5 if the library outgrows a scan.
  Future<List<RawInput>> keyword(String text, {int? categoryId}) async {
    final where = <String>[];
    final args = <Object>[];
    if (text.trim().isNotEmpty) {
      final escaped = text.trim().replaceAllMapped(
        RegExp(r'[\\%_]'),
        (m) => '\\${m[0]}',
      );
      where.add("text LIKE ? ESCAPE '\\'");
      args.add('%$escaped%');
    }
    if (categoryId != null) {
      where.add('category_id = ?');
      args.add(categoryId);
    }
    final rows = await _db.query(
      'raw_input',
      where: where.isEmpty ? null : where.join(' AND '),
      whereArgs: args,
      orderBy: 'created_at DESC',
    );
    return [for (final m in rows) RawInput.fromMap(m)];
  }

  /// Quotes with the given [ids], in the same order. Unknown ids are skipped.
  Future<List<RawInput>> byIds(List<String> ids) async {
    if (ids.isEmpty) return const [];
    final rows = await _db.query(
      'raw_input',
      where: 'id IN (${List.filled(ids.length, '?').join(',')})',
      whereArgs: ids,
    );
    final byId = {for (final m in rows) m['id'] as String: RawInput.fromMap(m)};
    return [for (final id in ids) ?byId[id]];
  }

  Future<void> delete(String id) =>
      _db.delete('raw_input', where: 'id = ?', whereArgs: [id]);

  Future<int> count() async {
    final rows = await _db.rawQuery('SELECT COUNT(*) AS n FROM raw_input');
    return rows.first['n'] as int;
  }
}
