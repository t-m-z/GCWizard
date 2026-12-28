/// `GcwLicenseList`: Quellen und Lizenzen eines Tools (UI-Handbuch 46).
///
/// Eine Karte je Quelle mit Symbol und Name der Art, darunter die Zeilen aus
/// `ToolLicense.fields()`, alles in der Reihenfolge der Definition. Welche
/// Angaben eine Art hat, weiß nur der Kern.
library;

import 'package:gcw_core/gcw_core.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n.dart';
import '../tokens.dart';

class GcwLicenseList extends StatelessWidget {
  const GcwLicenseList(
    this.licenses, {
    super.key,
    required this.locale,
    required this.onOpenUrl,
  });

  final List<ToolLicense> licenses;
  final String locale;
  final void Function(String url) onOpenUrl;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (final license in licenses)
        Card(
          child: Padding(
            padding: const EdgeInsets.all(GcwMetrics.space16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(_icon(license)),
                    const SizedBox(width: GcwMetrics.space12),
                    Expanded(
                      child: Text(
                        tr(locale, license.kindKey),
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ),
                  ],
                ),
                for (final field in license.fields()) _field(context, field),
              ],
            ),
          ),
        ),
    ],
  );

  Widget _field(BuildContext context, LicenseField field) {
    final theme = Theme.of(context);
    final value = field.valueIsKey ? tr(locale, field.value) : field.value;
    final label = Text(
      tr(locale, field.labelKey),
      style: theme.textTheme.bodySmall,
    );
    final linkColor = theme.extension<GcwTokens>()?.accentText;
    final url = field.url;
    if (url == null) {
      return Padding(
        padding: const EdgeInsets.only(top: GcwMetrics.space8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [label, Text(value)],
        ),
      );
    }
    return Semantics(
      link: true,
      child: InkWell(
        key: ValueKey('license.url.$url'),
        onTap: () => onOpenUrl(url),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Padding(
            padding: const EdgeInsets.only(top: GcwMetrics.space8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                label,
                Text(
                  value,
                  style: TextStyle(
                    color: linkColor,
                    decoration: TextDecoration.underline,
                    decorationColor: linkColor,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  static IconData _icon(ToolLicense license) => switch (license) {
    ToolLicenseOfflineBook() || ToolLicenseOnlineBook() => Icons.menu_book,
    ToolLicenseOfflineArticle() => Icons.newspaper,
    ToolLicenseOnlineArticle() => Icons.public,
    ToolLicenseCodeLibrary() || ToolLicensePortedCode() => Icons.code,
    ToolLicenseImage() => Icons.image_outlined,
    ToolLicenseFont() => Icons.font_download_outlined,
    ToolLicenseAPI() => Icons.cloud_outlined,
    ToolLicenseFile() => Icons.insert_drive_file_outlined,
    ToolLicensePrivatePermission() => Icons.handshake_outlined,
  };
}
