import 'package:gc_wizard/application/settings/logic/preferences.dart';
import 'package:gc_wizard/application/theme/theme.dart';
import 'package:material_ui/material_ui.dart';
import 'package:prefs/prefs.dart';

const TEXT_SCALE_MIN = 0.8;
const TEXT_SCALE_MAX = 3.0;

enum GCWTextSize {
  small(0.875),
  medium(1.0),
  big(1.25);

  /// Multiplied with the font scale of the system
  final double factor;

  const GCWTextSize(this.factor);

  /// Value for [PREFERENCE_THEME_FONT_SIZE]
  double get fontSize => DEFAULT_FONT_SIZE * factor;

  /// Nearest step for a font size. Older versions stored any size from 10 to 30.
  static GCWTextSize fromFontSize(double fontSize) {
    return values.reduce((a, b) => (b.fontSize - fontSize).abs() <= (a.fontSize - fontSize).abs() ? b : a);
  }
}

GCWTextSize currentTextSize() => GCWTextSize.fromFontSize(Prefs.getDouble(PREFERENCE_THEME_FONT_SIZE));

void setTextSize(GCWTextSize textSize) => Prefs.setDouble(PREFERENCE_THEME_FONT_SIZE, textSize.fontSize);

/// System font scale * factor of the text size, limited to [TEXT_SCALE_MIN]..[TEXT_SCALE_MAX]
TextScaler gcwTextScaler(TextScaler system, GCWTextSize textSize) {
  return _MultipliedTextScaler(system, textSize.factor)
      .clamp(minScaleFactor: TEXT_SCALE_MIN, maxScaleFactor: TEXT_SCALE_MAX);
}

/// Keeps the non-linear font scaling of the system (Android 14+), which TextScaler.linear would drop.
class _MultipliedTextScaler extends TextScaler {
  final TextScaler _parent;
  final double _factor;

  const _MultipliedTextScaler(this._parent, this._factor);

  @override
  double scale(double fontSize) => _parent.scale(fontSize) * _factor;

  @override
  // ignore: deprecated_member_use
  double get textScaleFactor => _parent.textScaleFactor * _factor;

  @override
  bool operator ==(Object other) =>
      other is _MultipliedTextScaler && other._parent == _parent && other._factor == _factor;

  @override
  int get hashCode => Object.hash(_parent, _factor);
}
