/// Tafel der „Elements of Geocaching“: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const elementsofgeocachingDefinition = ToolDefinition(
  id: 'elementsofgeocaching',
  aliases: [ToolAlias('ElementsOfGeocaching_elementsofgeocaching')],
  titleKey: 'tool.elementsofgeocaching',
  descriptionKey: 'elementsofgeocaching.description',
  category: 'science',
  groups: ['group.periodic_table'],
  body: FormBody([
    FieldSpec(
      'element',
      'elementsofgeocaching.element',
      BoardFieldKind(),
      defaultValue: 'Gm',
    ),
  ]),
  keywords: ['elementsofgeocaching.keywords'],
  licenses: [
    ToolLicenseOfflineArticle(
      author: 'Geocacher Magazine',
      year: 2010,
      title: 'Elements of Geocaching',
    ),
    ToolLicenseOnlineArticle(
      author: 'Geocachen.be',
      title: 'Elements of Geocaching',
      sourceUrl: 'https://web.archive.org/web/20241103163521/https://geocachen.be/geocaching/geocache-puzzels-oplossen/elements-of-geocaching/',
    ),
  ],
);
