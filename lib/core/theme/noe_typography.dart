import 'package:material_ui/material_ui.dart';

/// Skala tipografi Noe sesuai DESIGN.md §2.1 dengan wajib `tabularFigures()` untuk angka.
final class NoeTypography {
  const NoeTypography._();

  static const String fontFamily = 'Plus Jakarta Sans';
  static const List<String> fallbackFonts = <String>['Inter', 'sans-serif'];
  static const List<FontFeature> tabularFeatures = <FontFeature>[
    FontFeature.tabularFigures(),
  ];

  static TextStyle heroAmount({required Color color}) => TextStyle(
    fontFamily: fontFamily,
    fontFamilyFallback: fallbackFonts,
    fontSize: 32,
    fontWeight: FontWeight.w700,
    height: 1.10,
    letterSpacing: -0.96,
    color: color,
    fontFeatures: tabularFeatures,
  );

  static TextStyle screenTitle({required Color color}) => TextStyle(
    fontFamily: fontFamily,
    fontFamilyFallback: fallbackFonts,
    fontSize: 26,
    fontWeight: FontWeight.w700,
    height: 1.20,
    letterSpacing: -0.52,
    color: color,
  );

  static TextStyle cardAmount({required Color color, double size = 24}) =>
      TextStyle(
        fontFamily: fontFamily,
        fontFamilyFallback: fallbackFonts,
        fontSize: size,
        fontWeight: FontWeight.w800,
        height: 1.20,
        letterSpacing: -0.48,
        color: color,
        fontFeatures: tabularFeatures,
      );

  static TextStyle sectionTitle({required Color color}) => TextStyle(
    fontFamily: fontFamily,
    fontFamilyFallback: fallbackFonts,
    fontSize: 16,
    fontWeight: FontWeight.w700,
    height: 1.30,
    letterSpacing: -0.16,
    color: color,
  );

  static TextStyle listTitle({required Color color, double size = 14}) =>
      TextStyle(
        fontFamily: fontFamily,
        fontFamilyFallback: fallbackFonts,
        fontSize: size,
        fontWeight: FontWeight.w600,
        height: 1.35,
        color: color,
      );

  static TextStyle listAmount({required Color color, double size = 14}) =>
      TextStyle(
        fontFamily: fontFamily,
        fontFamilyFallback: fallbackFonts,
        fontSize: size,
        fontWeight: FontWeight.w700,
        height: 1.35,
        color: color,
        fontFeatures: tabularFeatures,
      );

  static TextStyle body({
    required Color color,
    double size = 13,
    FontWeight weight = FontWeight.w400,
  }) => TextStyle(
    fontFamily: fontFamily,
    fontFamilyFallback: fallbackFonts,
    fontSize: size,
    fontWeight: weight,
    height: 1.50,
    color: color,
  );

  static TextStyle caption({
    required Color color,
    double size = 11,
    FontWeight weight = FontWeight.w500,
    bool tabular = false,
  }) => TextStyle(
    fontFamily: fontFamily,
    fontFamilyFallback: fallbackFonts,
    fontSize: size,
    fontWeight: weight,
    height: 1.40,
    letterSpacing: 0.12,
    color: color,
    fontFeatures: tabular ? tabularFeatures : null,
  );

  static TextStyle mono({required Color color, double size = 11}) => TextStyle(
    fontFamily: 'monospace',
    fontSize: size,
    fontWeight: FontWeight.w500,
    height: 1.45,
    color: color,
    fontFeatures: tabularFeatures,
  );
}
