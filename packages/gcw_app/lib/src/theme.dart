/// Theme aus der UI-Spezifikation (`02-theme-schrift-sprache.md` §1.1/1.2).
///
/// Warum eine eigene Datei? Die Palette darf **genau einmal** definiert sein
/// (THM-4). Tool- und Widget-Code greift nur über `Theme.of(context)` zu
/// (THM-3); dort gibt es kein `Color(0x…)` und kein `Colors.*`.
///
/// Sprachliche Hinweise:
/// - `const`-Farben sind Compile-Zeit-Werte; `Color(0xAARRGGBB)` enthält Alpha.
/// - `ColorScheme.fromSeed` erzeugt ein vollständiges Schema; `copyWith`
///   überschreibt danach die Rollen mit den verbindlichen Palettenwerten (THM-2).
/// - `CardThemeData`/`InputDecorationTheme` sind **Theme-Daten**, keine Widgets:
///   Sie beschreiben, wie alle Karten/Felder aussehen.
library;

import 'package:material_ui/material_ui.dart';

import 'tokens.dart';

// --- Palette hell (02 §1.1) ---
const _lCanvas = Color(0xFFF5F3ED);
const _lSurface = Color(0xFFFFFFFF);
const _lRaised = Color(0xFFFFFFFF);
const _lSheet = Color(0xFFF1EEE5);
const _lField = Color(0xFFFFFFFF);
const _lHairline = Color(0xFFD9D4C7);
const _lBorderStrong = Color(0xFF85807A);
const _lText = Color(0xFF1E1E24);
const _lText2 = Color(0xFF4A4A55);
const _lText3 = Color(0xFF6B6B76);
const _lAccent = Color(0xFFFF9800);
const _lAccentText = Color(0xFF9A4F00);
const _lOnAccent = Color(0xFF1E1E24);
const _lAccentSoft = Color(0xFFFFE8C7);
const _lError = Color(0xFFC62828);
const _lSuccess = Color(0xFF1B6E3C);
const _lScrim = Color(0x591E1E24);
const _lFormulaVariable = Color(0xFFB35900);

// --- Palette dunkel (02 §1.1) ---
const _dCanvas = Color(0xFF2A2B33);
const _dSurface = Color(0xFF33333D);
const _dRaised = Color(0xFF3D3E49);
const _dSheet = Color(0xFF3D3E49);
const _dField = Color(0xFF26282F);
const _dHairline = Color(0xFF4F505E);
const _dBorderStrong = Color(0xFF7C7E8E);
const _dText = Color(0xFFFFFFFF);
const _dText2 = Color(0xFFC9CBD3);
const _dText3 = Color(0xFFB0B2BE);
const _dAccent = Color(0xFFFFAB40);
const _dAccentText = Color(0xFFFFAB40);
const _dOnAccent = Color(0xFF1F1F26);
const _dAccentSoft = Color(0xFF4A3D2A);
const _dError = Color(0xFFFF8A80);
const _dSuccess = Color(0xFF69F0AE);
const _dScrim = Color(0x8C000000);
const _dFormulaVariable = Color(0xFFFFA726);

/// Textrollen nach UI-Spec 02 §3.2 bei Stufe „mittel“ (THM-39). Die Stufen
/// klein/groß entstehen über den `TextScaler`, nicht über eigene Größen.
TextTheme _textTheme(Color text, Color text2) => TextTheme(
  titleLarge: TextStyle(fontSize: 20, fontWeight: FontWeight.w600, color: text),
  titleMedium: TextStyle(
    fontSize: 17,
    fontWeight: FontWeight.w600,
    color: text,
  ),
  titleSmall: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: text),
  bodyLarge: TextStyle(fontSize: 16, color: text),
  bodyMedium: TextStyle(fontSize: 16, color: text),
  bodySmall: TextStyle(fontSize: 12, color: text2),
  labelLarge: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: text),
  labelMedium: TextStyle(
    fontSize: 13,
    fontWeight: FontWeight.w500,
    color: text,
  ),
  // Ergebniszahl groß und in Festbreite (Rolle „mono“, THM-40).
  headlineSmall: TextStyle(fontSize: 24, fontFamily: kMonoFont, color: text),
);

