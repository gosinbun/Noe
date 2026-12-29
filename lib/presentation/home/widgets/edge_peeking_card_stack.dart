import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:noe/core/theme/noe_dimensions.dart';
import 'package:noe/core/theme/noe_theme_tokens.dart';
import 'package:noe/domain/entities/account_models.dart';
import 'package:noe/presentation/providers/app_state_controller.dart';
import 'package:noe/presentation/shared/noe_institution_logo.dart';

/// Compact stacked bank cards flush to the right edge of Home Hero, each branded
/// with its official institution logo (front pill + peeking vertical spines).
/// Shares `NoeCardAnchorKeys.homePeekKey` for zero-duplicate Home <-> Accounts handoff.
final class EdgePeekingCardStack extends ConsumerStatefulWidget {
  const EdgePeekingCardStack({
    super.key,
    required this.topGroups,
    required this.onTap,
  });

  static const double cardWidth = 68;
  static const double cardStepX = 17;
  static const double deckHeight = 108;
  static const double cardStepY = 4;
  static const double cardRadius = 16;

  final List<AccountGroupModel> topGroups;
  final VoidCallback onTap;

  @override
  ConsumerState<EdgePeekingCardStack> createState() =>
      _EdgePeekingCardStackState();
}

class _EdgePeekingCardStackState extends ConsumerState<EdgePeekingCardStack> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final tokens = context.noeTokens;
    final isFlying = ref.watch(cardContinuityProvider).active;
    final duration = NoeMotion.effective(context, NoeMotion.peekHover);
    final slices = widget.topGroups.take(3).toList();
    final colors = slices.isNotEmpty
        ? slices.map((g) => tokens.brandForHex(g.colorHex).surface).toList()
        : <Color>[
            tokens.brandForHex('#FDE047').surface,
            tokens.brandForHex('#2DF0B5').surface,
            tokens.brandForHex('#38B6FF').surface,
          ];

    final count = colors.length;
    final deckWidth = EdgePeekingCardStack.cardWidth +
        ((count - 1) * EdgePeekingCardStack.cardStepX);
    final paintOrder = List<int>.generate(count, (k) => count - 1 - k);

    return Tooltip(
      message: 'Open Accounts & Pockets',
      child: Semantics(
        button: true,
        label: 'Open Accounts and Pockets with expand animation',
        child: GestureDetector(
          onTapDown: (_) => setState(() => _pressed = true),
          onTapCancel: () => setState(() => _pressed = false),
          onTapUp: (_) => setState(() => _pressed = false),
          onTap: widget.onTap,
          child: Opacity(
            opacity: isFlying ? 0.0 : 1.0,
            child: SizedBox(
              key: NoeCardAnchorKeys.homePeekKey,
              width: deckWidth,
              height: EdgePeekingCardStack.deckHeight,
              child: Stack(
                clipBehavior: Clip.none,
                children: paintOrder.map((i) {
                  final baseLeft = i * EdgePeekingCardStack.cardStepX;
                  final pressShift = _pressed ? -(i * 2.5) : 0.0;
                  final verticalInset = i * EdgePeekingCardStack.cardStepY;
                  final group = i < slices.length ? slices[i] : null;
                  return AnimatedPositioned(
                    duration: duration,
                    curve: NoeMotion.morphCurve,
                    left: baseLeft + pressShift,
                    top: verticalInset,
                    bottom: verticalInset,
                    width: EdgePeekingCardStack.cardWidth,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: colors[i],
                        borderRadius: BorderRadius.circular(
                          EdgePeekingCardStack.cardRadius,
                        ),
                        boxShadow: <BoxShadow>[
                          BoxShadow(
                            color: tokens.dark.navShadow,
                            blurRadius: 12,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(
                          EdgePeekingCardStack.cardRadius,
                        ),
                        child: group != null
                            ? HomeMiniCardFace(group: group, cardIndex: i)
                            : const SizedBox.shrink(),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
