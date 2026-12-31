/// Tuppers Formel: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const tupperFormulaDefinition = ToolDefinition(
  id: 'tupper_formula',
  aliases: [ToolAlias('TupperFormula_tupper_formula')],
  titleKey: 'tool.tupper_formula',
  descriptionKey: 'tupper_formula.description',
  category: 'images',
  codec: true,
  codecLabels: CodecLabels.picture,
  opensTools: [
    'hex_dump',
    'hiddendata',
    'exif',
    'image_colorcorrections',
    'image_fliprotate',
  ],
  body: FormBody([
    FieldSpec(
      'k',
      'tupper_formula.k',
      TextFieldKind(multiline: true),
      mode: 'decode',
    ),
    FieldSpec(
      'file',
      'tupper_formula.file',
      FileFieldKind(
        extensions: ['jpg', 'jpeg', 'png', 'gif', 'bmp', 'tif', 'tiff', 'webp'],
        mimeTypes: [
          'image/jpeg',
          'image/png',
          'image/gif',
          'image/bmp',
          'image/tiff',
          'image/webp',
        ],
        maxBytes: 26214400,
        optional: true,
      ),
      mode: 'encode',
    ),
    FieldSpec(
      'board',
      'tupper_formula.board',
      BoardFieldKind(),
      mode: 'encode',
    ),
    FieldSpec(
      'width',
      'tupper_formula.width',
      IntegerFieldKind(min: 1, max: 640),
      defaultValue: 106,
    ),
    FieldSpec(
      'height',
      'tupper_formula.height',
      IntegerFieldKind(min: 1, max: 480),
      defaultValue: 17,
    ),
    FieldSpec(
      'colors',
      'tupper_formula.colors',
      IntegerFieldKind(min: 2, max: 24),
      defaultValue: 2,
    ),
  ]),
  keywords: ['tupper_formula.keywords'],
  licenses: [
    ToolLicenseOnlineArticle(
      author: 'en.wikipedia.org and contributors',
      title: "Tupper's self-referential formula",
      sourceUrl: 'https://en.wikipedia.org/w/index.php?title=Tupper%27s_self-referential_formula&oldid=1268384498',
      licenseType: ToolLicenseType.ccBySa4,
    ),
    ToolLicenseOnlineArticle(
      author: 'Jeff Tupper',
      title:
          'Reliable Two-Dimensional Graphing Methods for Mathematical '
          'Formulae with Two Free Variables',
      sourceUrl: 'https://web.archive.org/web/20250122201114/https://www.dgp.toronto.edu/~mooncake/papers/SIGGRAPH2001_Tupper.pdf',
    ),
    ToolLicenseOnlineArticle(
      author: 'Ellen Rudolph',
      title: "Verallgemeinerung von Tupper's self referential formula",
      year: 2021,
      month: 5,
      day: 12,
      publisher: 'Universität Bremen',
      sourceUrl: 'https://web.archive.org/web/20250320184629/https://www.uni-bremen.de/fileadmin/user_upload/fachbereiche/fb3/analysis/feb-tupper-formula.pdf',
      privatePermission: ToolLicensePrivatePermission(
        medium: 'E-Mail',
        author: 'Ellen Rudolph',
        year: 2025,
        month: 4,
        day: 1,
      ),
    ),
  ],
);
