import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../app/theme/app_colors.dart';

/// Animated Play/Pause button using [AnimatedIcon] with minimum 48x48dp target.
class PlayPauseButton extends StatefulWidget {
  const PlayPauseButton({
    super.key,
    required this.isPlaying,
    required this.onPressed,
    this.isLoading = false,
    this.size,
    this.iconSize,
    this.filled = true,
    this.accentColor,
  });

  final bool isPlaying;
  final bool isLoading;
  final VoidCallback? onPressed;
  final double? size;
  final double? iconSize;
  final bool filled;
  final Color? accentColor;

  @override
  State<PlayPauseButton> createState() => _PlayPauseButtonState();
}

class _PlayPauseButtonState extends State<PlayPauseButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 220),
      value: widget.isPlaying ? 1.0 : 0.0,
    );
  }

  @override
  void didUpdateWidget(covariant PlayPauseButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isPlaying != oldWidget.isPlaying) {
      if (widget.isPlaying) {
        _controller.forward();
      } else {
        _controller.reverse();
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.pulseColors;
    final buttonSize = (widget.size ?? 48.w).clamp(48.0, 96.0);
    final iconDimension = widget.iconSize ?? (buttonSize * 0.48);
    final accent = widget.accentColor ?? colors.accent;

    return Semantics(
      button: true,
      enabled: widget.onPressed != null,
      label: widget.isPlaying ? 'Pause' : 'Play',
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: widget.isLoading ? null : widget.onPressed,
          customBorder: const CircleBorder(),
          child: Ink(
            width: buttonSize,
            height: buttonSize,
            decoration: widget.filled
                ? BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [accent, colors.secondaryAccent],
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: accent.withValues(alpha: 0.35),
                        blurRadius: 16,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  )
                : BoxDecoration(
                    shape: BoxShape.circle,
                    color: colors.cardElevated.withValues(alpha: 0.7),
                  ),
            child: Center(
              child: widget.isLoading
                  ? SizedBox(
                      width: iconDimension * 0.8,
                      height: iconDimension * 0.8,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.4,
                        color: widget.filled
                            ? Colors.white
                            : colors.textPrimary,
                      ),
                    )
                  : AnimatedIcon(
                      icon: AnimatedIcons.play_pause,
                      progress: _controller,
                      size: iconDimension,
                      color: widget.filled ? Colors.white : colors.textPrimary,
                    ),
            ),
          ),
        ),
      ),
    );
  }
}
