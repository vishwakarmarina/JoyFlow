import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

class AiReply {
  const AiReply({this.text = '', this.diagram});

  final String text;
  final JoyMindDiagram? diagram;
}

class JoyMindDiagram {
  const JoyMindDiagram({
    required this.type,
    required this.title,
    required this.nodes,
    required this.edges,
  });

  final String type;
  final String title;
  final List<JoyMindDiagramNode> nodes;
  final List<JoyMindDiagramEdge> edges;

  factory JoyMindDiagram.fromJson(Map<String, dynamic> json) {
    final type = json['type'];
    final title = json['title'];
    final rawNodes = json['nodes'];
    final rawEdges = json['edges'];
    if (type is! String ||
        title is! String ||
        rawNodes is! List ||
        rawEdges is! List) {
      throw const FormatException('Invalid diagram response.');
    }

    final nodes = <JoyMindDiagramNode>[];
    for (final rawNode in rawNodes) {
      if (rawNode is! Map<String, dynamic> ||
          rawNode['id'] is! String ||
          rawNode['label'] is! String) {
        throw const FormatException('Invalid diagram node.');
      }
      nodes.add(
        JoyMindDiagramNode(
          id: rawNode['id'] as String,
          label: rawNode['label'] as String,
        ),
      );
    }
    if (nodes.length < 2) {
      throw const FormatException('Diagram has too few nodes.');
    }

    final nodeIds = nodes.map((node) => node.id).toSet();
    final edges = <JoyMindDiagramEdge>[];
    for (final rawEdge in rawEdges) {
      if (rawEdge is! Map<String, dynamic> ||
          rawEdge['from'] is! String ||
          rawEdge['to'] is! String) {
        throw const FormatException('Invalid diagram edge.');
      }
      final from = rawEdge['from'] as String;
      final to = rawEdge['to'] as String;
      if (!nodeIds.contains(from) || !nodeIds.contains(to)) {
        throw const FormatException('Diagram edge references an unknown node.');
      }
      edges.add(
        JoyMindDiagramEdge(
          from: from,
          to: to,
          label: rawEdge['label'] is String ? rawEdge['label'] as String : '',
        ),
      );
    }

    return JoyMindDiagram(
      type: type,
      title: title,
      nodes: List.unmodifiable(nodes),
      edges: List.unmodifiable(edges),
    );
  }
}

class JoyMindDiagramNode {
  const JoyMindDiagramNode({required this.id, required this.label});

  final String id;
  final String label;
}

class JoyMindDiagramEdge {
  const JoyMindDiagramEdge({
    required this.from,
    required this.to,
    this.label = '',
  });

  final String from;
  final String to;
  final String label;
}

class AiService {
  static const _workerBaseUrl =
      'https://joymind-worker.joyflow-navin.workers.dev';
  static final _visualPromptPattern = RegExp(
    r'\b(draw|diagram|flow\s?chart|mind\s?map|visuali[sz]e|sketch|chart of|map of|illustrate)\b',
    caseSensitive: false,
  );

  AiService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  static bool isVisualPrompt(String message) =>
      _visualPromptPattern.hasMatch(message);

  Future<AiReply> sendMessage(String message) async {
    final isVisual = isVisualPrompt(message);
    if (isVisual && message.length > 500) {
      return const AiReply(
        text: 'Drawing prompts must be 500 characters or fewer.',
      );
    }

    try {
      final response = await _client.post(
        Uri.parse('$_workerBaseUrl/${isVisual ? 'think' : 'ask'}'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({isVisual ? 'prompt' : 'question': message}),
      );

      if (kDebugMode) {
        print('AI Response status: ${response.statusCode}');
        print('AI Response body: ${response.body}');
      }

      if (response.body.isEmpty) {
        return AiReply(
          text:
              'Error: Empty response from server (status ${response.statusCode})',
        );
      }

      final data = jsonDecode(response.body) as Map<String, dynamic>;
      if (response.statusCode != 200) {
        return AiReply(
          text: 'Error: ${data['error'] ?? 'Something went wrong'}',
        );
      }

      if (isVisual) {
        final rawDiagram = data['diagram'];
        if (rawDiagram is! Map<String, dynamic>) {
          return const AiReply(
            text: 'Error: JoyMind returned an invalid diagram.',
          );
        }
        return AiReply(diagram: JoyMindDiagram.fromJson(rawDiagram));
      }

      return AiReply(
        text:
            data['answer'] as String? ??
            'Sorry, I could not generate a response.',
      );
    } on FormatException catch (e) {
      return AiReply(text: 'Error: ${e.message}');
    } catch (e) {
      if (kDebugMode) {
        print('AI Service exception: $e');
      }
      return AiReply(text: 'Connection error: $e');
    }
  }

  void dispose() => _client.close();
}
