import 'package:material_ui/material_ui.dart';
import 'package:noe/core/theme/noe_dimensions.dart';
import 'package:noe/core/theme/noe_theme_tokens.dart';
import 'package:noe/core/theme/noe_typography.dart';

/// Application ThemeData builder with `NoeThemeTokens` ThemeExtension.
final class NoeTheme {
  const NoeTheme._();

  static ThemeData build() {
    const tokens = NoeThemeTokens.standard;
    final dark = tokens.dark;
    final light = tokens.lightSheet;
    final semantic = tokens.semantic;

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      fontFamily: NoeTypography.fontFamily,
      scaffoldBackgroundColor: dark.bgCanvas,
      materialTapTargetSize: MaterialTapTargetSize.padded,
      colorScheme: ColorScheme.dark(
        primary: light.bgSurface,
        onPrimary: light.textPrimary,
        secondary: semantic.netPositiveDark,
        onSecondary: tokens.textOnBrightCard,
        surface: dark.bgElevated,
        onSurface: dark.textPrimary,
        error: semantic.errorTextDark,
        onError: dark.bgCanvas,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: dark.bgDialog,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(NoeRadii.dialog),
          side: BorderSide(color: dark.borderSubtle),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: dark.bgDialog,
        modalBarrierColor: dark.modalBackdrop,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(NoeRadii.modal),
          ),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: dark.bgElevated,
        contentTextStyle: NoeTypography.body(color: dark.textPrimary),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(NoeRadii.surfaceCard),
          side: BorderSide(color: dark.borderSubtle),
        ),
      ),
      extensions: const <ThemeExtension<Object?>>[tokens],
    );
  }
}
