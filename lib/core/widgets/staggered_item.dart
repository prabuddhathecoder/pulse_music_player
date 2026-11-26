import 'package:flutter/material.dart';

/// Lightweight staggered entrance animation for list rows without blocking layout.
class StaggeredItem extends StatefulWidget {
  const StaggeredItem({super.key, required this.index, required this.child});

  final int index;
  final Widget child;

  @override
  State<StaggeredItem> createState() => _StaggeredItemState();
}

class _StaggeredItemState extends State<StaggeredItem>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _opacity;
  late final Animation<Offset> _offset;

  @override
  void initState() {
    super.initState();
    final delayMs = (widget.index.clamp(0, 8) * 35);
    _controller = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: 280 + delayMs),
    );
    final curve = CurvedAnimation(
      parent: _controller,
      curve: Interval(
        delayMs / (280 + delayMs),
        1.0,
        curve: Curves.easeOutCubic,
      ),
    );
    _opacity = Tween<double>(begin: 0, end: 1).animate(curve);
    _offset = Tween<Offset>(
      begin: const Offset(0, 0.08),
      end: Offset.zero,
    ).animate(curve);

    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _opacity,
      child: SlideTransition(position: _offset, child: widget.child),
    );
  }
}
