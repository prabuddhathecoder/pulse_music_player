import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../app/theme/app_colors.dart';
import '../utils/duration_formatter.dart';

/// Interactive audio seek bar with `m:ss` elapsed & total labels and Semantics.
class CustomSeekBar extends StatefulWidget {
  const CustomSeekBar({
    super.key,
    required this.position,
    required this.duration,
    required this.onSeek,
    this.accentColor,
  });

  final Duration position;
  final Duration duration;
  final ValueChanged<Duration> onSeek;
  final Color? accentColor;

  @override
  State<CustomSeekBar> createState() => _CustomSeekBarState();
}

class _CustomSeekBarState extends State<CustomSeekBar> {
  double? _dragValueMs;

  @override
  Widget build(BuildContext context) {
    final colors = context.pulseColors;
    final textTheme = Theme.of(context).textTheme;
    final activeColor = widget.accentColor ?? colors.secondaryAccent;

    final totalMs = widget.duration.inMilliseconds > 0
        ? widget.duration.inMilliseconds.toDouble()
        : 30000.0;
    final currentMs =
        (_dragValueMs ?? widget.position.inMilliseconds.toDouble()).clamp(
          0.0,
          totalMs,
        );

    final displayPosition = Duration(milliseconds: currentMs.round());
    final elapsedText = DurationFormatter.format(displayPosition);
    final totalText = DurationFormatter.format(widget.duration);

    return Semantics(
      label: 'Playback progress, $elapsedText of $totalText',
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              trackHeight: 4,
              thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 7),
              overlayShape: const RoundSliderOverlayShape(overlayRadius: 18),
              activeTrackColor: activeColor,
              inactiveTrackColor: colors.textMuted.withValues(alpha: 0.28),
              thumbColor: Colors.white,
              overlayColor: activeColor.withValues(alpha: 0.2),
            ),
            child: SizedBox(
              height: 48,
              child: Slider(
                value: currentMs,
                min: 0.0,
                max: totalMs,
                semanticFormatterCallback: (value) {
                  return DurationFormatter.format(
                    Duration(milliseconds: value.round()),
                  );
                },
                onChangeStart: (value) {
                  setState(() => _dragValueMs = value);
                },
                onChanged: (value) {
                  setState(() => _dragValueMs = value);
                },
                onChangeEnd: (value) {
                  setState(() => _dragValueMs = null);
                  widget.onSeek(Duration(milliseconds: value.round()));
                },
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 10.w),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  elapsedText,
                  style: textTheme.bodySmall?.copyWith(
                    color: colors.textSecondary,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
                Text(
                  totalText,
                  style: textTheme.bodySmall?.copyWith(
                    color: colors.textSecondary,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
