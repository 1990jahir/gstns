import 'package:flutter/material.dart';

/// Smooth directional slide + fade + size switcher for tab panels and step views.
/// Automatically slides horizontally in the direction of tab navigation
/// (`tabIndex > previous` slides in from right; `tabIndex < previous` from left).
class AnimatedTabContent extends StatefulWidget {
  final int tabIndex;
  final Widget child;
  final Duration duration;

  const AnimatedTabContent({
    super.key,
    required this.tabIndex,
    required this.child,
    this.duration = const Duration(milliseconds: 260),
  });

  @override
  State<AnimatedTabContent> createState() => _AnimatedTabContentState();
}

class _AnimatedTabContentState extends State<AnimatedTabContent> {
  int _direction = 1;

  @override
  void didUpdateWidget(covariant AnimatedTabContent oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.tabIndex != oldWidget.tabIndex) {
      _direction = widget.tabIndex >= oldWidget.tabIndex ? 1 : -1;
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedSize(
      duration: widget.duration,
      curve: Curves.easeOutCubic,
      alignment: Alignment.topCenter,
      child: AnimatedSwitcher(
        duration: widget.duration,
        switchInCurve: Curves.easeOutCubic,
        switchOutCurve: Curves.easeInCubic,
        layoutBuilder: (currentChild, previousChildren) {
          return Stack(
            alignment: Alignment.topCenter,
            children: [
              ...previousChildren,
              ?currentChild,
            ],
          );
        },
        transitionBuilder: (child, anim) {
          final isIncoming = child.key == ValueKey<int>(widget.tabIndex);
          final beginOffset = isIncoming
              ? Offset(0.06 * _direction, 0)
              : Offset(-0.04 * _direction, 0);

          return FadeTransition(
            opacity: anim,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: beginOffset,
                end: Offset.zero,
              ).animate(anim),
              child: child,
            ),
          );
        },
        child: KeyedSubtree(
          key: ValueKey<int>(widget.tabIndex),
          child: widget.child,
        ),
      ),
    );
  }
}
