// Zahlwörter: die Fälle der alten App, dazu berichtigte und neue.
import 'package:gcw_core/domain/numeral_words/compound_words.dart';
import 'package:gcw_core/domain/numeral_words/numeral_word_search.dart';
import 'package:gcw_core/domain/numeral_words/numeral_words.dart';
import 'package:gcw_core/gcw_core.dart';
import 'package:test/test.dart';

import 'support/run_tool.dart';

/// Sprache, Wortteile, Ziffern, Text, gefundene Werte.
const _searches = [
  ('german', false, false, '', ''),
  ('german', false, false, 'fünfundzwanzig', '25'),
  ('german', false, false, 'hundert', '100'),
  ('german', false, false, 'hunderteins', '101'),
  ('german', false, false, 'hundertundeins', '101'),
  ('german', false, false, 'einhundert', '100'),
  ('german', false, false, 'einhunderteins', '101'),
  ('german', false, false, 'einhundertundeins', '101'),
  ('german', false, false, 'hundertfünfundzwanzig', '125'),
  ('german', false, false, 'abc einhundertfünfundzwanzig abc', '125'),
  ('german', false, false, 'zweihundertfünfundzwanzig', '225'),
  ('german', false, false, 'tausend', '1000'),
  ('german', false, false, 'eintausend', '1000'),
  ('german', false, false, 'zweitausend', '2000'),
  ('german', false, false, 'hunderttausend', '100000'),
  ('german', false, false, 'hunderttausendhundert', '100100'),
  ('german', false, false, 'hunderttausendeinhundert', '100100'),
  ('german', false, false, 'hunderttausendhunderteins', '100101'),
  ('german', false, false, 'hunderttausendhundertundeins', '100101'),
  ('german', false, false, 'einhunderttausend', '100000'),
  ('german', false, false, 'einhunderttausendeins', '100001'),
  ('german', false, false, 'hunderteinstausendeins', '101001'),
  ('german', false, false, 'hundertundeinstausendeins', '101001'),
  ('german', false, false, 'einhundertundeinstausendeins', '101001'),
  ('german', false, false, 'einhunderttausendundeins', '100001'),
  ('german', false, false, 'zweihunderttausend', '200000'),
  (
    'german',
    false,
    false,
    'fünfundzwanzigtausendsiebenhundertzweiundvierzig',
    '25742',
  ),
  (
    'german',
    false,
    false,
    'dreihundertdreiunddreißigtausenddreihundertunddreiunddreißig',
    '333333',
  ),
  ('english', false, false, 'one', '1'),
  ('english', false, false, 'ten', '10'),
  ('english', false, false, 'abc ten def one abc', '10 1'),
  ('english', false, false, 'fifty', '50'),
  ('english', false, false, 'fiftyone', '51'),
  ('english', false, false, 'fifty-one', '51'),
  ('english', false, false, 'fifty one', '50 1'),
  ('english', false, false, 'hundred', '100'),
  ('english', false, false, 'a hundred', '100'),
  ('english', false, false, 'one hundred', '100'),
  ('english', false, false, 'onehundredfifty', '150'),
  ('english', false, false, 'one hundred fifty', '100 50'),
  ('english', false, false, 'a hundred and fifty-five', '155'),
  ('english', false, false, 'two hundred and fifty-five', '255'),
  ('english', false, false, 'a hundred and fiftyfive', '155'),
  ('english', false, false, 'two hundred and fiftyfive', '255'),
  ('english', false, false, 'thousand', '1000'),
  ('english', false, false, 'a thousand', '1000'),
  ('english', false, false, 'one thousand', '1000'),
  ('english', false, false, 'one hundred thousand', '100000'),
  ('english', false, false, 'onethousandfifty', '1050'),
  ('english', false, false, 'one thousand fifty', '1000 50'),
  ('english', false, false, 'a thousand and fifty-five', '1055'),
  ('english', false, false, 'two thousand and fifty-five', '2055'),
  ('english', false, false, 'a thousand and fiftyfive', '1055'),
  ('english', false, false, 'two thousand and fiftyfive', '2055'),
  ('english', false, false, 'thousandhundred', '1100'),
  ('english', false, false, 'thousand hundred', '1000 100'),
  ('english', false, false, 'a thousand and hundred', '1100'),
  ('english', false, false, 'a thousand and onehundred', '1100'),
  ('english', false, false, 'onethousand and onehundred', '1100'),
  ('english', false, false, 'a hundredthousandhundred', '100100'),
  ('english', false, false, 'a hundredthousandhundredone', '100101'),
  (
    'english',
    false,
    false,
    'twohundredseventy-fivethousandhundred and one',
    '275101',
  ),
  (
    'english',
    false,
    false,
    'twohundredseventyfivethousandhundred and one',
    '275101',
  ),
  ('german', true, false, '', ''),
  ('german', true, false, 'fünfundzwanzig', '5 20'),
  ('german', true, false, 'hundert', '100'),
  ('german', true, false, 'hunderteins', '100 1'),
  ('german', true, false, 'hundertundeins', '100 1'),
  ('german', true, false, 'einhundert', '100'),
  ('german', true, false, 'einhunderteins', '100 1'),
  ('german', true, false, 'einhundertundeins', '100 1'),
  ('german', true, false, 'hundertfünfundzwanzig', '100 5 20'),
  ('german', true, false, 'abc einhundertfünfundzwanzig abc', '100 5 20'),
  ('german', true, false, 'zweihundertfünfundzwanzig', '2 100 5 20'),
  ('german', true, false, 'tausend', '1000'),
  ('german', true, false, 'eintausend', '1000'),
  ('german', true, false, 'zweitausend', '2 1000'),
  ('german', true, false, 'hunderttausend', '100 1000'),
  ('german', true, false, 'hunderttausendhundert', '100 1000 100'),
  ('german', true, false, 'hunderttausendeinhundert', '100 1000 100'),
  ('german', true, false, 'hunderttausendhunderteins', '100 1000 100 1'),
  ('german', true, false, 'hunderttausendhundertundeins', '100 1000 100 1'),
  ('german', true, false, 'einhunderttausend', '100 1000'),
  ('german', true, false, 'einhunderttausendeins', '100 1000 1'),
  ('german', true, false, 'hunderteinstausendeins', '100 1 1000 1'),
  ('german', true, false, 'hundertundeinstausendeins', '100 1 1000 1'),
  ('german', true, false, 'einhundertundeinstausendeins', '100 1 1000 1'),
  ('german', true, false, 'einhunderttausendundeins', '100 1000 1'),
  ('german', true, false, 'zweihunderttausend', '2 100 1000'),
  (
    'german',
    true,
    false,
    'fünfundzwanzigtausendsiebenhundertzweiundvierzig',
    '5 20 1000 7 100 2 4 40',
  ),
  ('english', true, false, 'one', '1'),
  ('english', true, false, 'ten', '10'),
  ('english', true, false, 'abc ten def one abc', '10 1'),
  ('english', true, false, 'fifty', '50'),
  ('english', true, false, 'fiftyone', '50 1'),
  ('english', true, false, 'fifty-one', '50 1'),
  ('english', true, false, 'fifty one', '50 1'),
  ('english', true, false, 'hundred', '100'),
  ('english', true, false, 'a hundred', '100'),
  ('english', true, false, 'one hundred', '1 100'),
  ('english', true, false, 'onehundredfifty', '1 100 50'),
  ('english', true, false, 'one hundred fifty', '1 100 50'),
  ('english', true, false, 'a hundred and fifty-five', '100 50 5'),
  ('english', true, false, 'two hundred and fifty-five', '2 100 50 5'),
  ('english', true, false, 'thousand', '1000'),
  ('english', true, false, 'a thousand', '1000'),
  ('english', true, false, 'one thousand', '1 1000'),
  ('english', true, false, 'onethousandfifty', '1 1000 50'),
  ('english', true, false, 'one thousand fifty', '1 1000 50'),
  ('english', true, false, 'a thousand and fifty-five', '1000 50 5'),
  ('english', true, false, 'two thousand and fifty-five', '2 1000 50 5'),
  ('english', true, false, 'thousandhundred', '1000 100'),
  ('english', true, false, 'thousand hundred', '1000 100'),
  ('english', true, false, 'a thousand and hundred', '1000 100'),
  ('english', true, false, 'a thousand and onehundred', '1000 1 100'),
  ('english', true, false, 'onethousand and onehundred', '1 1000 1 100'),
  ('english', true, false, 'a hundredthousandhundred', '100 1000 100'),
  ('english', true, false, 'a hundredthousandhundredone', '100 1000 100 1'),
  (
    'english',
    true,
    false,
    'twohundredseventy-fivethousandhundredandone',
    '2 100 7 70 5 1000 100 1',
  ),
  (
    'german',
    true,
    false,
    'Susi wacht einsam während Vater und Mutter zweifelnd Sand sieben. Null Bock, denkt sich Jörg. Ich lasse fünfe grade sein und kegel lieber alle Neune!',
    '8 1 2 7 0 5 ° 9',
  ),
  (
    'german',
    false,
    false,
    'Gen Norden wand er sich. Zweiundfünfzig Tage lang wanderte er an der Elbe entlang. Als die Gegend immer flacher wurde, kam er ins Grübeln. Da er sich nicht auskannte, fragte er mal diesen und mal jenen Einheimischen, wo es in diesen Landen Berge geben konnte. Erst der fünfundzwanzigste verriet ihm, dass es weiter östlich ein paar Berge neben einem großen See gab. Erleichtert gab Rübezahl dem Mann als Dank vierhundertunddreißig Taler. Rübezahl wand sich also nach Osten und wanderte weiter durch dieses Land. Im Morgengrauen des dreizehnten Tages kam er an einer großen Siedlung vorbei, die an einer Wasserkreuzung mit drei Flussarmen lag und sieben Brücken hatte. Hinter der Siedlung, zwischen zwei der drei Flussarme, entdeckte er einen großen See. Dies musste der See sein, von dem ihm erzählt wurde. Als sich der Morgennebel lichtete, erblickte er hinter dem See eine Bergkette, bestehend aus 2 Gipfeln. Der eine war dreihundertfünfundneunzig und der andere gar vierhundertundfünfundsechzig Meter hoch. Für diese Gegend also zusammen gewaltige … Meter. Schnellen Schrittes erreichte er den Fuß der Bergkette. Er suchte eine Weile nach einem passenden Versteck für sein Goldenes Drachenei. An einer flachen, offenen Stelle wurde er eines Wegelagerers gewahr. Er belegte ihn mit einem tausendjährigen TAPIR-Fluch und verbannte ihn in ein enges Grab, bewacht von 7 schwarz-weißen. Unbemerkt konnte er nun ein geeignetes Objekt finden, um sein Goldenes Drachenei darin zu verstecken. Zur Absicherung baute er noch ein paar Hürden ein, und sicherte das Ganze noch mit einem Schloss.',
    '. 52 . . . 25 . 430 . . 13 3 7 . 2 3 . . . 395 465 . . . . . . . .',
  ),
  ('german', true, false, 'einszwei', '1 2'),
  ('german', true, false, 'einszw', '1'),
  ('german', true, false, 'abczweihundert', '2 100'),
  ('german', true, false, 'abchundert', '100'),
  ('german', true, false, 'abceinhundert', '100'),
  ('english', true, false, 'abchundred', '100'),
  ('english', true, false, 'abc hundreddef', '100'),
  ('english', true, false, 'abconehundreddef def', '1 100'),
  ('english', true, false, 'onehundredfiftydef', '1 100 50'),
  ('english', true, false, 'abcone hundred fiftydef', '1 100 50'),
  ('english', true, false, 'abca hundred and fifty-fivedef', '100 50 5'),
  ('english', true, false, 'abctwo hundred and fifty-fivedef', '2 100 50 5'),
  ('volapuk', false, false, '', ''),
  ('volapuk', false, false, 'fünfundzwanzig', ''),
  ('volapuk', false, false, 'degbal', '11'),
  ('volapuk', false, false, 'teldegtel', '22'),
  ('volapuk', false, false, 'tumteldegkil', '123'),
  ('volapuk', false, false, 'teldegfol', '24'),
  ('volapuk', false, false, 'telmil kiltumfoldeglul', '2345'),
  ('volapuk', false, false, 'tummäl', '106'),
  ('volapuk', false, false, 'veldeg', '70'),
  ('volapuk', false, false, 'jölmil', '8000'),
  ('volapuk', false, false, 'teltum', '200'),
  ('volapuk', false, false, 'degmil', '10000'),
  ('volapuk', false, false, 'jöltumveldegmälmil kiltumteldegzül', '876329'),
  ('esperanto', false, false, '', ''),
  ('esperanto', false, false, 'fünfundzwanzig', ''),
  ('esperanto', false, false, 'dek du', '12'),
  ('esperanto', false, false, 'kvardek tri', '43'),
  ('esperanto', false, false, 'naudek ok', '98'),
  ('esperanto', false, false, 'tricent', '300'),
  ('esperanto', false, false, 'kvincent naudek ok', '598'),
  ('esperanto', false, false, 'sep mil dudek kvar', '7024'),
  ('esperanto', false, false, 'nau mil okcent dek kvin', '9815'),
  (
    'esperanto',
    false,
    false,
    'kvarcent tridek kvin mil sescent okdek nau',
    '435689',
  ),
  ('solresol', false, false, '', ''),
  ('solresol', false, false, 'fünfundzwanzig', ''),
  ('solresol', false, false, 'mimisi', '12'),
  ('solresol', false, false, 'fafasol refafa', '43'),
  ('solresol', false, false, 'fadodo mimisol mimire', '98'),
  ('solresol', false, false, 'refafa famimi', '3000'),
  ('solresol', false, false, 'relala farere fadodo mimisol mimire', '598'),
  ('solresol', false, false, 'mimido famimi fafare resolsol', '7024'),
  ('solresol', false, false, 'mimifa famimi mimire farere mifafa', '9815'),
  (
    'solresol',
    false,
    false,
    'resolsol farere fafami relala famimi resisi farere fadodo mimifa',
    '435689',
  ),
  ('latin', false, false, '', ''),
  ('latin', false, false, 'fünfundzwanzig', ''),
  (
    'latin',
    false,
    false,
    'quinque duo gradus quattuor quattuor punctum octo octo octo zerum unus tria gradus zerum unus punctum tria hexas quinque',
    '5 2 ° 4 4 . 8 8 8 0 1 3 ° 0 1 . 3 6 5',
  ),
  (
    'minion',
    false,
    false,
    'hana dul sae saesae saedul dulsae hanadulsae hanahana duldul',
    '1 2 3 6 5 5 6 2 4',
  ),
  (
    'shadok',
    false,
    false,
    'ga bu zo meu meumeu zobugameu zozo gazo gaga',
    '0 1 2 3 15 147 10 2 0',
  ),
  ('klingon', false, false, "vaghbIp loSvatlh wa'", '500401'),
  ('klingon', false, false, "cha'maH wej", '23'),
  (
    'klingon',
    false,
    false,
    "'oy' vaghmaH cha' Qoch cha'maH Soch ngev wejvatlh javmah Hut chan pagh wa'maH wej Qoch cha'maH hut ghob pagh Hutmah loS",
    'N 52 ° 27 . 369 E 0 13 ° 29 . 0 94',
  ),
  (
    'navi',
    false,
    false,
    "nefä puvol° mrrvomun.mezam mevohin    skien volaw° kew.vozam mezam mune",
    'N 48 ° 42 . 128 23 E 9 ° 0 . 512 128 2',
  ),
  ('navi', false, false, "kizazamkivozamkizamkivohin", '32767'),
  ('navi', false, false, "tsìvozamezapxevosìng", '2204'),
  ('navi', false, false, "kew", '0'),
  ('navi', false, false, "mrr", '5'),
  ('navi', false, false, "pxevozampuzampuvol", '1968'),
  (
    'german',
    true,
    false,
    'nulleinszweidreivierfünfsechssiebenachtneunzehnneunachtsiebensechsfuenfvierdreizweieinsnull',
    '0 1 2 3 4 5 6 7 8 9 19 10 9 8 7 6 5 4 3 2 1 0',
  ),
  ('german', true, false, 'fünfzwölfdreißig', '5 12 3 30'),
  (
    'german',
    false,
    true,
    'Gen Norden wand er sich. Zweiundfünfzig Tage lang wanderte er an der Elbe entlang. Als die Gegend immer flacher wurde, kam er ins Grübeln. Da er sich nicht auskannte, fragte er mal diesen und mal jenen Einheimischen, wo es in diesen Landen Berge geben konnte. Erst der fünfundzwanzigste verriet ihm, dass es weiter östlich ein paar Berge neben einem großen See gab. Erleichtert gab Rübezahl dem Mann als Dank vierhundertunddreißig Taler. Rübezahl wand sich also nach Osten und wanderte weiter durch dieses Land. Im Morgengrauen des dreizehnten Tages kam er an einer großen Siedlung vorbei, die an einer Wasserkreuzung mit drei Flussarmen lag und sieben Brücken hatte. Hinter der Siedlung, zwischen zwei der drei Flussarme, entdeckte er einen großen See. Dies musste der See sein, von dem ihm erzählt wurde. Als sich der Morgennebel lichtete, erblickte er hinter dem See eine Bergkette, bestehend aus 2 Gipfeln. Der eine war dreihundertfünfundneunzig und der andere gar vierhundertundfünfundsechzig Meter hoch. Für diese Gegend also zusammen gewaltige … Meter. Schnellen Schrittes erreichte er den Fuß der Bergkette. Er suchte eine Weile nach einem passenden Versteck für sein Goldenes Drachenei. An einer flachen, offenen Stelle wurde er eines Wegelagerers gewahr. Er belegte ihn mit einem tausendjährigen TAPIR-Fluch und verbannte ihn in ein enges Grab, bewacht von 7 schwarz-weißen. Unbemerkt konnte er nun ein geeignetes Objekt finden, um sein Goldenes Drachenei darin zu verstecken. Zur Absicherung baute er noch ein paar Hürden ein, und sicherte das Ganze noch mit einem Schloss.',
    '. 52 . . . 25 . 430 . . 13 3 7 . 2 3 . . 2 . 395 465 . . . . . 7 . . .',
  ),
  ('german', true, true, _dialogue, '53 4 2 9 8 8 55 4 7 3'),
  ('german', true, false, _dialogue, '4 2 9 8 8 4 7 3'),
  (
    'german',
    false,
    false,
    _dialogue,
    '. . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . .',
  ),
  (
    'german',
    false,
    true,
    _dialogue,
    '. . . . . . . 53 . . . . . . . . . . . . . . . . . . 55 . . . . . . . . . . . . . .',
  ),
];

