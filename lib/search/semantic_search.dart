import 'package:flutter/foundation.dart';

import '../data/raw_input_store.dart';
import 'embedder.dart';
import 'vector_store.dart';

/// Search by meaning: embeds quotes as they are saved and finds the nearest
/// ones to a query.
class SemanticSearch {
  SemanticSearch({
    required this.embedder,
    required this.vectors,
    required this.quotes,
  });

  final Embedder embedder;
  final VectorStore vectors;
  final RawInputStore quotes;

  /// Embeds [quote] and stores the vector. Never throws: the quote is already
  /// saved, and [indexMissing] retries it on the next launch.
  Future<void> index(RawInput quote) async {
    try {
      vectors.upsert(
        quote.id,
        quote.categoryId,
        await embedder.embedDocument(quote.text),
      );
    } on Object catch (e) {
      debugPrint('Embedding ${quote.id} failed: $e');
    }
  }

  /// Deletes the quote and its vector. SQLite goes first: it is the truth, and
  /// [search] skips any vector whose quote is gone.
  Future<void> deleteQuote(String id) async {
    await quotes.delete(id);
    vectors.remove(id);
  }

  /// Indexes every saved quote that has no vector yet (older quotes, or ones
  /// whose embedding failed).
  Future<void> indexMissing() async {
    final done = vectors.indexedIds();
    for (final q in await quotes.all()) {
      if (!done.contains(q.id)) await index(q);
    }
  }

  /// Quotes closest in meaning to [query], best first. When [categoryId] is
  /// set only that category is returned.
  Future<List<RawInput>> search(
    String query, {
    int? categoryId,
    int limit = 20,
  }) async {
    if (query.trim().isEmpty) return const [];
    final vector = await embedder.embedQuery(query.trim());
    // ponytail: ObjectBox may apply the category filter after picking the
    // nearest `fetch` vectors, so over-fetch to keep results full.
    final fetch = categoryId == null ? limit : limit * 5;
    final ids = vectors.nearest(vector, limit: fetch, categoryId: categoryId);
    final hits = await quotes.byIds(ids);
    return [
      for (final q in hits)
        // SQLite is the truth if a category was deleted after indexing.
        if (categoryId == null || q.categoryId == categoryId) q,
    ].take(limit).toList();
  }
}
