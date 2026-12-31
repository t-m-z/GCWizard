/// Beatnik: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const beatnikDefinition = ToolDefinition(
  id: 'beatnik',
  aliases: [ToolAlias('Beatnik_beatnik')],
  titleKey: 'tool.beatnik',
  descriptionKey: 'beatnik.description',
  exampleKey: 'beatnik.example',
  category: 'crypto',
  codec: true,
  codecLabels: CodecLabels.program,
  body: FormBody([
    FieldSpec('input', 'program.input', TextFieldKind(multiline: true)),
    FieldSpec(
      'version',
      'beatnik.version',
      ChoiceFieldKind([
        Choice('en', 'scrabble.version_en'),
        Choice('en_super', 'scrabble.version_en_super'),
        Choice('de', 'scrabble.version_de'),
        Choice('de_gender', 'scrabble.version_de_gender'),
        Choice('de_1955', 'scrabble.version_de_1955'),
        Choice('de_1955_1987', 'scrabble.version_de_1955_1987'),
        Choice('de_north_america', 'scrabble.version_de_north_america'),
        Choice('nl', 'scrabble.version_nl'),
        Choice('fr', 'scrabble.version_fr'),
        Choice('es', 'scrabble.version_es'),
        Choice('es_north_america', 'scrabble.version_es_north_america'),
        Choice('it', 'scrabble.version_it'),
        Choice('cs', 'scrabble.version_cs'),
        Choice('sk', 'scrabble.version_sk'),
        Choice('sk_until_2013', 'scrabble.version_sk_until_2013'),
        Choice('ga', 'scrabble.version_ga'),
        Choice('pl', 'scrabble.version_pl'),
        Choice('pl_until_2000', 'scrabble.version_pl_until_2000'),
        Choice('pt', 'scrabble.version_pt'),
        Choice('fi', 'scrabble.version_fi'),
        Choice('sv', 'scrabble.version_sv'),
        Choice('klingon', 'scrabble.version_klingon'),
      ]),
      defaultValue: 'en',
      mode: 'decode',
    ),
    FieldSpec(
      'program_input',
      'program.program_input',
      TextFieldKind(multiline: true),
      defaultValue: '',
      mode: 'decode',
    ),
    FieldSpec(
      'seed',
      'seed.label',
      SeedFieldKind(),
      defaultValue: 1,
      mode: 'encode',
    ),
    FieldSpec(
      'steps',
      'program.show_steps',
      FlagFieldKind(),
      defaultValue: false,
      mode: 'decode',
    ),
  ]),
  keywords: ['program.keywords', 'beatnik.keywords'],
  licenses: [
    ToolLicenseOnlineArticle(
      author: 'Cliff L. Biffle',
      title: 'Beatnik',
      sourceUrl: 'https://web.archive.org/web/20240616184504/https://cliffle.com/esoterica/beatnik/',
    ),
    ToolLicensePortedCode(
      author: 'Hendrik Van Belleghem',
      title: 'Acme-Beatnik-0.02',
      sourceUrl: 'https://web.archive.org/web/20240722064615/https://metacpan.org/release/BEATNIK/Acme-Beatnik-0.02/source',
      licenseType: ToolLicenseType.artistic,
    ),
  ],
);
