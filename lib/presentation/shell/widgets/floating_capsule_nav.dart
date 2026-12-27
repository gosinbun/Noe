import 'package:material_ui/material_ui.dart';
import 'package:noe/core/theme/noe_dimensions.dart';
import 'package:noe/core/theme/noe_theme_tokens.dart';
import 'package:noe/presentation/shell/widgets/nav_dock_items.dart';

/// Floating Pill Capsule Navbar (3-tab pill with smooth sliding focus indicator +
/// separated circular Settings pill). Slides downward on scroll or keyboard open.
final class FloatingCapsuleNavBar extends StatefulWidget {
  const FloatingCapsuleNavBar({
    super.key,
    required this.currentIndex,
    required this.isVisible,
    required this.onSelectTab,
  });

  final int currentIndex;
  final bool isVisible;
  final ValueChanged<int> onSelectTab;

  @override
  State<FloatingCapsuleNavBar> createState() => _FloatingCapsuleNavBarState();
}

class _FloatingCapsuleNavBarState extends State<FloatingCapsuleNavBar> {
  static const double _slotWidth = 68;
  static const double _slotGap = 4;
  static const double _slotHeight = NoeSpacing.minTouchTarget;

  int _lastDockIndex = 1;

  @override
  void initState() {
    super.initState();
    if (widget.currentIndex < 3) _lastDockIndex = widget.currentIndex;
  }

  @override
  void didUpdateWidget(covariant FloatingCapsuleNavBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.currentIndex < 3) _lastDockIndex = widget.currentIndex;
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.noeTokens;
    final bottomInset = MediaQuery.viewPaddingOf(context).bottom;
    final keyboardOpen = MediaQuery.viewInsetsOf(context).bottom > 0;
    final shown = widget.isVisible && !keyboardOpen;
    final hideDuration = NoeMotion.effective(context, NoeMotion.navAutoHide);
    final slideDuration = NoeMotion.effective(context, NoeMotion.navSlideFocus);
    final settingsActive = widget.currentIndex == 3;
    final dockWidth = (_slotWidth * 3) + (_slotGap * 2);

    return Positioned(
      left: 0,
      right: 0,
      bottom: bottomInset + 12,
      child: RepaintBoundary(
        child: Center(
          child: IgnorePointer(
            ignoring: !shown,
            child: AnimatedSlide(
              duration: hideDuration,
              curve: NoeMotion.navCurve,
              offset: shown ? Offset.zero : const Offset(0, 1.5),
              child: AnimatedOpacity(
                duration: hideDuration,
                curve: NoeMotion.navCurve,
                opacity: shown ? 1.0 : 0.0,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: tokens.dark.navCapsule,
                        borderRadius: BorderRadius.circular(NoeRadii.pill),
                        border: Border.all(color: tokens.dark.borderSubtle),
                        boxShadow: tokens.floatingNavShadows,
                      ),
                      child: SizedBox(
                        width: dockWidth,
                        height: _slotHeight,
                        child: Stack(
                          children: <Widget>[
                            AnimatedPositioned(
                              duration: slideDuration,
                              curve: NoeMotion.morphCurve,
                              left: _lastDockIndex * (_slotWidth + _slotGap),
                              top: 0,
                              width: _slotWidth,
                              height: _slotHeight,
                              child: AnimatedOpacity(
                                duration: slideDuration,
                                curve: NoeMotion.morphCurve,
                                opacity: settingsActive ? 0.0 : 1.0,
                                child: AnimatedScale(
                                  duration: slideDuration,
                                  curve: NoeMotion.morphCurve,
                                  scale: settingsActive ? 0.78 : 1.0,
                                  child: DecoratedBox(
                                    decoration: BoxDecoration(
                                      color: tokens.lightSheet.bgSurface,
                                      borderRadius: BorderRadius.circular(
                                        NoeRadii.pill,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: <Widget>[
                                DockTabSlot(
                                  width: _slotWidth,
                                  height: _slotHeight,
                                  icon: Icons.grid_view_rounded,
                                  label: 'Analytics & AI',
                                  isActive: widget.currentIndex == 0,
                                  duration: slideDuration,
                                  onTap: () => widget.onSelectTab(0),
                                ),
                                const SizedBox(width: _slotGap),
                                DockTabSlot(
                                  width: _slotWidth,
                                  height: _slotHeight,
                                  icon: Icons.home_rounded,
                                  label: 'Home',
                                  isActive: widget.currentIndex == 1,
                                  duration: slideDuration,
                                  onTap: () => widget.onSelectTab(1),
                                ),
                                const SizedBox(width: _slotGap),
                                DockTabSlot(
                                  width: _slotWidth,
                                  height: _slotHeight,
                                  icon: Icons.credit_card_rounded,
                                  label: 'Accounts & Pockets',
                                  isActive: widget.currentIndex == 2,
                                  duration: slideDuration,
                                  onTap: () => widget.onSelectTab(2),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    SeparatedSettingsCircle(
                      isActive: settingsActive,
                      duration: slideDuration,
                      onTap: () => widget.onSelectTab(3),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
