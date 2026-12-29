import 'dart:async';

import 'package:material_ui/material_ui.dart';

/// Slow top-to-bottom element reveal (`index * 85ms` stagger, `480ms` easeOutCubic).
/// When `revealTick == 0` (initial cold open), renders immediately with zero delay.
/// Whenever `revealTick` increments, each element smoothly fades and settles into place.
final class NoeCascadeReveal extends StatefulWidget {
  const NoeCascadeReveal({
    super.key,
    required this.index,
    required this.revealTick,
    required this.child,
  });

  final int index;
  final int revealTick;
  final Widget child;

  @override
  State<NoeCascadeReveal> createState() => _NoeCascadeRevealState();
}

class _NoeCascadeRevealState extends State<NoeCascadeReveal>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 480),
    value: widget.revealTick > 0 ? 0.0 : 1.0,
  );
  Timer? _delayTimer;

  @override
  void initState() {
    super.initState();
    if (widget.revealTick > 0) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _playCascade());
    }
  }

  @override
  void didUpdateWidget(covariant NoeCascadeReveal oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.revealTick != widget.revealTick && widget.revealTick > 0) {
      _playCascade();
    }
  }

  void _playCascade() {
    if (!mounted) return;
    _delayTimer?.cancel();
    if (MediaQuery.disableAnimationsOf(context)) {
      _ctrl.value = 1.0;
      return;
    }
    _ctrl.value = 0.0;
    final delayMs = widget.index.clamp(0, 7) * 85;
    if (delayMs == 0) {
      _ctrl.forward();
    } else {
      _delayTimer = Timer(Duration(milliseconds: delayMs), () {
        if (mounted) _ctrl.forward();
      });
    }
  }

  @override
  void dispose() {
    _delayTimer?.cancel();
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.revealTick == 0) return widget.child;
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (context, child) {
        final t = Curves.easeOutCubic.transform(_ctrl.value);
        return Opacity(
          opacity: t.clamp(0.0, 1.0),
          child: Transform.translate(
            offset: Offset(0, 16.0 * (1.0 - t)),
            child: Transform.scale(
              scale: 0.985 + (0.015 * t),
              alignment: Alignment.topCenter,
              child: child,
            ),
          ),
        );
      },
      child: widget.child,
    );
  }
}
