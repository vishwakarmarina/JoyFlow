import 'dart:math' as math;

import 'package:flutter/material.dart';
import '../services/ai_service.dart';
import '../theme/colors.dart';
import '../widgets/glass_card.dart';

class AiScreen extends StatefulWidget {
  const AiScreen({super.key});

  @override
  State<AiScreen> createState() => _AiScreenState();
}

class _AiScreenState extends State<AiScreen> {
  final _controller = TextEditingController();
  final _scrollController = ScrollController();
  final _aiService = AiService();

  final List<_ChatMessage> _messages = [];
  bool _isLoading = false;

  final _suggestions = const [
    'Summarize this',
    'Brainstorm ideas',
    'Write copy',
  ];

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    _aiService.dispose();
    super.dispose();
  }

  Future<void> _sendMessage(String text) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty || _isLoading) return;

    setState(() {
      _messages.add(_ChatMessage(isUser: true, text: trimmed));
      _isLoading = true;
      _controller.clear();
    });
    _scrollToBottom();

    final reply = await _aiService.sendMessage(trimmed);
    if (!mounted) return;

    setState(() {
      _messages.add(
        _ChatMessage(isUser: false, text: reply.text, diagram: reply.diagram),
      );
      _isLoading = false;
    });
    _scrollToBottom();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.background,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(7),
                  decoration: BoxDecoration(
                    color: AppColors.glassPurpleFill,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    Icons.auto_awesome_rounded,
                    color: AppColors.purpleLight,
                    size: 18,
                  ),
                ),
                const SizedBox(width: 10),
                const Text(
                  'JoyMind',
                  style: TextStyle(
                    color: AppColors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.card,
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.border),
                  ),
                  child: const Icon(
                    Icons.history_rounded,
                    color: AppColors.textSecondary,
                    size: 18,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: ListView(
              controller: _scrollController,
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
              children: [
                const Text(
                  'Hi! 👋',
                  style: TextStyle(
                    color: AppColors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'How can I help you today?',
                  style: TextStyle(color: AppColors.textTertiary, fontSize: 14),
                ),
                const SizedBox(height: 20),
                ..._messages.map(
                  (m) => Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: _MessageBubble(message: m),
                  ),
                ),
                if (_isLoading)
                  const Padding(
                    padding: EdgeInsets.only(bottom: 14),
                    child: _TypingIndicator(),
                  ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: SizedBox(
              height: 34,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: _suggestions.length,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (context, i) {
                  return GestureDetector(
                    onTap: () => _sendMessage(_suggestions[i]),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: AppColors.card,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Text(
                        _suggestions[i],
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
              decoration: BoxDecoration(
                color: AppColors.card,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: AppColors.border),
              ),
              child: Row(
                children: [
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      style: const TextStyle(
                        color: AppColors.white,
                        fontSize: 14,
                      ),
                      cursorColor: AppColors.purple,
                      onSubmitted: _sendMessage,
                      decoration: const InputDecoration(
                        border: InputBorder.none,
                        isDense: true,
                        hintText: 'Message JoyMind...',
                        hintStyle: TextStyle(
                          color: AppColors.textTertiary,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.transparent,
                    ),
                    child: const Icon(
                      Icons.mic_none_rounded,
                      color: AppColors.textTertiary,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 4),
                  GestureDetector(
                    onTap: () => _sendMessage(_controller.text),
                    child: Container(
                      padding: const EdgeInsets.all(9),
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppColors.purple,
                      ),
                      child: const Icon(
                        Icons.arrow_upward_rounded,
                        color: AppColors.white,
                        size: 18,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ChatMessage {
  const _ChatMessage({required this.isUser, required this.text, this.diagram});

  final bool isUser;
  final String text;
  final JoyMindDiagram? diagram;
}

class _MessageBubble extends StatelessWidget {
  const _MessageBubble({required this.message});
  final _ChatMessage message;

  @override
  Widget build(BuildContext context) {
    if (message.isUser) {
      return Align(
        alignment: Alignment.centerRight,
        child: Container(
          constraints: BoxConstraints(
            maxWidth: MediaQuery.of(context).size.width * 0.75,
          ),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: AppColors.purple,
            borderRadius: BorderRadius.circular(18),
          ),
          child: Text(
            message.text,
            style: const TextStyle(
              color: AppColors.white,
              fontSize: 14,
              height: 1.4,
            ),
          ),
        ),
      );
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(6),
          margin: const EdgeInsets.only(top: 2),
          decoration: BoxDecoration(
            color: AppColors.glassPurpleFill,
            borderRadius: BorderRadius.circular(8),
          ),
          child: const Icon(
            Icons.auto_awesome_rounded,
            color: AppColors.purpleLight,
            size: 14,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: GlassCard(
            borderRadius: 16,
            blur: 0,
            tinted: true,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: message.diagram == null
                ? _AnimatedResponseText(text: message.text)
                : _DiagramCard(diagram: message.diagram!),
          ),
        ),
      ],
    );
  }
}

class _DiagramCard extends StatelessWidget {
  const _DiagramCard({required this.diagram});

  final JoyMindDiagram diagram;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final layout = _DiagramLayout.calculate(diagram, constraints.maxWidth);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (diagram.title.isNotEmpty) ...[
              Text(
                diagram.title,
                style: const TextStyle(
                  color: AppColors.white,
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 10),
            ],
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: ColoredBox(
                color: AppColors.background.withValues(alpha: 0.55),
                child: CustomPaint(
                  size: Size(constraints.maxWidth, layout.height),
                  painter: _DiagramPainter(layout),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _DiagramPlacement {
  const _DiagramPlacement({required this.node, required this.rect});

  final JoyMindDiagramNode node;
  final Rect rect;
}

class _DiagramLayout {
  const _DiagramLayout({
    required this.diagram,
    required this.height,
    required this.placements,
  });

  final JoyMindDiagram diagram;
  final double height;
  final Map<String, _DiagramPlacement> placements;

  factory _DiagramLayout.calculate(JoyMindDiagram diagram, double width) {
    final depths = <String, int>{};
    final outgoing = <String, List<String>>{
      for (final node in diagram.nodes) node.id: <String>[],
    };
    final incoming = <String, int>{
      for (final node in diagram.nodes) node.id: 0,
    };
    for (final edge in diagram.edges) {
      outgoing[edge.from]!.add(edge.to);
      incoming[edge.to] = incoming[edge.to]! + 1;
    }

    final queue = <String>[
      for (final node in diagram.nodes)
        if (incoming[node.id] == 0) node.id,
    ];
    if (queue.isEmpty && diagram.nodes.isNotEmpty) {
      queue.add(diagram.nodes.first.id);
    }
    for (final id in queue) {
      depths[id] = 0;
    }
    for (var index = 0; index < queue.length; index++) {
      final id = queue[index];
      for (final next in outgoing[id]!) {
        if (!depths.containsKey(next)) {
          depths[next] = depths[id]! + 1;
          queue.add(next);
        }
      }
    }
    for (final node in diagram.nodes) {
      depths.putIfAbsent(node.id, () => 0);
    }

    final layers = <int, List<JoyMindDiagramNode>>{};
    for (final node in diagram.nodes) {
      layers.putIfAbsent(depths[node.id]!, () => []).add(node);
    }

    const horizontalGap = 10.0;
    const rowHeight = 82.0;
    const layerGap = 16.0;
    final columns = math.max(1, ((width - 28) / 132).floor());
    final placements = <String, _DiagramPlacement>{};
    var top = 14.0;
    for (final depth in layers.keys.toList()..sort()) {
      final nodes = layers[depth]!;
      for (var start = 0; start < nodes.length; start += columns) {
        final row = nodes.skip(start).take(columns).toList();
        final nodeWidth = math.min(
          172.0,
          (width - 28 - horizontalGap * (row.length - 1)) / row.length,
        );
        final rowWidth =
            row.length * nodeWidth + (row.length - 1) * horizontalGap;
        var left = (width - rowWidth) / 2;
        for (final node in row) {
          placements[node.id] = _DiagramPlacement(
            node: node,
            rect: Rect.fromLTWH(left, top, nodeWidth, 56),
          );
          left += nodeWidth + horizontalGap;
        }
        top += rowHeight;
      }
      top += layerGap;
    }

    return _DiagramLayout(
      diagram: diagram,
      height: math.max(190.0, top),
      placements: placements,
    );
  }
}

class _DiagramPainter extends CustomPainter {
  const _DiagramPainter(this.layout);

  final _DiagramLayout layout;

  @override
  void paint(Canvas canvas, Size size) {
    final edgePaint = Paint()
      ..color = AppColors.purpleLight.withValues(alpha: 0.8)
      ..strokeWidth = 1.8
      ..style = PaintingStyle.stroke;

    for (final edge in layout.diagram.edges) {
      final from = layout.placements[edge.from]?.rect;
      final to = layout.placements[edge.to]?.rect;
      if (from == null || to == null) continue;

      final start = _rectIntersection(from, to.center);
      final end = _rectIntersection(to, from.center);
      canvas.drawLine(start, end, edgePaint);
      _drawArrow(canvas, start, end, edgePaint.color);
      if (edge.label.isNotEmpty) {
        _drawText(
          canvas,
          edge.label,
          Offset((start.dx + end.dx) / 2, (start.dy + end.dy) / 2 - 7),
          const TextStyle(color: AppColors.purpleLight, fontSize: 9),
          maxWidth: 100,
        );
      }
    }

    for (var i = 0; i < layout.diagram.nodes.length; i++) {
      final node = layout.diagram.nodes[i];
      final rect = layout.placements[node.id]!.rect;
      final isRoot = i == 0 && layout.diagram.type == 'mindmap';
      final fill = Paint()
        ..color = isRoot ? AppColors.purple : AppColors.card
        ..style = PaintingStyle.fill;
      final border = Paint()
        ..color = isRoot ? AppColors.purpleLight : AppColors.border
        ..strokeWidth = 1.2
        ..style = PaintingStyle.stroke;
      final rounded = RRect.fromRectAndRadius(rect, const Radius.circular(11));
      canvas.drawRRect(rounded, fill);
      canvas.drawRRect(rounded, border);
      _drawText(
        canvas,
        node.label,
        rect.center,
        const TextStyle(
          color: AppColors.white,
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
        maxWidth: rect.width - 16,
      );
    }
  }

  Offset _rectIntersection(Rect rect, Offset target) {
    final delta = target - rect.center;
    if (delta.distance == 0) return rect.center;
    final scale = math.min(
      (rect.width / 2) / delta.dx.abs().clamp(0.001, double.infinity),
      (rect.height / 2) / delta.dy.abs().clamp(0.001, double.infinity),
    );
    return rect.center + delta * scale;
  }

  void _drawArrow(Canvas canvas, Offset start, Offset end, Color color) {
    final direction = end - start;
    if (direction.distance == 0) return;
    final unit = direction / direction.distance;
    final tip = end - unit * 7;
    final normal = Offset(-unit.dy, unit.dx);
    final path = Path()
      ..moveTo(tip.dx, tip.dy)
      ..lineTo(
        tip.dx - unit.dx * 8 + normal.dx * 4,
        tip.dy - unit.dy * 8 + normal.dy * 4,
      )
      ..lineTo(
        tip.dx - unit.dx * 8 - normal.dx * 4,
        tip.dy - unit.dy * 8 - normal.dy * 4,
      )
      ..close();
    canvas.drawPath(path, Paint()..color = color);
  }

  void _drawText(
    Canvas canvas,
    String text,
    Offset center,
    TextStyle style, {
    required double maxWidth,
  }) {
    final painter = TextPainter(
      text: TextSpan(text: text, style: style),
      textAlign: TextAlign.center,
      textDirection: TextDirection.ltr,
      maxLines: 2,
      ellipsis: '…',
    )..layout(maxWidth: maxWidth);
    painter.paint(
      canvas,
      center - Offset(painter.width / 2, painter.height / 2),
    );
  }

  @override
  bool shouldRepaint(covariant _DiagramPainter oldDelegate) =>
      oldDelegate.layout.diagram != layout.diagram;
}

class _AnimatedResponseText extends StatelessWidget {
  const _AnimatedResponseText({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final characters = text.runes.toList(growable: false);
    if (characters.isEmpty) return const SizedBox.shrink();

    final duration = Duration(
      milliseconds: (characters.length * 14).clamp(360, 2400).toInt(),
    );

    return TweenAnimationBuilder<int>(
      tween: IntTween(begin: 0, end: characters.length),
      duration: duration,
      curve: Curves.linear,
      builder: (context, visibleCount, _) {
        final visibleText = String.fromCharCodes(characters.take(visibleCount));
        final shimmerStart = -1.2 + (visibleCount / characters.length) * 2.4;

        return ShaderMask(
          blendMode: BlendMode.srcIn,
          shaderCallback: (bounds) => LinearGradient(
            begin: Alignment(shimmerStart, 0),
            end: Alignment(shimmerStart + 0.6, 0),
            colors: const [
              AppColors.textSecondary,
              AppColors.white,
              AppColors.textSecondary,
            ],
          ).createShader(bounds),
          child: Text(
            visibleText,
            style: const TextStyle(
              color: AppColors.white,
              fontSize: 13.5,
              height: 1.5,
            ),
          ),
        );
      },
    );
  }
}

class _TypingIndicator extends StatefulWidget {
  const _TypingIndicator();

  @override
  State<_TypingIndicator> createState() => _TypingIndicatorState();
}

class _TypingIndicatorState extends State<_TypingIndicator>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(6),
          margin: const EdgeInsets.only(top: 2),
          decoration: BoxDecoration(
            color: AppColors.glassPurpleFill,
            borderRadius: BorderRadius.circular(8),
          ),
          child: const Icon(
            Icons.auto_awesome_rounded,
            color: AppColors.purpleLight,
            size: 14,
          ),
        ),
        const SizedBox(width: 10),
        GlassCard(
          tinted: true,
          borderRadius: 16,
          blur: 0,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: AnimatedBuilder(
            animation: _controller,
            child: const Text(
              'JoyMind is thinking',
              style: TextStyle(
                color: AppColors.white,
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
            ),
            builder: (context, child) {
              final shimmerStart = -1.2 + (_controller.value * 2.4);
              return Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ShaderMask(
                    blendMode: BlendMode.srcIn,
                    shaderCallback: (bounds) => LinearGradient(
                      begin: Alignment(shimmerStart, 0),
                      end: Alignment(shimmerStart + 0.6, 0),
                      colors: const [
                        AppColors.textTertiary,
                        AppColors.white,
                        AppColors.textTertiary,
                      ],
                    ).createShader(bounds),
                    child: child,
                  ),
                  const SizedBox(width: 8),
                  Row(
                    children: List.generate(3, (index) {
                      final phase =
                          (_controller.value * 2 * math.pi) - (index * 0.9);
                      final opacity =
                          0.25 + (0.75 * ((math.sin(phase) + 1) / 2));
                      return Padding(
                        padding: const EdgeInsets.only(right: 3),
                        child: Opacity(
                          opacity: opacity,
                          child: Container(
                            width: 5,
                            height: 5,
                            decoration: const BoxDecoration(
                              color: AppColors.purpleLight,
                              shape: BoxShape.circle,
                            ),
                          ),
                        ),
                      );
                    }),
                  ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }
}