const _dialogue =
    '"Hallo. Wir haben uns ja schon lange nicht mehr gesehen. Wie geht es Dir?" "Hallo Sorglos. Mir geht es gut. Ich bin auf dem Weg in die Innenstadt, um dort den tierischen Multi zu spielen, der fehlt mir noch und ich habe heute Zeit und Lust dazu." "Den sind wir schon vor langer Zeit abgelaufen und haben das Final auch problemlos gefunden. Wenn Du Hilfe benötigst, kannst Du mich gerne als Telefonjoker anrufen. Wo Du gerade den tierischen Multi erwähnst, erinnerst Du dich, als vor 53 Tagen eine Löwin in Kleinmachnow gesichtet wurde. Das war vielleicht eine Aufregung. Und am Ende stellt sich heraus, das es gar keine Löwin war." "Ja, ich erinnere mich. Spezialisten erkannten anhand des Körperbaus und des Bewegungsbildes, dass es sich nicht um eine Raubkatze handeln konnte. Das war wohl doch nur ein Wildschwein." "Hast Du übrigens gehört, dass jetzt in Bremen Elefanten gesichtet wurden? Und dabei handelt es sich auch nicht nur um einen Einzelgänger, sondern um eine ganze Horde. Davon haben wohl noch gar nicht so viele Leute etwas mitbekommen. Ich habe sie jedenfalls schon mit den eigenen Augen gesehen." "Ne, das habe ich noch nicht gehört. Los erzähl mal, die Fahrt in die Stadt dauert ja noch etwas. Bevor ich den Multi absolviere bin ich gespannt auf Deine Erläuterungen. Ich bezweifle aber, dass Du hier in Bremen wirklich Elefanten gesehen hast." "Du kannst mir ruhig glauben, ich habe die ganze große Horde wirklich gesehen. Ein Marineunteroffizier aus der Nachbarschaft hat mich darauf aufmerksam gemacht. Und dann habe ich vor Ort gleich mal nachgesehen. Die ganze Horde ist wirklich da. Außer mir gab es auch noch einige andere, die die Dickhäuter schon beobachtet haben." "Aus wie vielen Tieren besteht denn die von Dir gesichtete Gruppe?" "So genau konnte ich das nicht zählen, ich schätze die Horde so auf mindestens 55 Tiere, vielleicht auch noch deutlich mehr. Das Zählen von Einzeltieren in einer ganzen Gruppe ist ja auch nicht so einfach. Und zu sehr nähern will man sich dann ja auch nicht. Man weiss ja nicht, wie die Tiere dann auf einen reagieren." "Das hört sich ja fast an wie aus einem Movie. Rudel von Elefanten wandert aufgrund des Klimawandels in Richtung Deutschland. Sie benötigen eine neue Heimat und ziehen nach Bremen. Vielleicht werden das ja die neuen Bremer Stadtmusikanten. Dann könnte davon eine ganze Bildreihe produziert werden und das lockt wieder deutlich mehr Touristen in die Stadt." "Sicher, das wird bestimmt ein neuer Touristenmagnet. Ich muss jetzt aber aussteigen, um ein paar Besorgungen zu machen. Ich wünsche Dir jedenfalls noch viel Spaß bei dem Multi. Tschüß und bis zum nächsten Mal." "Hey, wo finde ich denn jetzt die Elefantenherde? Die will ich doch auch mal sehen."';

