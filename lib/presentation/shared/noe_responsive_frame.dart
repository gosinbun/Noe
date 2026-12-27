import 'package:material_ui/material_ui.dart';
import 'package:noe/core/theme/noe_dimensions.dart';
import 'package:noe/core/theme/noe_theme_tokens.dart';

/// Pembungkus layout responsif Android sesuai DESIGN.md §5.1 (320-360dp / 390-430dp / >=480dp).
final class NoeResponsiveFrame extends StatelessWidget {
  const NoeResponsiveFrame({
    super.key,
    required this.child,
    this.backgroundColor,
  });

  final Widget child;
  final Color? backgroundColor;

  static double gutterForWidth(double width) {
    return width <= NoeSpacing.compactBreakpoint
        ? NoeSpacing.base
        : NoeSpacing.lg;
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.noeTokens;
    return ColoredBox(
      color: backgroundColor ?? tokens.dark.bgCanvas,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: NoeSpacing.maxContentWidth,
          ),
          child: child,
        ),
      ),
    );
  }
}
