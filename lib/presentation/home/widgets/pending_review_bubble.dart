import 'package:material_ui/material_ui.dart';
import 'package:noe/core/theme/noe_dimensions.dart';
import 'package:noe/core/theme/noe_theme_tokens.dart';
import 'package:noe/core/theme/noe_typography.dart';

/// Bottom-left circular floating `!` alert bubble shown on Home when pending items need review.
final class PendingReviewBubble extends StatelessWidget {
  const PendingReviewBubble({
    super.key,
    required this.pendingCount,
    required this.navVisible,
    required this.onTap,
  });

  final int pendingCount;
  final bool navVisible;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    if (pendingCount <= 0) return const SizedBox.shrink();
    final tokens = context.noeTokens;
    final bottomInset = MediaQuery.viewPaddingOf(context).bottom;
    final keyboardOpen = MediaQuery.viewInsetsOf(context).bottom > 0;
    final duration = NoeMotion.effective(context, NoeMotion.navAutoHide);

    return AnimatedPositioned(
      duration: duration,
      curve: NoeMotion.navCurve,
      left: 16,
      bottom: keyboardOpen ? -80 : bottomInset + (navVisible ? 84 : 18),
      child: RepaintBoundary(
        child: IgnorePointer(
          ignoring: keyboardOpen,
          child: AnimatedOpacity(
            duration: duration,
            opacity: keyboardOpen ? 0.0 : 1.0,
            child: Tooltip(
              message: '$pendingCount item(s) waiting for review',
              child: Semantics(
                button: true,
                label: 'Review $pendingCount pending transaction(s)',
                child: Material(
                  color: tokens.semantic.confirmHighlight,
                  shape: const CircleBorder(),
                  elevation: 0,
                  child: InkWell(
                    onTap: onTap,
                    customBorder: const CircleBorder(),
                    child: Container(
                      width: 52,
                      height: 52,
                      decoration: BoxDecoration(
                        color: tokens.semantic.confirmHighlight,
                        shape: BoxShape.circle,
                        boxShadow: tokens.floatingNavShadows,
                      ),
                      child: Stack(
                        clipBehavior: Clip.none,
                        alignment: Alignment.center,
                        children: <Widget>[
                          Icon(
                            Icons.priority_high_rounded,
                            size: 26,
                            color: tokens.textOnBrightCard,
                          ),
                          Positioned(
                            top: -2,
                            right: -2,
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 5),
                              constraints: const BoxConstraints(
                                minWidth: 20,
                                minHeight: 20,
                              ),
                              decoration: BoxDecoration(
                                color: tokens.semantic.badgeCounterBg,
                                borderRadius: BorderRadius.circular(NoeRadii.pill),
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                pendingCount > 99 ? '99+' : '$pendingCount',
                                style: NoeTypography.caption(
                                  color: tokens.semantic.badgeCounterText,
                                  size: 10,
                                  weight: FontWeight.w800,
                                  tabular: true,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
