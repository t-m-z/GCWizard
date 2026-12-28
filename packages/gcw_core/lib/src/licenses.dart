/// Quellen- und Lizenzangaben eines Tools (TOOL-017, UIX-SCR-005).
///
/// Die Angaben stehen in `ToolDefinition.licenses`, bei Symboltabellen in
/// `licenses.dart` im Tabellen-Ordner. Namen, Titel und Adressen sind Daten im
/// Code, keine ARB-Texte. Die App kennt die einzelnen Arten nicht: Sie zeigt
/// [ToolLicense.kindKey] und die Zeilen aus [ToolLicense.fields].
library;

/// Lizenz einer Quelle. [label] ist ein Eigenname, bei [isKey] ein Textschlüssel.
/// Hat der Autor die Nutzung persönlich erlaubt, steht stattdessen eine
/// [ToolLicensePrivatePermission] an der Quelle.
enum ToolLicenseType {
  freeToUse('license.type_free_to_use', isKey: true),
  charityware('Charityware'),
  personalUse('license.type_personal_use', isKey: true),
  artistic('Artistic License'),
  apache2('Apache 2.0 License'),
  bsd('BSD License'),
  bsd2('BSD-2-Clause'),
  bsd3('BSD-3-Clause'),
  ccBy('Creative Commons CC BY'),
  ccBy4('Creative Commons CC BY 4.0'),
  ccBy3Us('Creative Commons CC BY 3.0 US'),
  ccByNcSa4('Creative Commons CC BY-NC-SA 4.0'),
  ccByNcSa3('Creative Commons CC BY-NC-SA 3.0'),
  ccBySa4('Creative Commons CC BY-SA 4.0'),
  ccBySa3('Creative Commons CC BY-SA 3.0'),
  ccBySa2('Creative Commons CC BY-SA 2.0'),
  ccBySa('Creative Commons CC BY-SA'),
  ccNc3('Creative Commons CC NC 3.0'),
  ccNc25('Creative Commons CC NC 2.5'),
  ccByNcNd4('Creative Commons CC BY-NC-ND 4.0'),
  ccByNcNd3('Creative Commons CC BY-NC-ND 3.0'),
  ccByNcNd2('Creative Commons CC BY-NC-ND 2.0'),
  cc0('Creative Commons CC0 1.0'),
  mit('MIT License'),
  mpl2('Mozilla Public License Version 2.0'),
  gpl2('GNU GPL v2.0 License'),
  gpl3('GNU GPL v3.0 License'),
  githubDefault('Github Default License'),
  gfdl('GNU Free Documentation License'),
  publicDomain('Public Domain'),
  nonCommercial('license.type_non_commercial', isKey: true),
  reproductionNeeded('license.type_reproduction_needed', isKey: true),
  ofl11('SIL Open Font License Version 1.1');

  const ToolLicenseType(this.label, {this.isKey = false});

  final String label;
  final bool isKey;
}

/// Was mit der Quelle gemacht wurde: genau übernommen oder selbst nachgebaut.
enum ToolLicenseUseType {
  copy('license.use_copy'),
  reproduction('license.use_reproduction');

  const ToolLicenseUseType(this.textKey);

  final String textKey;
}

/// Eine Zeile einer Quellenangabe.
final class LicenseField {
  const LicenseField(
    this.labelKey,
    this.value, {
    this.url,
    this.valueIsKey = false,
  });

  final String labelKey;
  final String value;

  /// Textschlüssel statt fertigem Text in [value].
  final bool valueIsKey;
  final String? url;
}

/// Eine Quelle. `sealed`: Es gibt genau die elf Arten in dieser Datei.
sealed class ToolLicense {
  const ToolLicense();

  /// Textschlüssel der Art, z. B. „Externe Schriftart“.
  String get kindKey;

  /// Die vorhandenen Angaben in Anzeigereihenfolge.
  List<LicenseField> fields();
}

/// Persönlich erteilte Erlaubnis, als Zusatz einer Quelle oder allein.
/// Unbekanntes bleibt weg.
final class ToolLicensePrivatePermission extends ToolLicense {
  const ToolLicensePrivatePermission({
    this.medium,
    this.author,
    this.year,
    this.month,
    this.day,
  });

