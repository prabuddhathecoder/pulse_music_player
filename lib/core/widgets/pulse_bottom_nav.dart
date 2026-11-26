import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../app/theme/app_colors.dart';

/// Custom Pulse bottom navigation bar supporting dark & light themes cleanly.
class PulseBottomNav extends StatelessWidget {
  const PulseBottomNav({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  final int currentIndex;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.pulseColors;

    return Container(
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border(top: BorderSide(color: colors.border)),
      ),
      child: SafeArea(
        top: false,
        child: NavigationBar(
          height: 64.h.clamp(58.0, 74.0),
          backgroundColor: Colors.transparent,
          elevation: 0,
          indicatorColor: colors.accent.withValues(alpha: 0.18),
          selectedIndex: currentIndex,
          onDestinationSelected: onTap,
          labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
          destinations: [
            NavigationDestination(
              icon: Icon(Icons.explore_outlined, color: colors.textSecondary),
              selectedIcon: Icon(Icons.explore_rounded, color: colors.accent),
              label: 'Discover',
            ),
            NavigationDestination(
              icon: Icon(Icons.search_rounded, color: colors.textSecondary),
              selectedIcon: Icon(
                Icons.search_rounded,
                color: colors.secondaryAccent,
              ),
              label: 'Search',
            ),
            NavigationDestination(
              icon: Icon(
                Icons.library_music_outlined,
                color: colors.textSecondary,
              ),
              selectedIcon: Icon(
                Icons.library_music_rounded,
                color: colors.accent,
              ),
              label: 'Library',
            ),
          ],
        ),
      ),
    );
  }
}
