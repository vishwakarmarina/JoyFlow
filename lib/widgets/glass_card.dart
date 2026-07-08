import 'dart:ui';
import 'package:flutter/material.dart';
import '../theme/colors.dart';

class GlassCard extends StatelessWidget {
  const GlassCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.margin,
    this.borderRadius = 20,
    this.blur = 20,
    this.fillColor,
    this.borderColor,
    this.gradient,
    this.width,
    this.height,
    this.onTap,
    this.tinted = false,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry? margin;
  final double borderRadius;

  /// Blur strength. Set to 0 to skip BackdropFilter entirely — much cheaper
  /// to render, recommended for cards inside scrolling lists (task tiles,
  /// event rows, message rows, etc.) on lower-end devices.
  final double blur;

  final Color? fillColor;
  final Color? borderColor;
  final Gradient? gradient;
  final double? width;
  final double? height;
  final VoidCallback? onTap;
  final bool tinted;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(borderRadius);

    final decoration = BoxDecoration(
      borderRadius: radius,
      color: gradient == null
          ? (fillColor ?? (tinted ? AppColors.glassPurpleFill : AppColors.glassFill))
          : null,
      gradient: gradient,
      border: Border.all(
        color: borderColor ?? (tinted ? AppColors.glassPurpleBorder : AppColors.glassBorder),
        width: 1,
      ),
    );

    Widget content;

    if (blur <= 0) {
      // Cheap path: no BackdropFilter, just a semi-transparent container.
      // Visually similar, dramatically cheaper on weak GPUs.
      content = RepaintBoundary(
        child: Container(
          width: width,
          height: height,
          padding: padding,
          margin: margin,
          decoration: decoration,
          child: child,
        ),
      );
    } else {
      content = RepaintBoundary(
        child: ClipRRect(
          borderRadius: radius,
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
            child: Container(
              width: width,
              height: height,
              padding: padding,
              margin: margin,
              decoration: decoration,
              child: child,
            ),
          ),
        ),
      );
    }

    if (onTap == null) return content;

    return _PressableGlass(onTap: onTap!, child: content);
  }
}

class _PressableGlass extends StatefulWidget {
  const _PressableGlass({required this.child, required this.onTap});

  final Widget child;
  final VoidCallback onTap;

  @override
  State<_PressableGlass> createState() => _PressableGlassState();
}

class _PressableGlassState extends State<_PressableGlass> {
  bool _pressed = false;

  void _setPressed(bool value) => setState(() => _pressed = value);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: widget.onTap,
      onTapDown: (_) => _setPressed(true),
      onTapUp: (_) => _setPressed(false),
      onTapCancel: () => _setPressed(false),
      child: AnimatedScale(
        scale: _pressed ? 0.97 : 1.0,
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOut,
        child: AnimatedOpacity(
          opacity: _pressed ? 0.85 : 1.0,
          duration: const Duration(milliseconds: 120),
          child: widget.child,
        ),
      ),
    );
  }
}