  /// Weg der Erlaubnis, z. B. `E-Mail`.
  final String? medium;
  final String? author;
  final int? year;
  final int? month;
  final int? day;

  @override
  String get kindKey => 'license.kind_private_permission';

  @override
  List<LicenseField> fields() {
    final details = [?medium, ?author, ?_date(year, month, day)].join(', ');
    return [
      if (details.isEmpty)
        const LicenseField(
          'license.permission',
          'license.permission_granted',
          valueIsKey: true,
        )
      else
        LicenseField('license.permission', details),
    ];
  }
}

/// Gemeinsame Angaben aller Quellen mit Autor und Titel. Welche davon es bei
/// einer Art gibt und welche Pflicht sind, legt ihr Konstruktor fest.
sealed class ToolLicenseSource extends ToolLicense {
  const ToolLicenseSource({
    required this.author,
    required this.title,
    this.version,
    this.sourceUrl,
    this.year,
    this.month,
    this.day,
    this.isbn,
    this.publisher,
    this.privatePermission,
    this.licenseType,
    this.licenseUrl,
    this.useType,
    this.customComment,
  });

  /// Autoren oder Organisation. Ist eine Pflichtangabe nicht bekannt, bleibt
  /// sie leer (`''`) und fehlt in [fields].
  final String author;
  final String title;
  final String? version;

  /// Am besten ein Archivstand oder eine feste Version der Seite.
  final String? sourceUrl;
  final int? year;
  final int? month;
  final int? day;
  final String? isbn;
  final String? publisher;
  final ToolLicensePrivatePermission? privatePermission;
  final ToolLicenseType? licenseType;
  final String? licenseUrl;
  final ToolLicenseUseType? useType;

  /// Freie Ergänzung, z. B. Seitenzahl oder Hinweis zur Lizenz.
  final String? customComment;

  @override
  List<LicenseField> fields() => [
    if (author.isNotEmpty) LicenseField('license.author', author),
    if (title.isNotEmpty)
      ..._linked(
        'license.title',
        version == null ? title : '$title ($version)',
        sourceUrl,
      ),
    if (_date(year, month, day) case final date?)
      LicenseField('license.date', date),
    if (isbn case final isbn?) LicenseField('license.isbn', isbn),
    if (publisher case final publisher?)
      LicenseField('license.publisher', publisher),
    ...?privatePermission?.fields(),
    if (licenseType case final type?)
      ..._linked(
        'license.license',
        type.label,
        licenseUrl,
        valueIsKey: type.isKey,
      ),
    if (useType case final use?)
      LicenseField('license.use', use.textKey, valueIsKey: true),
    if (customComment case final comment?)
      LicenseField('license.comment', comment),
  ];
}

/// Buch, nicht online verfügbar.
final class ToolLicenseOfflineBook extends ToolLicenseSource {
  const ToolLicenseOfflineBook({
    required super.author,
    required super.title,
    super.customComment,
    super.privatePermission,
    super.year,
    super.month,
    super.day,
    super.publisher,
    super.isbn,
  });

  @override
  String get kindKey => 'license.kind_offline_book';
}

/// Buch, online verfügbar.
final class ToolLicenseOnlineBook extends ToolLicenseSource {
  const ToolLicenseOnlineBook({
    required super.author,
    required super.title,
    required String super.sourceUrl,
    super.customComment,
    super.privatePermission,
    super.year,
    super.month,
    super.day,
    super.publisher,
    super.isbn,
    super.licenseType,
    super.licenseUrl,
  });

  @override
  String get kindKey => 'license.kind_online_book';
}

/// Artikel aus Zeitung oder Zeitschrift.
final class ToolLicenseOfflineArticle extends ToolLicenseSource {
  const ToolLicenseOfflineArticle({
    required super.author,
    required super.title,
    super.customComment,
    super.privatePermission,
    super.year,
    super.month,
    super.day,
    super.publisher,
  });

  @override
  String get kindKey => 'license.kind_offline_article';
}

/// Webseite, z. B. Wikipedia oder ein Blog.
final class ToolLicenseOnlineArticle extends ToolLicenseSource {
  const ToolLicenseOnlineArticle({
    required super.author,
    required super.title,
    required String super.sourceUrl,
    super.customComment,
    super.privatePermission,
    super.year,
    super.month,
    super.day,
    super.publisher,
    super.licenseType,
    super.licenseUrl,
  });

