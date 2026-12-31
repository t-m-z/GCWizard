/// Robot Karol: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const karolRobotDefinition = ToolDefinition(
  id: 'karol_robot',
  aliases: [ToolAlias('KarolRobot_karol_robot')],
  titleKey: 'tool.karol_robot',
  descriptionKey: 'karol_robot.description',
  exampleKey: 'karol_robot.example',
  category: 'crypto',
  codec: true,
  codecLabels: CodecLabels.program,
  body: FormBody([
    FieldSpec('input', 'program.input', TextFieldKind(multiline: true)),
    FieldSpec(
      'language',
      'karol_robot.language',
      ChoiceFieldKind([
        Choice('de', 'karol_robot.language_de'),
        Choice('en', 'karol_robot.language_en'),
        Choice('fr', 'karol_robot.language_fr'),
      ]),
      defaultValue: 'de',
      mode: 'encode',
    ),
  ]),
  keywords: ['program.keywords', 'karol_robot.keywords'],
  licenses: [
    ToolLicenseOnlineArticle(
      author: 'en.wikipedia.org and contributors',
      title: 'Karel (programming language)',
      sourceUrl: 'https://en.wikipedia.org/w/index.php?title=Karel_(programming_language)&oldid=1220885127',
      licenseType: ToolLicenseType.ccBySa4,
    ),
    ToolLicenseOnlineArticle(
      author: 'Robert H. Untch',
      title: 'Karel the Robot',
      sourceUrl: 'https://web.archive.org/web/20240722080406/https://www.cs.mtsu.edu/~untch/karel/index.html',
    ),
    ToolLicenseOnlineBook(
      author: 'Richard E. Pattis',
      title:
          'Karel the robot : a gentle introduction to the art of programming',
      sourceUrl: 'https://archive.org/details/karelrobotgentle0000patt/page/n7/mode/2up',
    ),
  ],
);
