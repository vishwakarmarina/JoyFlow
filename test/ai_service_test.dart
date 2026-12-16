import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:joyflow/services/ai_service.dart';

void main() {
  test(
    'sends drawing prompts to JoyThink and parses its diagram response',
    () async {
      final client = MockClient((request) async {
        expect(request.url.path, '/think');
        expect(jsonDecode(request.body), {'prompt': 'Draw a simple flowchart'});
        return http.Response(
          jsonEncode({
            'diagram': {
              'type': 'flowchart',
              'title': 'Simple Flow',
              'nodes': [
                {'id': 'n1', 'label': 'Start'},
                {'id': 'n2', 'label': 'Finish'},
              ],
              'edges': [
                {'from': 'n1', 'to': 'n2', 'label': 'next'},
              ],
            },
          }),
          200,
        );
      });
      final service = AiService(client: client);

      final reply = await service.sendMessage('Draw a simple flowchart');

      expect(reply.diagram, isNotNull);
      expect(reply.diagram!.title, 'Simple Flow');
      expect(reply.diagram!.nodes, hasLength(2));
      expect(reply.diagram!.edges.single.label, 'next');
      service.dispose();
    },
  );

  test('keeps ordinary chat requests on the JoyMind ask endpoint', () async {
    final client = MockClient((request) async {
      expect(request.url.path, '/ask');
      expect(jsonDecode(request.body), {'question': 'What is JoyFlow?'});
      return http.Response(jsonEncode({'answer': 'A productivity app.'}), 200);
    });
    final service = AiService(client: client);

    final reply = await service.sendMessage('What is JoyFlow?');

    expect(reply.text, 'A productivity app.');
    expect(reply.diagram, isNull);
    service.dispose();
  });
}
