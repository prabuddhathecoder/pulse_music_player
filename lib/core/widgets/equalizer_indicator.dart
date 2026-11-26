import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../app/theme/app_colors.dart';

/// Animated 3-bar audio equalizer indicator for active/playing tracks.
class EqualizerIndicator extends StatefulWidget {
  const EqualizerIndicator({
    super.key,
    required this.isPlaying,
    this.color,
    this.size,
  });

  final bool isPlaying;
  final Color? color;
  final double? size;

  @override
  State<EqualizerIndicator> createState() => _EqualizerIndicatorState();
}

class _EqualizerIndicatorState extends State<EqualizerIndicator>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    if (widget.isPlaying) {
      _controller.repeat();
    }
  }

  @override
  void didUpdateWidget(covariant EqualizerIndicator oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isPlaying && !_controller.isAnimating) {
      _controller.repeat();
    } else if (!widget.isPlaying && _controller.isAnimating) {
      _controller.stop();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final barColor = widget.color ?? context.pulseColors.secondaryAccent;
    final boxSize = widget.size ?? 18.w;
    final barWidth = (boxSize * 0.22).clamp(2.5, 5.0);

    return SizedBox(
      width: boxSize,
      height: boxSize,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          final phase = _controller.value * 2 * math.pi;
          final heights = widget.isPlaying
              ? [
                  0.35 + 0.65 * (0.5 + 0.5 * math.sin(phase)),
                  0.35 + 0.65 * (0.5 + 0.5 * math.sin(phase + 2.1)),
                  0.35 + 0.65 * (0.5 + 0.5 * math.sin(phase + 4.2)),
                ]
              : const [0.32, 0.55, 0.4];

          return Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: List.generate(3, (index) {
              return Container(
                width: barWidth,
                height: boxSize * heights[index],
                decoration: BoxDecoration(
                  color: barColor,
                  borderRadius: BorderRadius.circular(barWidth),
                ),
              );
            }),
          );
        },
      ),
    );
  }
}
