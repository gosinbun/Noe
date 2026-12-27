import 'package:material_ui/material_ui.dart';

/// Spacing grid base 4dp per DESIGN.md §2.2.
final class NoeSpacing {
  const NoeSpacing._();

  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double base = 16;
  static const double lg = 20;
  static const double xl = 24;
  static const double xxl = 32;
  static const double bottomNavSafeSpacer = 96;
  static const double minTouchTarget = 48;
  static const double maxContentWidth = 520;
  static const double compactBreakpoint = 360;
  static const double largeBreakpoint = 480;
}

/// Standard rounded & pill border radius scale per DESIGN.md §2.2 (zero squircles).
final class NoeRadii {
  const NoeRadii._();

  static const double sheetTop = 30;
  static const double modal = 24;
  static const double dialog = 24;
  static const double institutionCard = 22;
  static const double surfaceCard = 18;
  static const double input = 14;
  static const double chip = 12;
  static const double pill = 9999;
}

/// Motion timings & curves per DESIGN.md §3.
final class NoeMotion {
  const NoeMotion._();

  static const Duration cardMorph = Duration(milliseconds: 740);
  static const Duration cardSlide = Duration(milliseconds: 320);
  static const int cardStaggerMs = 50;
  static const Duration navAutoHide = Duration(milliseconds: 220);
  static const Duration navIdleDelay = Duration(milliseconds: 280);
  static const Duration navSlideFocus = Duration(milliseconds: 280);
  static const Duration pressFeedback = Duration(milliseconds: 140);
  static const Duration tabSwitch = Duration(milliseconds: 220);
  static const Duration filterReveal = Duration(milliseconds: 240);
  static const Duration modalEnter = Duration(milliseconds: 220);
  static const Duration modalExit = Duration(milliseconds: 180);
  static const Duration peekHover = Duration(milliseconds: 240);
  static const Duration shimmerLoop = Duration(milliseconds: 1400);

  static const Curve morphCurve = Cubic(0.22, 1.0, 0.36, 1.0);
  static const Curve navCurve = Cubic(0.4, 0.0, 0.2, 1.0);

  static Duration effective(BuildContext context, Duration normal) {
    return MediaQuery.disableAnimationsOf(context) ? Duration.zero : normal;
  }
}
