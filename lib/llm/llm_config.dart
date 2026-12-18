import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// Connection details for an OpenAI-compatible chat endpoint.
class LlmConfig {
  const LlmConfig({
    required this.baseUrl,
    required this.apiKey,
    required this.model,
  });

  final String baseUrl;
  final String apiKey;
  final String model;
}

/// Persists the "Decision LLM" (the model that picks a category).
class LlmConfigStore {
  LlmConfigStore(this._db);

  static const _decision = 'decision';

  final Database _db;

  Future<LlmConfig?> loadDecision() async {
    final rows = await _db.query(
      'llm_config',
      where: 'name = ?',
      whereArgs: [_decision],
    );
    if (rows.isEmpty) return null;
    final r = rows.first;
    return LlmConfig(
      baseUrl: r['base_url'] as String,
      apiKey: r['api_key'] as String,
      model: r['model'] as String,
    );
  }

  Future<void> saveDecision(LlmConfig c) => _db.insert('llm_config', {
    'name': _decision,
    'base_url': c.baseUrl,
    'api_key': c.apiKey,
    'model': c.model,
  }, conflictAlgorithm: ConflictAlgorithm.replace);
}
