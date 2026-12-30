/// Design-Tokens neben dem `ColorScheme` (UI-Spec 02 §1.2, §2.1; THM-7, THM-25).
///
/// Warum zwei Klassen?
/// - `GcwTokens` sind **Farben**, die es im Material-`ColorScheme` nicht gibt
///   (`accentText`, `fieldFill`, `success` …). Sie hängen vom Theme ab (hell/
///   dunkel), darum sind sie eine `ThemeExtension`: Man liest sie mit
///   `GcwTokens.of(context)`, und beim Theme-Wechsel blendet Flutter weich über
///   (`lerp`).
/// - `GcwMetrics` sind **Maße** (Abstände, Radien, Tippziel). Sie sind in hell
///   und dunkel gleich, darum reichen `static const`-Werte.
///
/// Ein Widget schreibt nie `Color(0x…)`, `EdgeInsets.all(13)` oder
/// `TextStyle(fontSize: 15)`, sondern nimmt Tokens. So ändert ein neues Design
/// nur `theme.dart` und diese Datei (U6, Szenario 13).
library;

import 'package:material_ui/material_ui.dart';

/// Farbrollen außerhalb des `ColorScheme` (Felder genau nach THM-7).
@immutable
final class GcwTokens extends ThemeExtension<GcwTokens> {
  const GcwTokens({
    required this.accentSoft,
    required this.accentText,
    required this.hairline,
    required this.fieldFill,
    required this.sheet,
    required this.textSecondary,
    required this.textTertiary,
    required this.scrim,
    required this.success,
    required this.formulaVariable,
  });

  final Color accentSoft; // Hintergrund ausgewählter Elemente
  final Color accentText; // orange Schrift, Fokusring (Kontrast 4,5:1)
  final Color hairline; // dekorative Linien
  final Color fieldFill; // Eingabefelder
  final Color sheet; // Sheets und Dialoge
  final Color textSecondary;
  final Color textTertiary;
  final Color scrim; // Abdunkelung hinter Sheets
  final Color success;
  final Color formulaVariable;

  /// Kurzschreibweise; `!` ist sicher, weil `buildTheme` die Erweiterung immer setzt.
  static GcwTokens of(BuildContext context) =>
      Theme.of(context).extension<GcwTokens>()!;

  @override
  GcwTokens copyWith({Color? accentSoft, Color? accentText, Color? success}) =>
      GcwTokens(
        accentSoft: accentSoft ?? this.accentSoft,
        accentText: accentText ?? this.accentText,
        hairline: hairline,
        fieldFill: fieldFill,
        sheet: sheet,
        textSecondary: textSecondary,
        textTertiary: textTertiary,
        scrim: scrim,
        success: success ?? this.success,
        formulaVariable: formulaVariable,
      );

  /// Weicher Übergang beim Wechsel hell ↔ dunkel.
  @override
  GcwTokens lerp(GcwTokens? other, double t) {
    if (other == null) return this;
    Color mix(Color a, Color b) => Color.lerp(a, b, t)!;
    return GcwTokens(
      accentSoft: mix(accentSoft, other.accentSoft),
      accentText: mix(accentText, other.accentText),
      hairline: mix(hairline, other.hairline),
      fieldFill: mix(fieldFill, other.fieldFill),
      sheet: mix(sheet, other.sheet),
      textSecondary: mix(textSecondary, other.textSecondary),
      textTertiary: mix(textTertiary, other.textTertiary),
      scrim: mix(scrim, other.scrim),
      success: mix(success, other.success),
      formulaVariable: mix(formulaVariable, other.formulaVariable),
    );
  }
}

/// Maße nach UI-Spec 02 §2.1 (THM-25/26). `abstract final`: nur ein Namensraum,
/// keine Instanzen, keine Unterklassen.
abstract final class GcwMetrics {
  static const double space4 = 4, space8 = 8, space12 = 12, space16 = 16;
  static const double space24 = 24, space32 = 32;
  static const double minTap =
      48; // Mindest-Tippziel, skaliert nicht mit Schrift
  static const double gap = 12; // Abstand zwischen Feldern
  static const double pagePadding = 16; // Seitenrand Telefon
  static const double fieldRadius = 12, cardRadius = 16, sheetRadius = 24;
  static const double dialogRadius = 20, dialogMaxWidth = 560;
  static const double hairline = 1, focusWidth = 2;

  /// Mindestbreite eines Koordinaten-Teilfelds (Zahl bzw. Richtung).
  /// `minWidth` statt fester Breite: Das Feld darf mitwachsen (THM-32).
  static const double partMinWidth = 96, partMinWidthText = 120;
}

/// Farben auf der Karte, wie in der alten App. Die Kacheln sind immer hell,
/// darum gelten sie in beiden Themes.
abstract final class GcwMapColors {
  static const Color input = Color(0xFF000000);
  static const Color result = Color(0xFF068C00);
  static const Color line = Color(0xFFF44336);
  static const Color outline = Color(0xFFFFFFFF);
  static const Color text = Color(0xFF26282F);

  /// Eigener Standort und seine Genauigkeit.
  static const Color location = Color(0xFF1565C0);
}

/// Schriftfamilien (THM-42/43). Fallback deckt Unicode-Zeichen ab.
const String kUiFont = 'NotoSans';
const String kMonoFont = 'CourierPrime';
const List<String> kFontFallback = [kUiFont];

/// Textrolle „mono“ (Ergebnisse, Code, Koordinaten; THM-40).
TextStyle monoStyle(BuildContext context) =>
    Theme.of(context).textTheme.bodyMedium!
        .copyWith(fontFamily: kMonoFont, fontFamilyFallback: kFontFallback);
