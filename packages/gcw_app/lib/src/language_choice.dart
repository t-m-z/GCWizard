/// Sprachwahl für Einstellungen, Willkommensseite und Menü. Die Sprachen kommen
/// aus den Dateien `app_<sprache>.arb` (L10N-010, L10N-020).
library;

import 'package:gcw_core/gcw_core.dart';
import 'package:material_ui/material_ui.dart';

import 'app_scope.dart';
import 'l10n.dart';
import 'ui_kit/gcw_choice.dart';

/// Steht für „wie im System“.
const _system = '';

/// Eigenbezeichnung; bei unvollständigen Sprachen mit dem übersetzten Anteil.
String languageLabel(String locale) {
  final (:name, :percent) = languages[locale]!;
  return percent == 100 ? name : '$name ($percent %)';
}

class LanguageChoice extends StatelessWidget {
  const LanguageChoice({super.key});

  @override
  Widget build(BuildContext context) {
    final scope = AppScope.of(context);
    return GcwChoice<String>(
      label: tr(scope.locale, 'settings.language'),
      options: [
        (_system, tr(scope.locale, 'settings.language_system')),
        for (final locale in languages.keys) (locale, languageLabel(locale)),
      ],
      value: scope.localeChoice ?? _system,
      onChanged: (value) =>
          scope.onLocaleChanged(value == _system ? null : value),
    );
  }
}

/// Dieselbe Wahl als Dialog, aus dem Menü.
Future<void> showLanguageDialog(BuildContext context) => showDialog<void>(
  context: context,
  builder: (context) => AlertDialog(
    content: const SizedBox(width: 320, child: LanguageChoice()),
    actions: [
      TextButton(
        onPressed: () => Navigator.of(context).pop(),
        child: Text(tr(AppScope.of(context).locale, 'close')),
      ),
    ],
  ),
);
