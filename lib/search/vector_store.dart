import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../objectbox.g.dart';
import 'quote_vector.dart';

/// Nearest-neighbour index over quote embeddings (ObjectBox HNSW).
class VectorStore {
  VectorStore(this._store) : _box = _store.box<QuoteVector>();

  final Store _store;
  final Box<QuoteVector> _box;

  /// [directory] defaults to `<app support>/vectors`; tests pass a temp dir.
  static Future<VectorStore> open({String? directory}) async {
    if (directory == null) {
      final dir = await getApplicationSupportDirectory();
      directory = p.join(dir.path, 'vectors');
    }
    await Directory(directory).create(recursive: true);
    return VectorStore(await openStore(directory: directory));
  }

  void upsert(String quoteId, int? categoryId, List<double> embedding) =>
      _box.put(
        QuoteVector(
          quoteId: quoteId,
          categoryId: categoryId,
          embedding: embedding,
        ),
      );

  void remove(String quoteId) {
    final query = _box.query(QuoteVector_.quoteId.equals(quoteId)).build();
    try {
      query.remove();
    } finally {
      query.close();
    }
  }

  Set<String> indexedIds() {
    final query = _box.query().build();
    try {
      return query.property(QuoteVector_.quoteId).find().toSet();
    } finally {
      query.close();
    }
  }

  /// Quote ids closest to [embedding], best first. Only quotes of
  /// [categoryId] when given; all categories when null.
  List<String> nearest(
    List<double> embedding, {
    required int limit,
    int? categoryId,
  }) {
    final near = QuoteVector_.embedding.nearestNeighborsF32(embedding, limit);
    final query = _box
        .query(
          categoryId == null
              ? near
              : near.and(QuoteVector_.categoryId.equals(categoryId)),
        )
        .build();
    try {
      return [for (final r in query.findWithScores()) r.object.quoteId];
    } finally {
      query.close();
    }
  }

  void close() => _store.close();
}
