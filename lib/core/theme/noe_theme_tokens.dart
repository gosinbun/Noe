import 'package:material_ui/material_ui.dart';
import 'package:noe/core/theme/noe_color_groups.dart';

/// Satu-satunya tempat pendefinisian seluruh warna Noe sesuai DESIGN.md §1.2 & RULES.md §3.2.
/// Widget dilarang menulis `Color(0xFF...)` secara inline di luar file ini.
@immutable
final class NoeThemeTokens extends ThemeExtension<NoeThemeTokens> {
  const NoeThemeTokens({
    required this.dark,
    required this.lightSheet,
    required this.semantic,
    required this.textOnBrightCard,
    required this.brandCards,
    required this.chartPalette,
  });

  final NoeDarkColors dark;
  final NoeLightSheetColors lightSheet;
  final NoeSemanticColors semantic;
  final Color textOnBrightCard;
  final Map<String, BrandCardPalette> brandCards;
  final List<Color> chartPalette;

  static const NoeThemeTokens standard = NoeThemeTokens(
    dark: NoeDarkColors(
      bgCanvas: Color(0xFF121417),
      bgElevated: Color(0xFF1C2026),
      bgCardSubtle: Color(0xFF232830),
      bgDialog: Color(0xFF171A20),
      bgCodeBlock: Color(0xFF0E1014),
      bgInsetCard: Color(0xFF14171C),
      bgInteractiveHover: Color(0xFF2E3540),
      navCapsule: Color(0xFF191C20),
      navIconInactive: Color(0xFF8F96A3),
      borderSubtle: Color(0x14FFFFFF),
      textPrimary: Color(0xFFFFFFFF),
      textBodySoft: Color(0xFFD5DAE2),
      textSecondary: Color(0xFFA1A8B3),
      textMuted: Color(0xFF767E8A),
      amountTransfer: Color(0xFFC7CDD8),
      modalBackdrop: Color(0xB806080C),
      lockOverlayBg: Color(0xF20D0F12),
      navShadow: Color(0x6B000000),
      modalShadow: Color(0x73000000),
      sheetTopShadow: Color(0x38000000),
      heroGlowMint: Color(0x292DF0B5),
      heroGlowBlue: Color(0x2438B6FF),
      cardDecorStrong: Color(0x38FFFFFF),
      cardDecorSoft: Color(0x24FFFFFF),
      onBrightDivider: Color(0x1A000000),
      onBrightActionBg: Color(0x1F000000),
      onBrightMutedDot: Color(0x66000000),
      transparent: Color(0x00000000),
    ),
    lightSheet: NoeLightSheetColors(
      bgSurface: Color(0xFFFFFFFF),
      bgSubtle: Color(0xFFF4F6F8),
      bgTransferIcon: Color(0xFFEEF2F6),
      borderSubtle: Color(0xFFE8ECF0),
      textPrimary: Color(0xFF141618),
      textSecondary: Color(0xFF525866),
      textMuted: Color(0xFF6B7280),
    ),
    semantic: NoeSemanticColors(
      statusActiveBg: Color(0xFFDCFCE7),
      statusActiveText: Color(0xFF166534),
      statusPendingBg: Color(0xFFFEF3C7),
      statusPendingText: Color(0xFF92400E),
      statusErrorBg: Color(0xFFFEE2E2),
      statusErrorText: Color(0xFF991B1B),
      statusInfoBg: Color(0xFFE0F2FE),
      statusInfoText: Color(0xFF075985),
      errorSurfaceDark: Color(0xFF3B1219),
      errorBorderDark: Color(0x4DF87171),
      errorTextDark: Color(0xFFFECDD3),
      warningSurfaceDark: Color(0x26FBBF24),
      warningBorderDark: Color(0x4DFCD34D),
      warningTextDark: Color(0xFFFEF3C7),
      netPositiveDark: Color(0xFF2DF0B5),
      netNegativeDark: Color(0xFFFCA5A5),
      confirmHighlight: Color(0xFFFDE047),
      badgeCounterBg: Color(0xFFEF4444),
      badgeCounterText: Color(0xFFFFFFFF),
      amountExpenseLight: Color(0xFF141618),
      amountIncomeLight: Color(0xFF141618),
      amountTransferLight: Color(0xFF525866),
      amountExpenseDark: Color(0xFFFFFFFF),
      amountIncomeDark: Color(0xFFFFFFFF),
      amountTransferDark: Color(0xFFC7CDD8),
    ),
    textOnBrightCard: Color(0xFF0B1218),
    brandCards: <String, BrandCardPalette>{
      '#FDE047': BrandCardPalette(
        surface: Color(0xFFFDE047),
        glow: Color(0x47FDE047),
      ),
      '#2DF0B5': BrandCardPalette(
        surface: Color(0xFF2DF0B5),
        glow: Color(0x422DF0B5),
      ),
      '#38B6FF': BrandCardPalette(
        surface: Color(0xFF38B6FF),
        glow: Color(0x4738B6FF),
      ),
      '#C09BFF': BrandCardPalette(
        surface: Color(0xFFC09BFF),
        glow: Color(0x42C09BFF),
      ),
      '#FFA94D': BrandCardPalette(
        surface: Color(0xFFFFA94D),
        glow: Color(0x42FFA94D),
      ),
      '#FCD34D': BrandCardPalette(
        surface: Color(0xFFFCD34D),
        glow: Color(0x42FCD34D),
      ),
      '#60C5FF': BrandCardPalette(
        surface: Color(0xFF60C5FF),
        glow: Color(0x4260C5FF),
      ),
      '#3EE4D4': BrandCardPalette(
        surface: Color(0xFF3EE4D4),
        glow: Color(0x423EE4D4),
      ),
      '#FF9E7D': BrandCardPalette(
        surface: Color(0xFFFF9E7D),
        glow: Color(0x42FF9E7D),
      ),
      '#5CE1FF': BrandCardPalette(
        surface: Color(0xFF5CE1FF),
        glow: Color(0x425CE1FF),
      ),
      '#E2E8F0': BrandCardPalette(
        surface: Color(0xFFE2E8F0),
        glow: Color(0x29E2E8F0),
      ),
    },
    chartPalette: <Color>[
      Color(0xFFFDE047),
      Color(0xFF2DF0B5),
      Color(0xFF38B6FF),
      Color(0xFFFFA94D),
      Color(0xFFC09BFF),
      Color(0xFF94A3B8),
    ],
  );

