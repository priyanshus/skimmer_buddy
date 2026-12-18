import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:skimmer_buddy/data/app_database.dart';
import 'package:skimmer_buddy/llm/llm_client.dart';
import 'package:skimmer_buddy/llm/llm_config.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  const cfg = LlmConfig(baseUrl: 'http://x/v1/', apiKey: 'k', model: 'm');

  test('config round-trips and overwrites', () async {
    final db = await AppDatabase.open(path: inMemoryDatabasePath);
    final store = LlmConfigStore(db);
    expect(await store.loadDecision(), isNull);
    await store.saveDecision(cfg);
    await store.saveDecision(
      const LlmConfig(baseUrl: 'http://y', apiKey: 'k2', model: 'm2'),
    );
    expect((await store.loadDecision())!.model, 'm2');
    await db.close();
  });

  test('client posts to /chat/completions and returns content', () async {
    late http.Request seen;
    final client = LlmClient(
      cfg,
      httpClient: MockClient((req) async {
        seen = req;
        return http.Response(
          jsonEncode({
            'choices': [
              {
                'message': {'content': 'QA'},
              },
            ],
          }),
          200,
        );
      }),
    );
    expect(await client.chat(system: 's', user: 'u'), 'QA');
    expect(seen.url.toString(), 'http://x/v1/chat/completions');
    expect(seen.headers['Authorization'], 'Bearer k');
  });

  test('client throws on non-200', () {
    final client = LlmClient(
      cfg,
      httpClient: MockClient((_) async => http.Response('nope', 401)),
    );
    expect(client.chat(system: 's', user: 'u'), throwsA(isA<LlmException>()));
  });
}
