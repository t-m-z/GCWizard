/// Nadeltelegraphen: Metadaten einer Familie (TOOL-013). Die Mitglieder
/// unterscheiden sich nur in der Codetabelle. Die alten Tools „Gauss Weber“ und
/// „Wheatstone-Cooke“ mit eigener Auswahl führen zu deren erstem Eintrag.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const gaussWeberTelegraphDefinition = ToolDefinition(
  id: 'gauss_weber_telegraph',
  aliases: [
    ToolAlias('telegraph_gausswebertelegraph', {'member': 'gauss_weber'}),
    ToolAlias('GaussWeberTelegraph_telegraph_gausswebertelegraph', {
      'member': 'gauss_weber',
    }),
    ToolAlias('telegraph_schillingcanstatt', {'member': 'schilling_canstatt'}),
    ToolAlias('SchillingCanstattTelegraph_telegraph_schillingcanstatt', {
      'member': 'schilling_canstatt',
    }),
    ToolAlias('telegraph_wheatstonecooke_needle', {
      'member': 'wheatstone_cooke_five',
    }),
    ToolAlias(
      'WheatstoneCookeNeedleTelegraph_telegraph_wheatstonecooke_needle',
      {'member': 'wheatstone_cooke_five'},
    ),
  ],
  titleKey: 'tool.gauss_weber_telegraph',
  descriptionKey: 'gauss_weber_telegraph.description',
  category: 'science',
  codec: true,
  body: FamilyBody(
    [
      Choice(
        'gauss_weber',
        'member.gauss_weber_telegraph_gauss_weber',
        descriptionKey: 'member.gauss_weber_telegraph_gauss_weber.description',
        exampleKey: 'member.gauss_weber_telegraph_gauss_weber.example',
      ),
      Choice(
        'gauss_weber_adapted',
        'member.gauss_weber_telegraph_gauss_weber_adapted',
        descriptionKey:
            'member.gauss_weber_telegraph_gauss_weber_adapted.description',
        exampleKey: 'member.gauss_weber_telegraph_gauss_weber_adapted.example',
      ),
      Choice(
        'gauss_weber_short',
        'member.gauss_weber_telegraph_gauss_weber_short',
        descriptionKey:
            'member.gauss_weber_telegraph_gauss_weber_short.description',
        exampleKey: 'member.gauss_weber_telegraph_gauss_weber_short.example',
      ),
      Choice(
        'gauss_weber_short_adapted',
        'member.gauss_weber_telegraph_gauss_weber_short_adapted',
        descriptionKey: 'member.gauss_weber_telegraph_gauss_weber_short_adapted.description',
        exampleKey:
            'member.gauss_weber_telegraph_gauss_weber_short_adapted.example',
      ),
      Choice(
        'schilling_canstatt',
        'member.gauss_weber_telegraph_schilling_canstatt',
        descriptionKey:
            'member.gauss_weber_telegraph_schilling_canstatt.description',
        exampleKey: 'member.gauss_weber_telegraph_schilling_canstatt.example',
      ),
      Choice(
        'wheatstone_cooke_one',
        'member.gauss_weber_telegraph_wheatstone_cooke_one',
        descriptionKey:
            'member.gauss_weber_telegraph_wheatstone_cooke_one.description',
        exampleKey: 'member.gauss_weber_telegraph_wheatstone_cooke_one.example',
      ),
      Choice(
        'wheatstone_cooke_two',
        'member.gauss_weber_telegraph_wheatstone_cooke_two',
        descriptionKey:
            'member.gauss_weber_telegraph_wheatstone_cooke_two.description',
        exampleKey: 'member.gauss_weber_telegraph_wheatstone_cooke_two.example',
      ),
      Choice(
        'wheatstone_cooke_five',
        'member.gauss_weber_telegraph_wheatstone_cooke_five',
        descriptionKey:
            'member.gauss_weber_telegraph_wheatstone_cooke_five.description',
        exampleKey:
            'member.gauss_weber_telegraph_wheatstone_cooke_five.example',
      ),
    ],
    [
      FieldSpec(
        'input',
        'gauss_weber_telegraph.input',
        TextFieldKind(multiline: true),
      ),
    ],
  ),
  keywords: ['gauss_weber_telegraph.keywords'],
);
