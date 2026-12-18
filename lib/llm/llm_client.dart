import 'dart:convert';

import 'package:http/http.dart' as http;

import 'llm_config.dart';

class LlmException implements Exception {
  const LlmException(this.message);

  final String message;

  @override
  String toString() => 'LlmException: $message';
}

/// Minimal client for any OpenAI-compatible `/chat/completions` endpoint
/// (OpenAI, Ollama, LM Studio, OpenRouter, ...).
class LlmClient {
  LlmClient(this.config, {http.Client? httpClient})
    : _http = httpClient ?? http.Client();

  final LlmConfig config;
  final http.Client _http;

  Future<String> chat({required String system, required String user}) async {
    final base = config.baseUrl.replaceFirst(RegExp(r'/+$'), '');
    final response = await _http
        .post(
          Uri.parse('$base/chat/completions'),
          headers: {
            'Content-Type': 'application/json',
            'Authorization': 'Bearer ${config.apiKey}',
          },
          body: jsonEncode({
            'model': config.model,
            'temperature': 0,
            'messages': [
              {'role': 'system', 'content': system},
              {'role': 'user', 'content': user},
            ],
          }),
        )
        .timeout(const Duration(seconds: 60));
    if (response.statusCode != 200) {
      throw LlmException('HTTP ${response.statusCode}: ${response.body}');
    }
    try {
      final body = jsonDecode(utf8.decode(response.bodyBytes));
      return body['choices'][0]['message']['content'] as String;
    } on Object {
      throw LlmException('Unexpected response: ${response.body}');
    }
  }
}
