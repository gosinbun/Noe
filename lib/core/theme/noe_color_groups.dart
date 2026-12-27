import 'package:material_ui/material_ui.dart';

/// Pasangan warna dasar & ambient glow untuk kartu institusi (100% WCAG AAA dengan teks #0B1218).
final class BrandCardPalette {
  const BrandCardPalette({required this.surface, required this.glow});

  final Color surface;
  final Color glow;
}

/// Token permukaan Dark Obsidian sesuai DESIGN.md §1.2.A.
final class NoeDarkColors {
  const NoeDarkColors({
    required this.bgCanvas,
    required this.bgElevated,
    required this.bgCardSubtle,
    required this.bgDialog,
    required this.bgCodeBlock,
    required this.bgInsetCard,
    required this.bgInteractiveHover,
    required this.navCapsule,
    required this.navIconInactive,
    required this.borderSubtle,
    required this.textPrimary,
    required this.textBodySoft,
    required this.textSecondary,
    required this.textMuted,
    required this.amountTransfer,
    required this.modalBackdrop,
    required this.lockOverlayBg,
    required this.navShadow,
    required this.modalShadow,
    required this.sheetTopShadow,
    required this.heroGlowMint,
    required this.heroGlowBlue,
    required this.cardDecorStrong,
    required this.cardDecorSoft,
    required this.onBrightDivider,
    required this.onBrightActionBg,
    required this.onBrightMutedDot,
    required this.transparent,
  });

  final Color bgCanvas;
  final Color bgElevated;
  final Color bgCardSubtle;
  final Color bgDialog;
  final Color bgCodeBlock;
  final Color bgInsetCard;
  final Color bgInteractiveHover;
  final Color navCapsule;
  final Color navIconInactive;
  final Color borderSubtle;
  final Color textPrimary;
  final Color textBodySoft;
  final Color textSecondary;
  final Color textMuted;
  final Color amountTransfer;
  final Color modalBackdrop;
  final Color lockOverlayBg;
  final Color navShadow;
  final Color modalShadow;
  final Color sheetTopShadow;
  final Color heroGlowMint;
  final Color heroGlowBlue;
  final Color cardDecorStrong;
  final Color cardDecorSoft;
  final Color onBrightDivider;
  final Color onBrightActionBg;
  final Color onBrightMutedDot;
  final Color transparent;
}

/// Token permukaan Bright White Sheet Home sesuai DESIGN.md §1.2.B.
final class NoeLightSheetColors {
  const NoeLightSheetColors({
    required this.bgSurface,
    required this.bgSubtle,
    required this.bgTransferIcon,
    required this.borderSubtle,
    required this.textPrimary,
    required this.textSecondary,
    required this.textMuted,
  });

  final Color bgSurface;
  final Color bgSubtle;
  final Color bgTransferIcon;
  final Color borderSubtle;
  final Color textPrimary;
  final Color textSecondary;
  final Color textMuted;
}

/// Token warna semantik, alert permukaan gelap, dan nominal sesuai DESIGN.md §1.2.D.
final class NoeSemanticColors {
  const NoeSemanticColors({
    required this.statusActiveBg,
    required this.statusActiveText,
    required this.statusPendingBg,
    required this.statusPendingText,
    required this.statusErrorBg,
    required this.statusErrorText,
    required this.statusInfoBg,
    required this.statusInfoText,
    required this.errorSurfaceDark,
    required this.errorBorderDark,
    required this.errorTextDark,
    required this.warningSurfaceDark,
    required this.warningBorderDark,
    required this.warningTextDark,
    required this.netPositiveDark,
    required this.netNegativeDark,
    required this.confirmHighlight,
    required this.badgeCounterBg,
    required this.badgeCounterText,
    required this.amountExpenseLight,
    required this.amountIncomeLight,
    required this.amountTransferLight,
    required this.amountExpenseDark,
    required this.amountIncomeDark,
    required this.amountTransferDark,
  });

  final Color statusActiveBg;
  final Color statusActiveText;
  final Color statusPendingBg;
  final Color statusPendingText;
  final Color statusErrorBg;
  final Color statusErrorText;
  final Color statusInfoBg;
  final Color statusInfoText;
  final Color errorSurfaceDark;
  final Color errorBorderDark;
  final Color errorTextDark;
  final Color warningSurfaceDark;
  final Color warningBorderDark;
  final Color warningTextDark;
  final Color netPositiveDark;
  final Color netNegativeDark;
  final Color confirmHighlight;
  final Color badgeCounterBg;
  final Color badgeCounterText;
  final Color amountExpenseLight;
  final Color amountIncomeLight;
  final Color amountTransferLight;
  final Color amountExpenseDark;
  final Color amountIncomeDark;
  final Color amountTransferDark;
}