/// Liefert das Theme für Hell oder Dunkel (THM-1/THM-6).
ThemeData buildTheme(Brightness brightness) {
  final dark = brightness == Brightness.dark;

  final canvas = dark ? _dCanvas : _lCanvas;
  final surface = dark ? _dSurface : _lSurface;
  final raised = dark ? _dRaised : _lRaised;
  final sheet = dark ? _dSheet : _lSheet;
  final field = dark ? _dField : _lField;
  final hairline = dark ? _dHairline : _lHairline;
  final borderStrong = dark ? _dBorderStrong : _lBorderStrong;
  final text = dark ? _dText : _lText;
  final text2 = dark ? _dText2 : _lText2;
  final text3 = dark ? _dText3 : _lText3;
  final accent = dark ? _dAccent : _lAccent;
  final accentText = dark ? _dAccentText : _lAccentText;
  final onAccent = dark ? _dOnAccent : _lOnAccent;
  final accentSoft = dark ? _dAccentSoft : _lAccentSoft;
  final error = dark ? _dError : _lError;
  final tokens = GcwTokens(
    accentSoft: accentSoft,
    accentText: accentText,
    hairline: hairline,
    fieldFill: field,
    sheet: sheet,
    textSecondary: text2,
    textTertiary: text3,
    scrim: dark ? _dScrim : _lScrim,
    success: dark ? _dSuccess : _lSuccess,
    formulaVariable: dark ? _dFormulaVariable : _lFormulaVariable,
  );

  // THM-2: erst Seed, dann jede Rolle überschreiben.
  final scheme = ColorScheme.fromSeed(seedColor: accent, brightness: brightness)
      .copyWith(
        primary: accent,
        onPrimary: onAccent,
        secondary: accentText,
        onSecondary: onAccent,
        surface: surface,
        onSurface: text,
        onSurfaceVariant: text2,
        error: error,
        onError: dark ? _dOnAccent : Colors.white,
        primaryContainer: accentSoft,
        onPrimaryContainer: text,
        surfaceContainerLowest: field,
        surfaceContainerLow: canvas,
        surfaceContainer: surface,
        surfaceContainerHigh: raised,
        surfaceContainerHighest: sheet,
        outline: borderStrong,
        outlineVariant: hairline,
      );

  const radius = BorderRadius.all(Radius.circular(GcwMetrics.cardRadius));
  final fieldRadius = BorderRadius.circular(GcwMetrics.fieldRadius);

  return ThemeData(
    useMaterial3: true,
    brightness: brightness,
    colorScheme: scheme.copyWith(
      inverseSurface: text,
      onInverseSurface: canvas,
    ),
    // THM-43: eine UI-Schrift, Rückfall für Sonderzeichen.
    fontFamily: kUiFont,
    fontFamilyFallback: kFontFallback,
    textTheme: _textTheme(text, text2),
    // THM-8: eigene Farbrollen als ThemeExtension registrieren.
    extensions: [tokens],
    // THM-12: Snackbar dunkel auf hell (bzw. umgekehrt), ohne Schatten.
    snackBarTheme: SnackBarThemeData(
      backgroundColor: text,
      contentTextStyle: TextStyle(color: canvas),
      elevation: 0,
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: sheet,
      modalBarrierColor: tokens.scrim,
      elevation: 0,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(GcwMetrics.sheetRadius),
        ),
      ),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: sheet,
      elevation: 0,
      // Dialogtitel im Titelstil (M3 nähme sonst headlineSmall = Festbreite).
      titleTextStyle: _textTheme(text, text2).titleLarge,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(GcwMetrics.dialogRadius),
      ),
    ),
    // THM-11: Spur aus = Feld + Rahmen, Spur ein = Akzent.
    switchTheme: SwitchThemeData(
      trackColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.selected) ? accent : field,
      ),
      thumbColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.selected) ? onAccent : borderStrong,
      ),
      trackOutlineColor: WidgetStatePropertyAll(borderStrong),
    ),
    scaffoldBackgroundColor: canvas,
    dividerColor: hairline,
    appBarTheme: AppBarTheme(
      backgroundColor: canvas,
      foregroundColor: text,
      elevation: 0,
      scrolledUnderElevation: 0,
      surfaceTintColor: Colors.transparent,
      centerTitle: false,
    ),
    cardTheme: CardThemeData(
      color: surface,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: radius,
        side: BorderSide(color: hairline),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: field,
      border: OutlineInputBorder(
        borderRadius: fieldRadius,
        borderSide: BorderSide(color: borderStrong),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: fieldRadius,
        borderSide: BorderSide(color: borderStrong),
      ),
      // THM-16: Fokusring 2 dp in accent-text (Kontrast), nicht in accent.
      focusedBorder: OutlineInputBorder(
        borderRadius: fieldRadius,
        borderSide: BorderSide(color: accentText, width: GcwMetrics.focusWidth),
      ),
      hintStyle: TextStyle(color: text3),
      // THM-14: Der Akzent selbst ist auf hellem Grund zu blass für Schrift.
      floatingLabelStyle: WidgetStateTextStyle.resolveWith(
        (s) => TextStyle(
          color: s.contains(WidgetState.error)
              ? error
              : s.contains(WidgetState.focused)
              ? accentText
              : text2,
        ),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: accent,
        foregroundColor: onAccent,
        minimumSize: const Size(0, 48),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(foregroundColor: accentText),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: accentText,
        minimumSize: const Size(0, 48),
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: surface,
      indicatorColor: accentSoft,
      surfaceTintColor: Colors.transparent,
    ),
    iconTheme: IconThemeData(color: text2),
    // Der Tintenfunke lädt im Test einen Shader; `InkRipple` ist ruhiger und
    // deterministisch (gleiche Begründung wie im Test-Setup).
    splashFactory: InkRipple.splashFactory,
  );
}
