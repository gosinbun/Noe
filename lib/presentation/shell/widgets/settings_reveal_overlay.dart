import 'dart:async';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:noe/core/theme/noe_theme_tokens.dart';
import 'package:noe/presentation/settings/settings_screen.dart';

/// Layered Circular Ripple Reveal overlay for Settings:
/// 1. Dynamic origin circular `ClipPath` (24dp -> full screen, 780ms, easeInOutCubic)
/// 2. Drives `progressNotifier` so the old screen behind it performs a 3D Depth Push (scale 0.95, dim 0.75, blur 2px)
/// 3. Renders a subtle 1.5dp luminous Ripple Edge Ring that fades out before reaching screen corners
/// 4. Triggers staggered entrance (`180ms + 55ms * index`, `translateY 14 -> 0`) inside `SettingsScreen`.
final class SettingsRevealOverlay extends StatefulWidget {
  const SettingsRevealOverlay({
    super.key,
    required this.origin,
    required this.progressNotifier,
    required this.onCompleted,
  });

  final Offset? origin;
  final ValueNotifier<double> progressNotifier;
  final VoidCallback onCompleted;

  @override
  State<SettingsRevealOverlay> createState() => _SettingsRevealOverlayState();
}

class _SettingsRevealOverlayState extends State<SettingsRevealOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 780),
  );

  @override
  void initState() {
    super.initState();
    _ctrl.addListener(_syncDepthProgress);
    _ctrl.addStatusListener((status) {
      if (status == AnimationStatus.completed && mounted) {
        widget.progressNotifier.value = 0.0;
        widget.onCompleted();
      }
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (MediaQuery.disableAnimationsOf(context)) {
        widget.progressNotifier.value = 0.0;
        widget.onCompleted();
        return;
      }
      _ctrl.forward();
    });
  }

  void _syncDepthProgress() {
    widget.progressNotifier.value = Curves.easeInOutCubic.transform(_ctrl.value);
  }

  @override
  void dispose() {
    _ctrl.removeListener(_syncDepthProgress);
    widget.progressNotifier.value = 0.0;
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.noeTokens;
    final mq = MediaQuery.of(context);
    final size = mq.size;
    final center = widget.origin ??
        Offset(size.width * 0.78, size.height - mq.viewPadding.bottom - 42);
    final maxRadius = _farthestCornerDistance(center, size);

    return Positioned.fill(
      child: IgnorePointer(
        child: AnimatedBuilder(
          animation: _ctrl,
          builder: (context, child) {
            final t = Curves.easeInOutCubic.transform(_ctrl.value);
            final radius = 24.0 + ((maxRadius - 24.0) * t);
            // Ripple edge ring fades smoothly out before reaching the screen edge.
            final ringFade = 1.0 -
                const Interval(0.30, 0.95, curve: Curves.easeOut).transform(t);
            final ringAlpha = (0.34 * ringFade).clamp(0.0, 0.34);

            return Stack(
              children: <Widget>[
                ClipPath(
                  clipper: _CircularRevealClipper(
                    center: center,
                    radius: radius,
                  ),
                  child: child,
                ),
                if (ringAlpha > 0.005)
                  Positioned.fill(
                    child: CustomPaint(
                      painter: _RippleEdgePainter(
                        center: center,
                        radius: radius,
                        color: tokens.dark.textPrimary.withValues(
                          alpha: ringAlpha,
                        ),
                      ),
                    ),
                  ),
              ],
            );
          },
          child: ColoredBox(
            color: tokens.dark.bgCanvas,
            child: const SafeArea(
              top: true,
              bottom: false,
              child: SettingsScreen(staggerEntrance: true),
            ),
          ),
        ),
      ),
    );
  }

  double _farthestCornerDistance(Offset center, Size size) {
    final dx = math.max(center.dx, size.width - center.dx);
    final dy = math.max(center.dy, size.height - center.dy);
    return math.sqrt((dx * dx) + (dy * dy)) + 24.0;
  }
}

/// Content stagger item (`180ms + 55ms * index`, `opacity 0 -> 1`, `translateY 14 -> 0`).
final class SettingsStaggerItem extends StatefulWidget {
  const SettingsStaggerItem({
    super.key,
    required this.index,
    required this.enabled,
    required this.child,
  });

  final int index;
  final bool enabled;
  final Widget child;

  @override
  State<SettingsStaggerItem> createState() => _SettingsStaggerItemState();
}

class _SettingsStaggerItemState extends State<SettingsStaggerItem>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 320),
    value: widget.enabled ? 0.0 : 1.0,
  );
  Timer? _delayTimer;

  @override
  void initState() {
    super.initState();
    if (widget.enabled) {
      final delayMs = 180 + (widget.index * 55);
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
    if (!widget.enabled) return widget.child;
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (context, child) {
        final t = Curves.easeOutCubic.transform(_ctrl.value);
        return Opacity(
          opacity: t.clamp(0.0, 1.0),
          child: Transform.translate(
            offset: Offset(0, 14.0 * (1.0 - t)),
            child: child,
          ),
        );
      },
      child: widget.child,
    );
  }
}

final class _CircularRevealClipper extends CustomClipper<Path> {
  const _CircularRevealClipper({
    required this.center,
    required this.radius,
  });

  final Offset center;
  final double radius;

  @override
  Path getClip(Size size) =>
      Path()..addOval(Rect.fromCircle(center: center, radius: radius));

  @override
  bool shouldReclip(_CircularRevealClipper oldClipper) =>
      oldClipper.radius != radius || oldClipper.center != center;
}

final class _RippleEdgePainter extends CustomPainter {
  const _RippleEdgePainter({
    required this.center,
    required this.radius,
    required this.color,
  });

  final Offset center;
  final double radius;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    canvas.drawCircle(center, radius, paint);
  }

  @override
  bool shouldRepaint(_RippleEdgePainter oldDelegate) =>
      oldDelegate.radius != radius ||
      oldDelegate.center != center ||
      oldDelegate.color != color;
}