  @override
  String get kindKey => 'license.kind_online_article';
}

/// Direkt genutzte Bibliothek, meist aus `pubspec.yaml`.
final class ToolLicenseCodeLibrary extends ToolLicenseSource {
  const ToolLicenseCodeLibrary({
    required super.author,
    required super.title,
    required String super.sourceUrl,
    super.customComment,
    super.privatePermission,
    super.version,
    super.year,
    super.month,
    super.day,
    super.licenseType,
    super.licenseUrl,
  });

  @override
  String get kindKey => 'license.kind_code_library';
}

/// Aus fremdem Code übertragene Logik. Die Quelle kann ohne Adresse sein.
final class ToolLicensePortedCode extends ToolLicenseSource {
  const ToolLicensePortedCode({
    required super.author,
    required super.title,
    super.sourceUrl,
    super.customComment,
    super.privatePermission,
    super.version,
    super.year,
    super.month,
    super.day,
    super.licenseType,
    super.licenseUrl,
  });

  @override
  String get kindKey => 'license.kind_ported_code';
}

/// Bild aus fremder Quelle. Aus Schriften erzeugte Bilder: [ToolLicenseFont].
final class ToolLicenseImage extends ToolLicenseSource {
  const ToolLicenseImage({
    required super.author,
    required super.title,
    required String super.sourceUrl,
    super.customComment,
    super.privatePermission,
    super.version,
    super.year,
    super.month,
    super.day,
    super.licenseType,
    super.licenseUrl,
    super.useType,
  });

  @override
  String get kindKey => 'license.kind_image';
}

/// Schriftart, direkt genutzt oder Vorlage der Bilder einer Symboltabelle.
final class ToolLicenseFont extends ToolLicenseSource {
  const ToolLicenseFont({
    required super.author,
    required super.title,
    required String super.sourceUrl,
    super.customComment,
    super.privatePermission,
    super.version,
    super.year,
    super.month,
    super.day,
    super.licenseType,
    super.licenseUrl,
  });

  @override
  String get kindKey => 'license.kind_font';
}

/// Öffentliche Schnittstelle, die das Tool abfragt.
final class ToolLicenseAPI extends ToolLicenseSource {
  const ToolLicenseAPI({
    required super.author,
    required super.title,
    required String super.sourceUrl,
    super.customComment,
    super.privatePermission,
    super.version,
    super.year,
    super.month,
    super.day,
    super.licenseType,
    super.licenseUrl,
  });

  @override
  String get kindKey => 'license.kind_api';
}

/// Jede andere Datei aus fremder Quelle.
final class ToolLicenseFile extends ToolLicenseSource {
  const ToolLicenseFile({
    required super.author,
    required super.title,
    required String super.sourceUrl,
    super.customComment,
    super.privatePermission,
    super.version,
    super.year,
    super.month,
    super.day,
    super.licenseType,
    super.licenseUrl,
    super.useType,
  });

  @override
  String get kindKey => 'license.kind_file';
}

/// `2006`, `2006-04` oder `2006-04-21`; ohne Jahr `null`.
String? _date(int? year, int? month, int? day) {
  if (year == null) return null;
  String two(int n) => n.toString().padLeft(2, '0');
  return [
    '$year',
    if (month != null) two(month),
    if (month != null && day != null) two(day),
  ].join('-');
}

/// Bei einem Archivstand (`https://web.archive.org/web/<Zeit>/<Adresse>`) zeigt
/// die Zeile auf die eigentliche Seite, eine zweite auf den Archivstand.
List<LicenseField> _linked(
  String labelKey,
  String value,
  String? url, {
  bool valueIsKey = false,
}) {
  if (url != null && url.isEmpty) url = null;
  final original = url == null
      ? null
      : RegExp(r'^https?://web\.archive\.org/web/[^/]+/(https?:.+)$')
            .firstMatch(url)
            ?.group(1);
  return [
    LicenseField(labelKey, value, url: original ?? url, valueIsKey: valueIsKey),
    if (original != null)
      LicenseField('license.archived', 'Web Archive', url: url),
  ];
}
