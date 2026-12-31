/// Kartenansicht: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const coordsOpenmapDefinition = ToolDefinition(
  id: 'coords_openmap',
  aliases: [ToolAlias('MapView_coords_openmap')],
  titleKey: 'tool.coords_openmap',
  descriptionKey: 'coords_openmap.description',
  category: 'coords',
  // Die ganze Karte als JSON. So heißt der Wert auch in den Links der alten
  // App, siehe `domain/map_drawing/drawing_import.dart`.
  body: CustomBody(CustomKind.full, [
    FieldSpec(
      'content',
      'coords_openmap.content',
      TextFieldKind(multiline: true),
    ),
  ]),
  keywords: ['coords_openmap.keywords'],
);
