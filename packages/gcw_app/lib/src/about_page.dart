/// Seite `/about`: „Über GC Wizard“ (NAV-002, ui:APP-171) und die Lizenzen der
/// mitgelieferten Pakete und Schriften (ui:APP-174).
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'about_credits.dart';
import 'app_scope.dart';
import 'l10n.dart';
import 'services.dart';
import 'tokens.dart';

/// Version und Build, wie Flutter sie beim Bauen aus `pubspec.yaml` übernimmt.
/// Ohne Build-Nummer steht nur die Version da.
String versionLabel(String locale, String? name, String? number) => [
  if (name != null && name.isNotEmpty)
    tr(locale, 'about.version').replaceAll('{v}', name),
  if (number != null && number.isNotEmpty)
    tr(locale, 'about.build').replaceAll('{n}', number),
].join(' · ');

/// Meldet die Schriften beim Lizenzverzeichnis an. Flutter sammelt nur die
/// Lizenzen von Paketen.
void registerFontLicenses() => LicenseRegistry.addLicense(() async* {
  for (final (name, folder) in [
    ('Noto Sans', 'NotoSans'),
    ('Courier Prime', 'CourierPrime'),
  ]) {
    yield LicenseEntryWithLineBreaks([
      name,
    ], await rootBundle.loadString('assets/fonts/$folder/OFL.txt'));
  }
});

class AboutPage extends StatefulWidget {
  const AboutPage({super.key, required this.openUrl});

  final UrlOpener openUrl;

  @override
  State<AboutPage> createState() => _AboutPageState();
}

class _AboutPageState extends State<AboutPage> {
  static const _flag = '🏳️‍🌈';

  /// Links in dieser Reihenfolge: Textschlüssel, Adresse, Symbol.
  static const _links = [
    ('about.website', 'https://gcwizard.net/', Icons.public),
    ('about.source', 'https://codeberg.org/GCWizard/GCWizard', Icons.code),
    (
      'about.report',
      'https://codeberg.org/GCWizard/GCWizard/issues',
      Icons.bug_report_outlined,
    ),
    (
      'about.privacy',
      'https://legal.gcwizard.net/privacy_policy.html',
      Icons.privacy_tip_outlined,
    ),
  ];

  Future<void> _open(String locale, String url) async {
    if (await widget.openUrl(Uri.parse(url)) || !mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('${tr(locale, 'license.open_failed')} $url')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final locale = AppScope.of(context).locale;
    final text = Theme.of(context).textTheme;
    final version = versionLabel(locale, appBuildName, appBuildNumber);
    return Scaffold(
      appBar: AppBar(title: Text(tr(locale, 'about.title'))),
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: ListView(
            padding: const EdgeInsets.all(GcwMetrics.space16),
            children: [
              Center(
                child: Image.asset(
                  'assets/logo/logo.png',
                  width: 84,
                  height: 84,
                  excludeFromSemantics: true, // der Name steht darunter
                ),
              ),
              const SizedBox(height: GcwMetrics.space8),
              Semantics(
                header: true,
                child: Text(
                  tr(locale, 'app.title'),
                  textAlign: TextAlign.center,
                  style: text.titleLarge?.copyWith(fontWeight: FontWeight.w700),
                ),
              ),
              if (version.isNotEmpty)
                Text(
                  version,
                  key: const ValueKey('about.version'),
                  textAlign: TextAlign.center,
                  style: text.bodySmall,
                ),
              const SizedBox(height: GcwMetrics.space16),
              Text(
                tr(locale, 'about.description'),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: GcwMetrics.space16),
              Card(
                margin: EdgeInsets.zero,
                clipBehavior: Clip.antiAlias,
                child: Column(
                  children: [
                    for (final (key, url, icon) in _links)
                      ListTile(
                        key: ValueKey(key),
                        leading: Icon(icon),
                        title: Text(tr(locale, key)),
                        subtitle: Text(Uri.parse(url).host),
                        trailing: const Icon(Icons.open_in_new),
                        onTap: () => _open(locale, url),
                      ),
                    ListTile(
                      key: const ValueKey('about.licenses'),
                      leading: const Icon(Icons.description_outlined),
                      title: Text(tr(locale, 'about.licenses')),
                      subtitle: Text(tr(locale, 'about.licenses_hint')),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => showLicensePage(
                        context: context,
                        applicationName: tr(locale, 'app.title'),
                        applicationVersion: version,
                      ),
                    ),
                  ],
                ),
              ),
              const _Credits(title: 'about.team', groups: aboutTeam),
              const SizedBox(height: GcwMetrics.space16),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                spacing: GcwMetrics.space8,
                children: [
                  const ExcludeSemantics(child: Text(_flag)),
                  Flexible(
                    child: Text(
                      tr(locale, 'about.not_for_nazis'),
                      key: const ValueKey('about.not_for_nazis'),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  const ExcludeSemantics(child: Text(_flag)),
                ],
              ),
              const _Credits(title: 'about.credits', groups: aboutCredits),
            ],
          ),
        ),
      ),
    );
  }
}

/// Karte mit Überschrift; je Aufgabe die Namen darunter.
class _Credits extends StatelessWidget {
  const _Credits({required this.title, required this.groups});

  final String title;
  final List<CreditGroup> groups;

  @override
  Widget build(BuildContext context) {
    final locale = AppScope.of(context).locale;
    final text = Theme.of(context).textTheme;
    return Card(
      key: ValueKey(title),
      margin: const EdgeInsets.only(top: GcwMetrics.space16),
      child: Padding(
        padding: const EdgeInsets.all(GcwMetrics.space16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Semantics(
              header: true,
              child: Text(tr(locale, title), style: text.titleMedium),
            ),
            for (final (role, names) in groups) ...[
              const SizedBox(height: GcwMetrics.space12),
              Text(tr(locale, role), style: text.bodySmall),
              Text(names.join(', ')),
            ],
          ],
        ),
      ),
    );
  }
}