const _read = [
  ('navi', 'volaw', 9),
  ('navi', 'vomun', 10),
  ('navi', 'tsivol', 32),
  ('navi', 'puvomrr', 53),
  ('navi', 'zamaw', 65),
  ('navi', 'zasing', 68),
  ('navi', 'puzam', 384),
  ('navi', 'kizavomrr', 461),
  ('navi', 'kizapuvomun', 498),
  ('navi', 'tsivolaw', 33),
  ('navi', 'pxevozamkizampxevomun', 2010),
  ('navi', 'mezazampxevozamtsìzammevol', 10000),
  ('navi', 'kizazampuvozamtsìzampuvopey', 32051),
  ('navi', 'mrrzazampxevozampuzamvol', 22408),
  ('navi', 'mrrzazamrrvozapuzamrrvol', 23464),
  ('navi', 'mrrzazamrrvozapuzamun', 23426),
  ('navi', 'mevozapxezamevomun', 1234),
  ('navi', 'zazamevozapuzapuvopey', 5555),
  ('maori', 'kotahi mano iwa rau waru tekau ma rua', 1982),
  ('maori', 'rua mano tekau ma ono', 2016),
  // Die alte App las nur 23424, 3 und 20.
  ('navi', 'zamun', 66),
  ('navi', 'zapey', 67),
  ('maori', 'tekau', 10),
  ('klingon', "wa'vatlh paghmaH wa'", 101),
  ('klingon', "wa'maH 'uy' Dop", -10000000),
  ('romanian', 'o sută unu', 101),
];

