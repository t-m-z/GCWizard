/// Dreiecksgeometrie in der Ebene: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const triangleEuclidicDefinition = ToolDefinition(
  id: 'triangle_euclidic',
  aliases: [ToolAlias('EuclidicTriangle_triangle_euclidic')],
  titleKey: 'tool.triangle_euclidic',
  descriptionKey: 'triangle_euclidic.description',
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
      when: ShowWhen('given', {'sides_angles'}),
    ),
    FieldSpec(
      'side_b',
      'triangle_euclidic.side_b',
      TextFieldKind(),
      defaultValue: '4',
      when: ShowWhen('given', {'sides_angles'}),
    ),
    FieldSpec(
      'side_c',
      'triangle_euclidic.side_c',
      TextFieldKind(),
      defaultValue: '5',
      when: ShowWhen('given', {'sides_angles'}),
    ),
    FieldSpec(
      'alpha',
      'triangle_euclidic.alpha',
      TextFieldKind(),
      defaultValue: '',
      when: ShowWhen('given', {'sides_angles'}),
    ),
    FieldSpec(
      'beta',
      'triangle_euclidic.beta',
      TextFieldKind(),
      defaultValue: '',
      when: ShowWhen('given', {'sides_angles'}),
    ),
    FieldSpec(
      'gamma',
      'triangle_euclidic.gamma',
      TextFieldKind(),
      defaultValue: '',
      when: ShowWhen('given', {'sides_angles'}),
    ),
    FieldSpec(
      'point_a',
      'triangle_euclidic.point_a',
      TextFieldKind(),
      defaultValue: '',
      when: ShowWhen('given', {'points'}),
    ),
    FieldSpec(
      'point_b',
      'triangle_euclidic.point_b',
      TextFieldKind(),
      defaultValue: '',
      when: ShowWhen('given', {'points'}),
    ),
    FieldSpec(
      'point_c',
      'triangle_euclidic.point_c',
      TextFieldKind(),
      defaultValue: '',
      when: ShowWhen('given', {'points'}),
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
