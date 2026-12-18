import 'package:flutter_edge_ai/flutter_edge_ai.dart';
import 'package:flutter_edge_ai_litertlm/flutter_edge_ai_litertlm.dart';

/// Turns text into a vector for search by meaning. Query and document sides
/// are separate because the model expects a different prompt for each.
abstract interface class Embedder {
  Future<List<double>> embedQuery(String text);
  Future<List<double>> embedDocument(String text);
}

/// EmbeddingGemma 2 (270M) running in-process through LiteRT-LM.
/// The ~165 MB model downloads once on first use, then runs offline.
class LiteRtEmbedder implements Embedder {
  /// Vector size of the model. [VectorStore] must be built with the same.
  static const dimensions = 768;

  Future<EmbeddingModel>? _model;

  @override
  Future<List<double>> embedQuery(String text) =>
      _embed(text, TaskType.retrievalQuery);

  @override
  Future<List<double>> embedDocument(String text) =>
      _embed(text, TaskType.retrievalDocument);

  Future<List<double>> _embed(String text, TaskType task) async {
    final model = await (_model ??= _load());
    return model.embed(EmbeddingInput.text(text), taskType: task);
  }

  Future<EmbeddingModel> _load() async {
    try {
      await FlutterEdgeAi.initialize(
        embeddingBackends: [LiteRtEmbeddingBackend()],
      );
      if (!FlutterEdgeAi.hasActiveEmbedder()) {
        await FlutterEdgeAi.installEmbedder()
            .fromCatalog(LiteRtEmbedders.embeddinggemma2Text270m.generic)
            .install();
      }
      return await FlutterEdgeAi.getActiveEmbedder();
    } on Object {
      _model = null; // let the next call retry (e.g. download was offline)
      rethrow;
    }
  }
}
