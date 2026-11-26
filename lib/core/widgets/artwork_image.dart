import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../app/theme/app_colors.dart';

/// Displays album artwork with caching, loading placeholder, and designed fallback.
class ArtworkImage extends StatelessWidget {
  const ArtworkImage({
    super.key,
    required this.imageUrl,
    required this.size,
    this.borderRadius,
    this.fit = BoxFit.cover,
    this.semanticLabel,
  });

  final String? imageUrl;
  final double size;
  final double? borderRadius;
  final BoxFit fit;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final radius = borderRadius ?? 12.r;
    final url = imageUrl?.trim();

    Widget child;
    if (url == null || url.isEmpty) {
      child = _ArtworkFallback(size: size);
    } else {
      child = CachedNetworkImage(
        imageUrl: url,
        width: size,
        height: size,
        fit: fit,
        fadeInDuration: const Duration(milliseconds: 220),
        placeholder: (context, _) => _ArtworkPlaceholder(size: size),
        errorWidget: (context, _, _) => _ArtworkFallback(size: size),
      );
    }

    return Semantics(
      image: true,
      label: semanticLabel ?? 'Album artwork',
      child: ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: SizedBox(width: size, height: size, child: child),
      ),
    );
  }
}

class _ArtworkPlaceholder extends StatelessWidget {
  const _ArtworkPlaceholder({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    final colors = context.pulseColors;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [colors.card, colors.cardElevated],
        ),
      ),
      child: Center(
        child: Icon(
          Icons.graphic_eq_rounded,
          size: (size * 0.34).clamp(16.0, 48.0),
          color: colors.textMuted.withValues(alpha: 0.45),
        ),
      ),
    );
  }
}

class _ArtworkFallback extends StatelessWidget {
  const _ArtworkFallback({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    final colors = context.pulseColors;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            colors.accent.withValues(alpha: 0.32),
            colors.secondaryAccent.withValues(alpha: 0.22),
            colors.cardElevated,
          ],
        ),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: size * 0.62,
            height: size * 0.62,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.14),
                width: 1.5,
              ),
            ),
          ),
          Icon(
            Icons.music_note_rounded,
            size: (size * 0.34).clamp(18.0, 56.0),
            color: colors.textPrimary.withValues(alpha: 0.85),
          ),
        ],
      ),
    );
  }
}
