import 'package:objectbox/objectbox.dart';

import 'embedder.dart';

/// One embedding per quote, keyed by `raw_input.id`. Lives in ObjectBox,
/// next to (not inside) the SQLite database.
@Entity()
class QuoteVector {
  QuoteVector({
    this.id = 0,
    required this.quoteId,
    this.categoryId,
    required this.embedding,
  });

  @Id()
  int id;

  /// Re-saving the same quote replaces its vector.
  @Unique(onConflict: ConflictStrategy.replace)
  String quoteId;

  /// Category of the quote when indexed; null = uncategorized.
  @Index()
  int? categoryId;

  @HnswIndex(
    dimensions: LiteRtEmbedder.dimensions,
    distanceType: VectorDistanceType.cosine,
  )
  @Property(type: PropertyType.floatVector)
  List<double> embedding;
}
