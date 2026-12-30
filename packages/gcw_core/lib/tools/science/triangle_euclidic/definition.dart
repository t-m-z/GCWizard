/// Dreiecksgeometrie in der Ebene: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const triangleEuclidicDefinition = ToolDefinition(
  id: 'triangle_euclidic',
  aliases: [ToolAlias('EuclidicTriangle_triangle_euclidic')],
  titleKey: 'tool.triangle_euclidic',
  category: 'science',
  body: FormBody([
    FieldSpec(
      'given',
      'triangle_euclidic.given',
      ChoiceFieldKind([
        Choice('sides_angles', 'triangle_euclidic.given_sides_angles'),
        Choice('points', 'triangle_euclidic.given_points'),
      ]),
      defaultValue: 'sides_angles',
    ),
    FieldSpec(
      'side_a',
      'triangle_euclidic.side_a',
      TextFieldKind(),
      defaultValue: '3',
    ),
    FieldSpec(
      'side_b',
      'triangle_euclidic.side_b',
      TextFieldKind(),
      defaultValue: '4',
    ),
    FieldSpec(
      'side_c',
      'triangle_euclidic.side_c',
      TextFieldKind(),
      defaultValue: '5',
    ),
    FieldSpec(
      'alpha',
      'triangle_euclidic.alpha',
      TextFieldKind(),
      defaultValue: '',
    ),
    FieldSpec(
      'beta',
      'triangle_euclidic.beta',
      TextFieldKind(),
      defaultValue: '',
    ),
    FieldSpec(
      'gamma',
      'triangle_euclidic.gamma',
      TextFieldKind(),
      defaultValue: '',
    ),
    FieldSpec(
      'point_a',
      'triangle_euclidic.point_a',
      TextFieldKind(),
      defaultValue: '',
    ),
    FieldSpec(
      'point_b',
      'triangle_euclidic.point_b',
      TextFieldKind(),
      defaultValue: '',
    ),
    FieldSpec(
      'point_c',
      'triangle_euclidic.point_c',
      TextFieldKind(),
      defaultValue: '',
    ),
  ]),
  keywords: ['triangle_euclidic.keywords'],
  licenses: [
    ToolLicenseOnlineArticle(
      author: 'Clark Kimberling',
      title: 'Encyclopedia of Triangle Centers',
      sourceUrl: 'https://faculty.evansville.edu/ck6/encyclopedia/ETC.html',
    ),
    ToolLicenseOnlineArticle(
      author: 'Arndt Brünner',
      title: 'Dreiecksberechnung',
      sourceUrl:
          'https://www.arndt-bruenner.de/mathe/scripts/Dreiecksberechnung.htm',
    ),
  ],
);
