/// Koordinate in ein anderes Bezugssystem umrechnen: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const coordsEllipsoidtransformDefinition = ToolDefinition(
  id: 'coords_ellipsoidtransform',
  aliases: [ToolAlias('EllipsoidTransform_coords_ellipsoidtransform')],
  titleKey: 'tool.coords_ellipsoidtransform',
  descriptionKey: 'coords_ellipsoidtransform.description',
  category: 'coords',
  opensTools: ['coords_openmap'],
  body: FormBody([
    FieldSpec(
      'coordinate',
      'coords_ellipsoidtransform.coordinate',
      CoordinateFieldKind(),
    ),
    FieldSpec(
      'from',
      'coords_ellipsoidtransform.from',
      ChoiceFieldKind([
        Choice('wgs84', 'coords_ellipsoidtransform.wgs84'),
        Choice('dhdn_2001', 'coords_ellipsoidtransform.dhdn_2001'),
        Choice('dhdn_1995', 'coords_ellipsoidtransform.dhdn_1995'),
        Choice('mgi', 'coords_ellipsoidtransform.mgi'),
        Choice('lv95', 'coords_ellipsoidtransform.lv95'),
        Choice('s42_2001', 'coords_ellipsoidtransform.s42_2001'),
        Choice('s42_1995', 'coords_ellipsoidtransform.s42_1995'),
        Choice('osgb36', 'coords_ellipsoidtransform.osgb36'),
        Choice('irl_1965', 'coords_ellipsoidtransform.irl_1965'),
        Choice('ed50', 'coords_ellipsoidtransform.ed50'),
        Choice('nad27', 'coords_ellipsoidtransform.nad27'),
      ]),
      defaultValue: 'wgs84',
    ),
    FieldSpec(
      'to',
      'coords_ellipsoidtransform.to',
      ChoiceFieldKind([
        Choice('wgs84', 'coords_ellipsoidtransform.wgs84'),
        Choice('dhdn_2001', 'coords_ellipsoidtransform.dhdn_2001'),
        Choice('dhdn_1995', 'coords_ellipsoidtransform.dhdn_1995'),
        Choice('mgi', 'coords_ellipsoidtransform.mgi'),
        Choice('lv95', 'coords_ellipsoidtransform.lv95'),
        Choice('s42_2001', 'coords_ellipsoidtransform.s42_2001'),
        Choice('s42_1995', 'coords_ellipsoidtransform.s42_1995'),
        Choice('osgb36', 'coords_ellipsoidtransform.osgb36'),
        Choice('irl_1965', 'coords_ellipsoidtransform.irl_1965'),
        Choice('ed50', 'coords_ellipsoidtransform.ed50'),
        Choice('nad27', 'coords_ellipsoidtransform.nad27'),
      ]),
      defaultValue: 'dhdn_2001',
    ),
  ]),
  keywords: ['coords_ellipsoidtransform.keywords'],
);
