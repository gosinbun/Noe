import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:noe/core/theme/noe_dimensions.dart';
import 'package:noe/domain/entities/account_models.dart';
import 'package:noe/presentation/accounts/widgets/institution_card_surface.dart';
import 'package:noe/presentation/providers/app_state_controller.dart';

/// Data bundle for one institution card inside `AccountsCardDeck`.
final class AccountCardEntry {
  const AccountCardEntry({
    required this.group,
    required this.pocketCount,
    required this.totalExpenseIdr,
    required this.confirmedTxCount,
    required this.listenerActive,
    required this.onOpenDetail,
    required this.onFilterTransactions,
  });

  final AccountGroupModel group;
  final int pocketCount;
  final int totalExpenseIdr;
  final int confirmedTxCount;
  final bool listenerActive;
  final VoidCallback onOpenDetail;
  final VoidCallback onFilterTransactions;
}

/// 2-phase continuous card deck choreography for Accounts & Pockets:
/// Phase 1 (0%–42%): Top 3 cards slide in from the right edge STILL STACKED (Card 0 in front).
/// Phase 2 (38%–100%): Stacked deck deals/unfolds smoothly downward card-by-card, followed by Card 3+.
final class AccountsCardDeck extends ConsumerStatefulWidget {
  const AccountsCardDeck({
    super.key,
    required this.entries,
    required this.morphTick,
  });

  final List<AccountCardEntry> entries;
  final int morphTick;

  @override
  ConsumerState<AccountsCardDeck> createState() => _AccountsCardDeckState();
}

class _AccountsCardDeckState extends ConsumerState<AccountsCardDeck>
    with SingleTickerProviderStateMixin {
  double _measuredPitch = 252.0;

  late final AnimationController _anim = AnimationController(
    vsync: this,
    duration: NoeMotion.cardMorph,
    value: 1.0,
  );

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _measureFrontCard();
      if (widget.morphTick > 0) _playContinuity();
    });
  }

  @override
  void didUpdateWidget(covariant AccountsCardDeck oldWidget) {
    super.didUpdateWidget(oldWidget);
    WidgetsBinding.instance.addPostFrameCallback((_) => _measureFrontCard());
    if (oldWidget.morphTick != widget.morphTick && widget.morphTick > 0) {
      _playContinuity();
    }
  }

  void _measureFrontCard() {
    if (!mounted) return;
    final box = NoeCardAnchorKeys.accountSlotKeys[0].currentContext?.findRenderObject();
    if (box is RenderBox && box.hasSize && box.size.height > 100) {
      _measuredPitch = box.size.height + 16.0;
    }
  }

  Future<void> _playContinuity() async {
    if (!mounted) return;
    if (MediaQuery.disableAnimationsOf(context)) {
      _anim.value = 1.0;
      return;
    }
    _measureFrontCard();
    _anim.value = 0.0;
    await _anim.forward();
  }

  @override
  void dispose() {
    _anim.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isOverlayFlying = ref.watch(cardContinuityProvider).active;
    final topCount = widget.entries.length < 3 ? widget.entries.length : 3;
    final deckEntries = widget.entries.take(topCount).toList();
    final tailEntries = widget.entries.skip(topCount).toList();
    final screenW = MediaQuery.sizeOf(context).width;

    return AnimatedBuilder(
      animation: _anim,
      builder: (context, _) {
        final t = _anim.value;
        // Phase 1: Slide entire stacked deck from right peeking edge to center.
        final p1 = const Interval(
          0.0,
          0.42,
          curve: Curves.easeOutCubic,
        ).transform(t);
        final deckShiftX = (screenW * 0.56) * (1.0 - p1);
        final deckScale = 0.80 + (0.20 * p1);
        final deckOpacity = isOverlayFlying
            ? 0.0
            : (0.88 + (0.12 * p1)).clamp(0.0, 1.0);

        return Column(
          children: <Widget>[
            // VerticalDirection.up lays Card 0 at TOP while painting Card 0 LAST (in front of Card 1 & 2).
            Opacity(
              opacity: deckOpacity,
              child: Transform.translate(
                offset: Offset(deckShiftX, 0),
                child: Transform.scale(
                  scale: deckScale,
                  alignment: Alignment.topCenter,
                  child: Column(
                    verticalDirection: VerticalDirection.up,
                    children: List<Widget>.generate(deckEntries.length, (rev) {
                      final idx = deckEntries.length - 1 - rev;
                      return _buildDeckCard(idx, deckEntries[idx], t);
                    }),
                  ),
                ),
              ),
            ),
            ...List<Widget>.generate(tailEntries.length, (j) {
              final start = (0.54 + (j * 0.04)).clamp(0.54, 0.78);
              final pt = Interval(
                start,
                1.0,
                curve: NoeMotion.morphCurve,
              ).transform(t);
              return Opacity(
                opacity: isOverlayFlying ? 0.0 : pt.clamp(0.0, 1.0),
                child: Transform.translate(
                  offset: Offset(0, -28.0 * (1.0 - pt)),
                  child: _cardBox(tailEntries[j]),
                ),
              );
            }),
          ],
        );
      },
    );
  }

  Widget _buildDeckCard(int index, AccountCardEntry entry, double t) {
    final slotKey = index < NoeCardAnchorKeys.accountSlotKeys.length
        ? NoeCardAnchorKeys.accountSlotKeys[index]
        : null;
    final card = _cardBox(entry, key: slotKey);
    if (index == 0) return card;

    // Phase 2: Card 1 & Card 2 unfold smoothly downward from tightly stacked behind Card 0.
    final start = index == 1 ? 0.36 : 0.45;
    final end = index == 1 ? 0.86 : 0.98;
    final p2 = Interval(start, end, curve: NoeMotion.morphCurve).transform(t);
    final collapsed = 1.0 - p2;

    final stackDy = -(index * (_measuredPitch - 18.0)) * collapsed;
    final stackDx = (index * 12.0) * collapsed;
    final scale = (1.0 - (index * 0.055 * collapsed)).clamp(0.85, 1.0);
    final angle = (index * 0.018) * collapsed;

    return Transform.translate(
      offset: Offset(stackDx, stackDy),
      child: Transform.rotate(
        angle: angle,
        alignment: Alignment.topCenter,
        child: Transform.scale(
          scale: scale,
          alignment: Alignment.topCenter,
          child: card,
        ),
      ),
    );
  }

  Widget _cardBox(AccountCardEntry entry, {Key? key}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: KeyedSubtree(
        key: key,
        child: InstitutionCardSurface(
          group: entry.group,
          pocketCount: entry.pocketCount,
          totalExpenseIdr: entry.totalExpenseIdr,
          confirmedTxCount: entry.confirmedTxCount,
          listenerActive: entry.listenerActive,
          onOpenDetail: entry.onOpenDetail,
          onFilterTransactions: entry.onFilterTransactions,
        ),
      ),
    );
  }
}
