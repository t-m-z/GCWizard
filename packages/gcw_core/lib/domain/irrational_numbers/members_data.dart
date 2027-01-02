/// Die irrationalen Zahlen als Daten: ID, Textschlüssel und Stichworte (EXT-037).
///
/// Die drei Tools `numbers/irrationalnumbers_*` lesen dieselbe Liste. Eine neue
/// Zahl ist ein Eintrag hier plus ihre Quelle in `members.dart`.
library;

import '../../src/fields.dart';

export 'licenses.dart';

const List<Choice> irrationalNumberMembers = [
  Choice(
    'pi',
    'member.irrationalnumbers_pi',
    descriptionKey: 'member.irrationalnumbers_pi.description',
    keywords: ['member.irrationalnumbers_pi.keywords'],
  ),
  Choice(
    'tau',
    'member.irrationalnumbers_tau',
    descriptionKey: 'member.irrationalnumbers_tau.description',
    keywords: ['member.irrationalnumbers_tau.keywords'],
  ),
  Choice(
    'pau',
    'member.irrationalnumbers_pau',
    descriptionKey: 'member.irrationalnumbers_pau.description',
    keywords: ['member.irrationalnumbers_pau.keywords'],
  ),
  Choice(
    'e',
    'member.irrationalnumbers_e',
    descriptionKey: 'member.irrationalnumbers_e.description',
    keywords: ['member.irrationalnumbers_e.keywords'],
  ),
  Choice(
    'phi',
    'member.irrationalnumbers_phi',
    descriptionKey: 'member.irrationalnumbers_phi.description',
    keywords: ['member.irrationalnumbers_phi.keywords'],
  ),
  Choice(
    'silver_ratio',
    'member.irrationalnumbers_silver_ratio',
    descriptionKey: 'member.irrationalnumbers_silver_ratio.description',
    keywords: ['member.irrationalnumbers_silver_ratio.keywords'],
  ),
  Choice(
    'sqrt_2',
    'member.irrationalnumbers_sqrt_2',
    descriptionKey: 'member.irrationalnumbers_sqrt_2.description',
    keywords: ['member.irrationalnumbers_sqrt_2.keywords'],
  ),
  Choice(
    'sqrt_3',
    'member.irrationalnumbers_sqrt_3',
    descriptionKey: 'member.irrationalnumbers_sqrt_3.description',
    keywords: ['member.irrationalnumbers_sqrt_3.keywords'],
  ),
  Choice(
    'sqrt_5',
    'member.irrationalnumbers_sqrt_5',
    descriptionKey: 'member.irrationalnumbers_sqrt_5.description',
    keywords: ['member.irrationalnumbers_sqrt_5.keywords'],
  ),
];