const _write = [
  ('navi', 0, 'kew'),
  ('navi', 9, 'volaw'),
  ('navi', 10, 'vomun'),
  ('navi', 32, 'tsìvol'),
  ('navi', 53, 'puvomrr'),
  ('navi', 65, 'zamaw'),
  ('navi', 68, 'zasìng'),
  ('navi', 384, 'puzam'),
  ('navi', 461, 'kizavomrr'),
  ('navi', 498, 'kizapuvomun'),
  ('navi', 33, 'tsìvolaw'),
  ('navi', 2010, 'pxevozakizapxevomun'),
  ('navi', 10000, 'mezazapxevozatsìzamevol'),
  ('navi', 32051, 'kizazapuvozatsìzapuvopey'),
  ('navi', 22408, 'mrrzazapxevozapuzavol'),
  ('maori', 0, 'kore'),
  ('maori', 1982, 'kotahi mano iwa rau waru tekau ma rua'),
  ('maori', 2016, 'rua mano tekau ma ono'),
  // Hier irrte die alte App.
  ('klingon', 10000, "wa'netlh"),
  ('klingon', 1234567, "wa''uy' cha'bIp wejnetlh loSSaD vaghvatlh javmaH Soch"),
  ('klingon', 101, "wa'vatlh wa'"),
  ('klingon', -5, 'vagh Dop'),
  ('maori', 110, 'kotahi rau tekau'),
  ('maori', 12345, 'tekau ma rua mano toru rau wha tekau ma rima'),
  ('romanian', 21, 'douăzeci şi unu'),
  ('romanian', 1000, 'o mie'),
  ('romanian', 21002, 'douăzeci şi una de mii doi'),
];