  BrandCardPalette brandForHex(String hex) {
    final normalized = hex.trim().toUpperCase();
    return brandCards[normalized] ??
        brandCards['#E2E8F0'] ??
        BrandCardPalette(surface: lightSheet.bgSurface, glow: dark.navShadow);
  }

  Color categoryColorForHex(String hex) {
    final normalized = hex.trim().toUpperCase();
    final brand = brandCards[normalized];
    if (brand != null) return brand.surface;
    return switch (normalized) {
      '#94A3B8' => chartPalette[5],
      _ => chartPalette[2],
    };
  }

  List<BoxShadow> get floatingNavShadows => <BoxShadow>[
    BoxShadow(
      color: dark.navShadow,
      blurRadius: 32,
      offset: const Offset(0, 12),
    ),
  ];

  List<BoxShadow> cardAmbientShadows(Color glowColor) => <BoxShadow>[
    BoxShadow(
      color: glowColor,
      blurRadius: 28,
      spreadRadius: -6,
      offset: const Offset(0, 14),
    ),
  ];

  List<BoxShadow> get modalShadows => <BoxShadow>[
    BoxShadow(
      color: dark.modalShadow,
      blurRadius: 48,
      offset: const Offset(0, 20),
    ),
  ];

  @override
  NoeThemeTokens copyWith() => this;

  @override
  NoeThemeTokens lerp(ThemeExtension<NoeThemeTokens>? other, double t) => this;
}

extension NoeTokensContextX on BuildContext {
  NoeThemeTokens get noeTokens =>
      Theme.of(this).extension<NoeThemeTokens>() ?? NoeThemeTokens.standard;
}
