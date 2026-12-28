/// Willkommensseite beim ersten Start (UIX-APP-005, UIX-SCR-001, ui:APP-23–32).
///
/// Eine eigene Adresse außerhalb des Rahmens, kein Dialog. „Los geht's“ ist der
/// einzige Ausgang; auch die Zurück-Taste schließt die Seite nicht.
library;

import 'package:material_ui/material_ui.dart';

import 'app_scope.dart';
import 'l10n.dart';
import 'profile.dart';
import 'tokens.dart';

class WelcomePage extends StatefulWidget {
  const WelcomePage({super.key, required this.profile, required this.onDone});

  final ProfileStore profile;

  /// Profil ist gesetzt: zur Startseite.
  final VoidCallback onDone;

  @override
  State<WelcomePage> createState() => _WelcomePageState();
}

class _WelcomePageState extends State<WelcomePage> {
  /// Eigene Wahl auf dieser Seite; bis dahin gilt das gespeicherte Profil.
  Profile? _picked;
  Profile get _choice => _picked ?? widget.profile.profile;
  bool _neverAgain = false;

  @override
  void initState() {
    super.initState();
    // Über einen Link auf `/welcome` kann der Speicher noch ungelesen sein.
    widget.profile.ready.then((_) {
      if (mounted) setState(() {});
    });
  }

  Future<void> _start() async {
    await widget.profile.setProfile(_choice);
    await widget.profile.dismissWelcome(forever: _neverAgain);
    if (mounted) widget.onDone();
  }

  @override
  Widget build(BuildContext context) {
    final scope = AppScope.of(context);
    final locale = scope.locale;
    final text = Theme.of(context).textTheme;
    final secondary = GcwTokens.of(context).textSecondary;

    Widget card(Profile value) => _ProfileCard(
      key: ValueKey('welcome.${value.name}'),
      title: tr(locale, 'profile.${value.name}'),
      hint: tr(locale, 'profile.${value.name}_hint'),
      selected: _choice == value,
      onTap: () => setState(() => _picked = value),
    );

    return PopScope(
      canPop: false,
      child: Scaffold(
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(GcwMetrics.space24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 480),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: GcwMetrics.space16,
                  children: [
                    Center(
                      child: Image.asset(
                        'assets/logo/logo.png',
                        width: 84,
                        height: 84,
                        excludeFromSemantics: true, // nur Schmuck
                      ),
                    ),
                    Semantics(
                      header: true,
                      child: Text(
                        tr(locale, 'welcome.title'),
                        textAlign: TextAlign.center,
                        style: text.titleLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    Text(
                      tr(locale, 'welcome.subtitle'),
                      textAlign: TextAlign.center,
                      style: text.bodyLarge?.copyWith(color: secondary),
                    ),
                    Center(
                      child: SegmentedButton<String>(
                        key: const ValueKey('welcome.language'),
                        segments: const [
                          ButtonSegment(value: 'en', label: Text('English')),
                          ButtonSegment(value: 'de', label: Text('Deutsch')),
                        ],
                        selected: {locale},
                        onSelectionChanged: (v) =>
                            scope.onLocaleChanged(v.first),
                      ),
                    ),
                    card(Profile.newcomer),
                    card(Profile.expert),
                    SwitchListTile(
                      key: const ValueKey('welcome.never_again'),
                      contentPadding: EdgeInsets.zero,
                      title: Text(tr(locale, 'welcome.never_again')),
                      subtitle: Text(tr(locale, 'welcome.never_again_hint')),
                      value: _neverAgain,
                      onChanged: (v) => setState(() => _neverAgain = v),
                    ),
                    FilledButton(
                      key: const ValueKey('welcome.start'),
                      onPressed: _start,
                      child: Text(tr(locale, 'welcome.start')),
                    ),
                    Text(
                      tr(locale, 'welcome.privacy'),
                      textAlign: TextAlign.center,
                      style: text.bodySmall?.copyWith(color: secondary),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Eine der beiden Karten. Häkchen und dicker Rahmen zeigen die Wahl, nicht nur
/// die Farbe (UI-Spec: Farbe allein trägt keinen Zustand).
class _ProfileCard extends StatelessWidget {
  const _ProfileCard({
    super.key,
    required this.title,
    required this.hint,
    required this.selected,
    required this.onTap,
  });

  final String title;
  final String hint;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tokens = GcwTokens.of(context);
    return Semantics(
      container: true,
      inMutuallyExclusiveGroup: true,
      checked: selected,
      child: Card(
        margin: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
        color: selected ? tokens.accentSoft : null,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(GcwMetrics.cardRadius),
          side: BorderSide(
            color: selected ? tokens.accentText : theme.colorScheme.outline,
            width: selected ? 2 : 1,
          ),
        ),
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(GcwMetrics.space16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: GcwMetrics.space4,
                    children: [
                      Text(
                        title,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(hint, style: theme.textTheme.bodyMedium),
                    ],
                  ),
                ),
                // Platz immer belegen, damit der Text beim Wählen nicht springt.
                Visibility.maintain(
                  visible: selected,
                  child: const Icon(Icons.check),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