void main() {
  test('Suche in einer Sprache', () {
    for (final (language, parts, numbers, text, values) in _searches) {
      final hits = (parts ? findNumeralWordParts : findNumeralWords)(text, [
        language,
      ], numbers: numbers);
      expect(
        hits.map((hit) => hit.value).join(' '),
        values,
        reason: '$language $parts $text',
      );
    }
  });

  test('Zahlwörter lesen', () {
    for (final (language, word, number) in _read) {
      expect(
        readNumeralWord(word, language),
        BigInt.from(number),
        reason: '$language $word',
      );
    }
    expect(readNumeralWord('vomsadfun', 'navi'), isNull);
    expect(readNumeralWord('fu', 'navi'), isNull);
    expect(readNumeralWord('za', 'navi'), isNull);
    expect(readNumeralWord('cha wa', 'klingon'), isNull);
  });

  test('Zahlwörter schreiben', () {
    for (final (language, number, word) in _write) {
      expect(writeNumeralWord(number, language), word, reason: '$number');
    }
  });

  test('geschriebene Zahlwörter werden wieder gelesen', () {
    for (final MapEntry(key: language, value: (min, max))
        in numeralWordRanges.entries) {
      for (var number = 1; number <= max; number += number ~/ 40 + 1) {
        for (final value in [number, if (min < 0) -number]) {
          final word = writeNumeralWord(value, language);
          expect(
            readNumeralWord(word, language),
            BigInt.from(value),
            reason: '$language $value $word',
          );
        }
      }
      expect(
        readNumeralWord(writeNumeralWord(max, language), language),
        BigInt.from(max),
      );
    }
  });

  test('Wörter sind je Sprache eindeutig', () {
    for (final MapEntry(key: language, value: words) in numeralWords.entries) {
      final seen = <String, String>{};
      for (final (word, value) in words) {
        expect(word.trim(), word);
        expect(value, matches(RegExp(r'^([0-9]+|[°.,NESW])$')));
        expect(
          seen.putIfAbsent(word, () => value),
          value,
          reason: '$language $word',
        );
      }
    }
  });

  String found(String text, String language, {bool parts = false}) =>
      (parts ? findNumeralWordParts : findNumeralWords)(text, [
        language,
      ]).map((hit) => '${hit.value}=${hit.word}').join(', ');

  test('Satzzeichen, Ordnungszahlen und mehrere Wörter', () {
    expect(found('eins, zwei', 'german'), '1=eins, 2=zwei');
    expect(found('eins, zwei! Süd', 'german'), '1=eins, 2=zwei, S=Süd');
    expect(found('der dreißigste', 'german'), '30=dreißigste');
    expect(found('abceinundzwanzigx', 'german'), '');
    expect(found('fünfzehnhundert', 'german'), '1500=fünfzehnhundert');
    expect(found('forty-two fourty', 'english'), '42=forty-two, 40=fourty');
    expect(found('mười hai', 'vietnamese'), '12=mười hai');
    expect(found('mil diez', 'spanish'), '1000=mil, 10=diez');
    expect(found('zwölf', 'german', parts: true), '12=zwölf');
  });

  test('Suche in allen Sprachen', () {
    final hits = findNumeralWords(
      'huit dwa seize six one two eins',
      numeralWords.keys,
    );
    expect(joinNumeralHits(hits), '8 2 16 6 1 2 1');
    expect(
      [
        for (final hit in hits)
          if (hit.word == 'dwa') hit.language,
      ],
      unorderedEquals([
        'bulgarian_latin',
        'lower_sorbian',
        'polish',
        'russian_latin',
      ]),
    );
    expect(
      joinNumeralHits(
        findNumeralWords(
          "north cha'maH-jav cha' wa'vatlh 'ej loSmaH-Hut chan nineteen "
          'pagh-wej-chorgh',
          numeralWords.keys,
        ),
      ),
      'N 26 2 100 49 E 19 0 3 8',
    );
    expect(
      joinNumeralHits(
        findNumeralWords(
          'шестнадцать 十八 じゅうしち 이십 열다섯 百 единайсет สามสิบ',
          numeralWords.keys,
        ),
      ),
      '16 18 17 20 15 100 11 30',
    );
  });

  test('Tools', () async {
    final octal = (await runOk('numeralwords_converter', {
      'number': 2204,
      'language': 'navi',
    })) as SectionsOutput;
    expect(
      [for (final section in octal.sections) section.output.copy],
      ['tsìvozamezapxevosìng', '4234'],
    );
    expect(
      (await runOk('numeralwords_converter', {
        'word': 'saesaedul',
        'language': 'minion',
        'mode': 'decode',
      })).copy,
      '8',
    );
    expect(
      (await runErr('numeralwords_converter', {
        'number': 101,
        'language': 'minion',
      })).code,
      'error_numeralwords_range',
    );
    expect(
      (await runErr('numeralwords_converter', {
        'word': 'abc',
        'language': 'navi',
        'mode': 'decode',
      })).code,
      'error_numeralwords_word',
    );
    final list = (await runOk('numeralwords_lists', {
      'language': 'quechua',
    })) as TableOutput;
    expect(list.rows[1], ['1', 'huk']);
    final search = (await runOk('numeralwords_textsearch', {
      'input': 'Wacht einsam',
      'search': 'parts',
    })) as SectionsOutput;
    expect(search.sections.first.output.copy, '8 1');
    // Stellen in der Eingabe, „eins“ in „einsam“ nach der Lücke.
    final marked = search.sections[1].output as TextOutput;
    expect(marked.value, 'Wacht einsam');
    expect(marked.marks, [(start: 1, end: 5), (start: 6, end: 10)]);
    // Über die Wortgrenze, mit Akzent; „acht“ und „achtzehn“ werden eins.
    final spread = (await runOk('numeralwords_textsearch', {
      'input': 'é: AC-HT zehn',
      'search': 'parts',
    })) as SectionsOutput;
    expect((spread.sections[1].output as TextOutput).marks, [
      (start: 3, end: 13),
    ]);
    final whole = (await runOk('numeralwords_textsearch', {
      'input': 'Es sind Zwölf, acht',
      'search': 'whole',
    })) as SectionsOutput;
    expect((whole.sections[1].output as TextOutput).marks, [
      (start: 8, end: 13),
      (start: 15, end: 19),
    ]);
    final all = (await runOk('numeralwords_identify_languages', {
      'input': 'eins two',
    })) as SectionsOutput;
    expect((all.sections.last.output as TableOutput).rows, [
      ['1', 'eins', 'numeral_words.german'],
      ['2', 'two', 'numeral_words.english'],
    ]);
  });
}
