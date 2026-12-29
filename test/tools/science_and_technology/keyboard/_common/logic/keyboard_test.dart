import "package:flutter_test/flutter_test.dart";
import 'package:gc_wizard/tools/science_and_technology/keyboard/_common/logic/keyboard.dart';

void main() {
  String inputString = 'abcdefghijklmnopqrstuvwxyzäöüABCDEFGHIJKLMNOPQRSTUVWXYZÄÖÜ1234567890';

  group("Keyboard.null:", () {
    List<Map<String, Object?>> _inputsToExpected = [
      {'input' : '', 'from' : KEYBOARD_TYPE.DVORAK, 'to' : KEYBOARD_TYPE.QWERTZ_T1, 'expectedOutput' : ''},
    ];

    for (var elem in _inputsToExpected) {
      test('input: ${elem['input']}, from: ${elem['from']}, to: ${elem['to']}', () {
        var _actual = encodeKeyboard(elem['input'] as String, elem['from'] as KEYBOARD_TYPE, elem['to'] as KEYBOARD_TYPE);
        expect(_actual, elem['expectedOutput']);
      });
    }
  });

  group("Keyboard.QWERTZ_T1:", () {
	List<Map<String, Object?>> _inputsToExpected = [
      {'input' : inputString, 'from' : KEYBOARD_TYPE.QWERTZ_T1, 'to' : KEYBOARD_TYPE.QWERTZ_T1,     'expectedOutput' : inputString},
      {'input' : inputString, 'from' : KEYBOARD_TYPE.QWERTZ_T1, 'to' : KEYBOARD_TYPE.QWERTY_US_INT, 'expectedOutput' : 'abcdefghijklmnopqrstuvwxzy\';[ABCDEFGHIJKLMNOPQRSTUVWXZY":{1234567890'},
      {'input' : inputString, 'from' : KEYBOARD_TYPE.QWERTZ_T1, 'to' : KEYBOARD_TYPE.DVORAK,        'expectedOutput' : 'axje.uidchtnmbrl\'poygk,q;f-s/AXJE>UIDCHTNMBRL"POYGK<Q:F_S?1234567890'},
      {'input' : inputString, 'from' : KEYBOARD_TYPE.QWERTZ_T1, 'to' : KEYBOARD_TYPE.DVORAK_II_DEU, 'expectedOutput' : 'axje.iuhcdrnmbtzüpoygk,qöfls?AXJE:IUHCDRNMBTZÜPOYGK;QÖFLSß1234567890'},
      {'input' : inputString, 'from' : KEYBOARD_TYPE.QWERTZ_T1, 'to' : KEYBOARD_TYPE.DVORAK_I_DEU1, 'expectedOutput' : 'axje.uidchtnmbrläpoygk,üöfßsqAXJE:UIDCHTNMBRLÄPOYGK;ÜÖF?SQ1234567890'},
      {'input' : inputString, 'from' : KEYBOARD_TYPE.QWERTZ_T1, 'to' : KEYBOARD_TYPE.DVORAK_I_DEU2, 'expectedOutput' : 'axjeäuidchtnmbrlöpoygkü,.fßsqAXJEÄUIDCHTNMBRLÖPOYGKÜ;:F?SQ1234567890'},
      {'input' : inputString, 'from' : KEYBOARD_TYPE.QWERTZ_T1, 'to' : KEYBOARD_TYPE.DVORAK_I_DEU3, 'expectedOutput' : 'axjeüuidchtnmbrläpoygkö,.fßsqAXJEÜUIDCHTNMBRLÄPOYGKÖ;:F?SQ1234567890'},
      {'input' : inputString, 'from' : KEYBOARD_TYPE.QWERTZ_T1, 'to' : KEYBOARD_TYPE.RISTOME,       'expectedOutput' : 'zkgarniudehsüäwjqolctmpvxbyföZKGARNIUDEHSÜÄWJQOLCTMPVXBYFÖ1234567890'},
      {'input' : inputString, 'from' : KEYBOARD_TYPE.QWERTZ_T1, 'to' : KEYBOARD_TYPE.COLEMAK,       'expectedOutput' : 'abcsftdhuneimky;qprglvwxzj\'o[ABCSFTDHUNEIMKY:QPRGLVWXZJ"O{1234567890'},
      {'input' : inputString, 'from' : KEYBOARD_TYPE.QWERTZ_T1, 'to' : KEYBOARD_TYPE.NEO,           'expectedOutput' : 'uzäaleosgnrtmbfqxciwhpvöükydßUZÄALEOSGNRTMBFQXCIWHPVÖÜKYDẞ1234567890'},
      {'input' : inputString, 'from' : KEYBOARD_TYPE.QWERTZ_T1, 'to' : KEYBOARD_TYPE.FRA_AZERTY,    'expectedOutput' : 'qbcdefghijkl.noparstuvzxwy/m-QBCDEFGHIJKL?NOPARSTUVZXWY\\M–àéèê()‘’«»'},
      {'input' : inputString, 'from' : KEYBOARD_TYPE.QWERTZ_T1, 'to' : KEYBOARD_TYPE.FRA_BEPO,      'expectedOutput' : 'akxipe,cdtsrq\'ljbouèv.éyà^mnzAKXIPE;CDTSRQ?LJBOUÈV:ÉYÀ!MNZ"«»()@+-/*'},
      {'input' : inputString, 'from' : KEYBOARD_TYPE.QWERTZ_T1, 'to' : KEYBOARD_TYPE.BONE,          'expectedOutput' : 'cöüiueoblnrszymwjatxhädvfpqgßCÖÜIUEOBLNRSZYMWJATXHÄDVFPQGẞ1234567890'},
    ];

    for (var elem in _inputsToExpected) {
      test('input: ${elem['input']}, from: ${elem['from']}, to: ${elem['to']}', () {
        var _actual = encodeKeyboard(elem['input'] as String, elem['from'] as KEYBOARD_TYPE, elem['to'] as KEYBOARD_TYPE);
        expect(_actual, elem['expectedOutput']);
      });
    }
  });

  group("Keyboard.QWERTY_US_INT:", () {
	List<Map<String, Object?>> _inputsToExpected = [
      {'input' : inputString, 'from' : KEYBOARD_TYPE.QWERTY_US_INT, 'to' : KEYBOARD_TYPE.QWERTZ_T1,     'expectedOutput' : 'abcdefghijklmnopqrstuvwxzyABCDEFGHIJKLMNOPQRSTUVWXZY1234567890'},
      {'input' : inputString, 'from' : KEYBOARD_TYPE.QWERTY_US_INT, 'to' : KEYBOARD_TYPE.QWERTY_US_INT, 'expectedOutput' : 'abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ1234567890'},
      {'input' : inputString, 'from' : KEYBOARD_TYPE.QWERTY_US_INT, 'to' : KEYBOARD_TYPE.DVORAK,        'expectedOutput' : 'axje.uidchtnmbrl\'poygk,qf;AXJE>UIDCHTNMBRL"POYGK<QF:1234567890'},
      {'input' : inputString, 'from' : KEYBOARD_TYPE.QWERTY_US_INT, 'to' : KEYBOARD_TYPE.DVORAK_II_DEU, 'expectedOutput' : 'axje.iuhcdrnmbtzüpoygk,qföAXJE:IUHCDRNMBTZÜPOYGK;QFÖ1234567890'},
      {'input' : inputString, 'from' : KEYBOARD_TYPE.QWERTY_US_INT, 'to' : KEYBOARD_TYPE.DVORAK_I_DEU1, 'expectedOutput' : 'axje.uidchtnmbrläpoygk,üföAXJE:UIDCHTNMBRLÄPOYGK;ÜFÖ1234567890'},
      {'input' : inputString, 'from' : KEYBOARD_TYPE.QWERTY_US_INT, 'to' : KEYBOARD_TYPE.DVORAK_I_DEU2, 'expectedOutput' : 'axjeäuidchtnmbrlöpoygkü,f.AXJEÄUIDCHTNMBRLÖPOYGKÜ;F:1234567890'},
      {'input' : inputString, 'from' : KEYBOARD_TYPE.QWERTY_US_INT, 'to' : KEYBOARD_TYPE.DVORAK_I_DEU3, 'expectedOutput' : 'axjeüuidchtnmbrläpoygkö,f.AXJEÜUIDCHTNMBRLÄPOYGKÖ;F:1234567890'},
      {'input' : inputString, 'from' : KEYBOARD_TYPE.QWERTY_US_INT, 'to' : KEYBOARD_TYPE.COLEMAK,       'expectedOutput' : 'abcsftdhuneimky;qprglvwxjzABCSFTDHUNEIMKY:QPRGLVWXJZ1234567890'},
      {'input' : inputString, 'from' : KEYBOARD_TYPE.QWERTY_US_INT, 'to' : KEYBOARD_TYPE.NEO,           'expectedOutput' : 'uzäaleosgnrtmbfqxciwhpvöküUZÄALEOSGNRTMBFQXCIWHPVÖKÜ1234567890'},
      {'input' : inputString, 'from' : KEYBOARD_TYPE.QWERTY_US_INT, 'to' : KEYBOARD_TYPE.RISTOME,       'expectedOutput' : 'zkgarniudehsüäwjqolctmpvbxZKGARNIUDEHSÜÄWJQOLCTMPVBX1234567890'},
      {'input' : inputString, 'from' : KEYBOARD_TYPE.QWERTY_US_INT, 'to' : KEYBOARD_TYPE.FRA_AZERTY,    'expectedOutput' : 'qbcdefghijkl.noparstuvzxywQBCDEFGHIJKL?NOPARSTUVZXYWàéèê()‘’«»'},
      {'input' : inputString, 'from' : KEYBOARD_TYPE.QWERTY_US_INT, 'to' : KEYBOARD_TYPE.FRA_BEPO,      'expectedOutput' : 'akxipe,cdtsrq\'ljbouèv.éy^àAKXIPE;CDTSRQ?LJBOUÈV:ÉY!À"«»()@+-/*'},
      {'input' : inputString, 'from' : KEYBOARD_TYPE.QWERTY_US_INT, 'to' : KEYBOARD_TYPE.BONE,          'expectedOutput' : 'cöüiueoblnrszymwjatxhädvpfCÖÜIUEOBLNRSZYMWJATXHÄDVPF1234567890'},
    ];

    for (var elem in _inputsToExpected) {
      test('input: ${elem['input']}, from: ${elem['from']}, to: ${elem['to']}', () {
        var _actual = encodeKeyboard(elem['input'] as String, elem['from'] as KEYBOARD_TYPE, elem['to'] as KEYBOARD_TYPE);
        expect(_actual, elem['expectedOutput']);
      });
    }
  });

  group("Keyboard.Dvorak:", () {
	List<Map<String, Object?>> _inputsToExpected = [
      {'input' : inputString, 'from' : KEYBOARD_TYPE.DVORAK, 'to' : KEYBOARD_TYPE.QWERTZ_T1,     'expectedOutput' : 'anihdzujgcvpmlsrxoökf.,bt-ANIHDZUJGCVPMLSRXOÖKF:;BT_1234567890'},
      {'input' : inputString, 'from' : KEYBOARD_TYPE.DVORAK, 'to' : KEYBOARD_TYPE.QWERTY_US_INT, 'expectedOutput' : 'anihdyujgcvpmlsrxo;kf.,bt/ANIHDYUJGCVPMLSRXO:KF><BT?1234567890'},
      {'input' : inputString, 'from' : KEYBOARD_TYPE.DVORAK, 'to' : KEYBOARD_TYPE.DVORAK,        'expectedOutput' : 'abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ1234567890'},
      {'input' : inputString, 'from' : KEYBOARD_TYPE.DVORAK, 'to' : KEYBOARD_TYPE.DVORAK_II_DEU, 'expectedOutput' : 'abchefgdujkzmnopqtsrivwxy#ABCHEFGDUJKZMNOPQTSRIVWXY\'1234567890'},
      {'input' : inputString, 'from' : KEYBOARD_TYPE.DVORAK, 'to' : KEYBOARD_TYPE.DVORAK_I_DEU1, 'expectedOutput' : 'abcdefghijklmnopürstuvwxyzABCDEFGHIJKLMNOPÜRSTUVWXYZ1234567890'},
      {'input' : inputString, 'from' : KEYBOARD_TYPE.DVORAK, 'to' : KEYBOARD_TYPE.DVORAK_I_DEU2, 'expectedOutput' : 'abcdefghijklmnop,rstuvwxyzABCDEFGHIJKLMNOP;RSTUVWXYZ1234567890'},
      {'input' : inputString, 'from' : KEYBOARD_TYPE.DVORAK, 'to' : KEYBOARD_TYPE.DVORAK_I_DEU3, 'expectedOutput' : 'abcdefghijklmnop,rstuvwxyzABCDEFGHIJKLMNOP;RSTUVWXYZ1234567890'},
      {'input' : inputString, 'from' : KEYBOARD_TYPE.DVORAK, 'to' : KEYBOARD_TYPE.COLEMAK,       'expectedOutput' : 'akuhsjlndcv;mirpxyoet.,bg/AKUHSJLNDCV:MIRPXYOET><BG?1234567890'},
      {'input' : inputString, 'from' : KEYBOARD_TYPE.DVORAK, 'to' : KEYBOARD_TYPE.NEO,           'expectedOutput' : 'ubgsakhnoäpqmticöfdre.,zwjUBGSAKHNOÄPQMTICÖFDRE•–ZWJ1234567890'},
      {'input' : inputString, 'from' : KEYBOARD_TYPE.DVORAK, 'to' : KEYBOARD_TYPE.RISTOME,       'expectedOutput' : 'zäduabteigmjüslovwfhn,ßkc.ZÄDUABTEIGMJÜSLOVWFHN;?KC:1234567890'},
      {'input' : inputString, 'from' : KEYBOARD_TYPE.DVORAK, 'to' : KEYBOARD_TYPE.FRA_AZERTY,    'expectedOutput' : 'qnihdyujgcvp.lsrxomkf:,bt;QNIHDYUJGCVP?LSRXOMKF…!BT=àéèê()‘’«»'},
      {'input' : inputString, 'from' : KEYBOARD_TYPE.DVORAK, 'to' : KEYBOARD_TYPE.FRA_BEPO,      'expectedOutput' : 'a\'dci^vt,x.jqruoylnsehgkèfA?DCI!VT;X:JQRUOYLNSEHGKÈF"«»()@+-/*'},
      {'input' : inputString, 'from' : KEYBOARD_TYPE.DVORAK, 'to' : KEYBOARD_TYPE.BONE,          'expectedOutput' : 'cylbiphnoüäwzstavmgre.,öxkCYLBIPHNOÜÄWZSTAVMGRE•–ÖXK1234567890'},
    ];

    for (var elem in _inputsToExpected) {
      test('input: ${elem['input']}, from: ${elem['from']}, to: ${elem['to']}', () {
        var _actual = encodeKeyboard(elem['input'] as String, elem['from'] as KEYBOARD_TYPE, elem['to'] as KEYBOARD_TYPE);
        expect(_actual, elem['expectedOutput']);
      });
    }
  });

  group("Keyboard.Dvorak_II_DEU:", () {
	List<Map<String, Object?>> _inputsToExpected = [
      {'input' : inputString, 'from' : KEYBOARD_TYPE.DVORAK_II_DEU, 'to' : KEYBOARD_TYPE.QWERTZ_T1,     'expectedOutput' : 'anijdzuhfcvämlsrxköog.,btp<yqANIJDZUHFCVÄMLSRXKÖOG:;BTP>YQ1234567890'},
      {'input' : inputString, 'from' : KEYBOARD_TYPE.DVORAK_II_DEU, 'to' : KEYBOARD_TYPE.QWERTY_US_INT, 'expectedOutput' : 'anijdyuhfcv\'mlsrxk;og.,btpzqANIJDYUHFCV"MLSRXK:OG><BTPZQ1234567890'},
      {'input' : inputString, 'from' : KEYBOARD_TYPE.DVORAK_II_DEU, 'to' : KEYBOARD_TYPE.DVORAK,        'expectedOutput' : 'abchefgdujk-mnopqtsrivwxyl;\'ABCHEFGDUJK_MNOPQTSRIVWXYL:"1234567890'},
      {'input' : inputString, 'from' : KEYBOARD_TYPE.DVORAK_II_DEU, 'to' : KEYBOARD_TYPE.DVORAK_II_DEU, 'expectedOutput' : inputString},
      {'input' : inputString, 'from' : KEYBOARD_TYPE.DVORAK_II_DEU, 'to' : KEYBOARD_TYPE.DVORAK_I_DEU1, 'expectedOutput' : 'abchefgdujkßmnopütsrivwxylöäABCHEFGDUJK?MNOPÜTSRIVWXYLÖÄ1234567890'},
      {'input' : inputString, 'from' : KEYBOARD_TYPE.DVORAK_II_DEU, 'to' : KEYBOARD_TYPE.DVORAK_I_DEU2, 'expectedOutput' : 'abchefgdujkßmnop,tsrivwxyl.öABCHEFGDUJK?MNOP;TSRIVWXYL:Ö1234567890'},
      {'input' : inputString, 'from' : KEYBOARD_TYPE.DVORAK_II_DEU, 'to' : KEYBOARD_TYPE.DVORAK_I_DEU3, 'expectedOutput' : 'abchefgdujkßmnop,tsrivwxyl.äABCHEFGDUJK?MNOP;TSRIVWXYL:Ä1234567890'},
      {'input' : inputString, 'from' : KEYBOARD_TYPE.DVORAK_II_DEU, 'to' : KEYBOARD_TYPE.COLEMAK,       'expectedOutput' : 'akunsjlhtcv\'mirpxeoyd.,bg;zqAKUNSJLHTCV"MIRPXEOYD><BG:ZQ1234567890'},
      {'input' : inputString, 'from' : KEYBOARD_TYPE.DVORAK_II_DEU, 'to' : KEYBOARD_TYPE.NEO,           'expectedOutput' : 'ubgnakhseäpymticördfo.,zwqüxUBGNAKHSEÄPYMTICÖRDFO•–ZWQÜX1234567890'},
      {'input' : inputString, 'from' : KEYBOARD_TYPE.DVORAK_II_DEU, 'to' : KEYBOARD_TYPE.RISTOME,       'expectedOutput' : 'zädeabtungmyüslovhfwi,ßkcj<xqZÄDEABTUNGMYÜSLOVHFWI;?KCJ>XQ1234567890'},
      {'input' : inputString, 'from' : KEYBOARD_TYPE.DVORAK_II_DEU, 'to' : KEYBOARD_TYPE.FRA_AZERTY,    'expectedOutput' : 'qnijdyuhfcv/.lsrxkmog:,btp<waQNIJDYUHFCV\\?LSRXKMOG…!BTP>WAàéèê()‘’«»'},
      {'input' : inputString, 'from' : KEYBOARD_TYPE.DVORAK_II_DEU, 'to' : KEYBOARD_TYPE.FRA_BEPO,      'expectedOutput' : 'a\'dti^vcex.mqruoysnl,hgkèjêàbA?DTI!VCEX:MQRUOYSNL;HGKÈJÊÀB"«»()@+-/*'},
      {'input' : inputString, 'from' : KEYBOARD_TYPE.DVORAK_II_DEU, 'to' : KEYBOARD_TYPE.BONE,          'expectedOutput' : 'cylniphbeüäqzstavrgmo.,öxwfjCYLNIPHBEÜÄQZSTAVRGMO•–ÖXWFJ1234567890'},
    ];

    for (var elem in _inputsToExpected) {
      test('input: ${elem['input']}, from: ${elem['from']}, to: ${elem['to']}', () {
        var _actual = encodeKeyboard(elem['input'] as String, elem['from'] as KEYBOARD_TYPE, elem['to'] as KEYBOARD_TYPE);
        expect(_actual, elem['expectedOutput']);
      });
    }
  });

  group("Keyboard.Dvorak_I_DEU1:", () {
	List<Map<String, Object?>> _inputsToExpected = [
	  {'input' : inputString, 'from' : KEYBOARD_TYPE.DVORAK_I_DEU1, 'to' : KEYBOARD_TYPE.QWERTZ_T1,       'expectedOutput' : 'anihdzujgcvpmlsrüoökf.,bt-qyxANIHDZUJGCVPMLSRÜOÖKF:;BT_QYX1234567890'},
      {'input' : inputString, 'from' : KEYBOARD_TYPE.DVORAK_I_DEU1, 'to' : KEYBOARD_TYPE.QWERTY_US_INT, 'expectedOutput' : 'anihdyujgcvpmlsr[o;kf.,bt/qzxANIHDYUJGCVPMLSR{O:KF><BT?QZX1234567890'},
      {'input' : inputString, 'from' : KEYBOARD_TYPE.DVORAK_I_DEU1, 'to' : KEYBOARD_TYPE.DVORAK,        'expectedOutput' : 'abcdefghijklmnop/rstuvwxyz\';qABCDEFGHIJKLMNOP?RSTUVWXYZ":Q1234567890'},
      {'input' : inputString, 'from' : KEYBOARD_TYPE.DVORAK_I_DEU1, 'to' : KEYBOARD_TYPE.DVORAK_II_DEU, 'expectedOutput' : 'abchefgdujkzmnop?tsrivwxy#üöqABCHEFGDUJKZMNOPßTSRIVWXY\'ÜÖQ1234567890'},
      {'input' : inputString, 'from' : KEYBOARD_TYPE.DVORAK_I_DEU1, 'to' : KEYBOARD_TYPE.DVORAK_I_DEU1, 'expectedOutput' : inputString},
      {'input' : inputString, 'from' : KEYBOARD_TYPE.DVORAK_I_DEU1, 'to' : KEYBOARD_TYPE.DVORAK_I_DEU2, 'expectedOutput' : 'abcdefghijklmnopqrstuvwxyzö.,ABCDEFGHIJKLMNOPQRSTUVWXYZÖ:;1234567890'},
      {'input' : inputString, 'from' : KEYBOARD_TYPE.DVORAK_I_DEU1, 'to' : KEYBOARD_TYPE.DVORAK_I_DEU3, 'expectedOutput' : 'abcdefghijklmnopqrstuvwxyzä.,ABCDEFGHIJKLMNOPQRSTUVWXYZÄ:;1234567890'},
      {'input' : inputString, 'from' : KEYBOARD_TYPE.DVORAK_I_DEU1, 'to' : KEYBOARD_TYPE.COLEMAK,       'expectedOutput' : 'akuhsjlndcv;mirp[yoet.,bg/qzxAKUHSJLNDCV:MIRP{YOET><BG?QZX1234567890'},
      {'input' : inputString, 'from' : KEYBOARD_TYPE.DVORAK_I_DEU1, 'to' : KEYBOARD_TYPE.NEO,           'expectedOutput' : 'ubgsakhnoäpqmticßfdre.,zwjxüöUBGSAKHNOÄPQMTICẞFDRE•–ZWJXÜÖ1234567890'},
      {'input' : inputString, 'from' : KEYBOARD_TYPE.DVORAK_I_DEU1, 'to' : KEYBOARD_TYPE.RISTOME,       'expectedOutput' : 'zäduabteigmjüsloöwfhn,ßkc.qxvZÄDUABTEIGMJÜSLOÖWFHN;?KC:QXV1234567890'},
      {'input' : inputString, 'from' : KEYBOARD_TYPE.DVORAK_I_DEU1, 'to' : KEYBOARD_TYPE.FRA_AZERTY,    'expectedOutput' : 'qnihdyujgcvp.lsr-omkf:,bt;awxQNIHDYUJGCVP?LSR–OMKF…!BT=AWXàéèê()‘’«»'},
      {'input' : inputString, 'from' : KEYBOARD_TYPE.DVORAK_I_DEU1, 'to' : KEYBOARD_TYPE.FRA_BEPO,      'expectedOutput' : 'a\'dci^vt,x.jqruozlnsehgkèfbàyA?DCI!VT;X:JQRUOZLNSEHGKÈFBÀY"«»()@+-/*'},
      {'input' : inputString, 'from' : KEYBOARD_TYPE.DVORAK_I_DEU1, 'to' : KEYBOARD_TYPE.BONE,          'expectedOutput' : 'cylbiphnoüäwzstaßmgre.,öxkjfvCYLBIPHNOÜÄWZSTAẞMGRE•–ÖXKJFV1234567890'},
    ];

    for (var elem in _inputsToExpected) {
      test('input: ${elem['input']}, from: ${elem['from']}, to: ${elem['to']}', () {
        var _actual = encodeKeyboard(elem['input'] as String, elem['from'] as KEYBOARD_TYPE, elem['to'] as KEYBOARD_TYPE);
        expect(_actual, elem['expectedOutput']);
      });
    }
  });

  group("Keyboard.Dvorak_I_DEU2:", () {
	List<Map<String, Object?>> _inputsToExpected = [
      {'input' : inputString, 'from' : KEYBOARD_TYPE.DVORAK_I_DEU2, 'to' : KEYBOARD_TYPE.QWERTZ_T1,     'expectedOutput' : 'anihdzujgcvpmlsrüoökf.,bt-eqwANIHDZUJGCVPMLSRÜOÖKF:;BT_EQW1234567890'},
      {'input' : inputString, 'from' : KEYBOARD_TYPE.DVORAK_I_DEU2, 'to' : KEYBOARD_TYPE.QWERTY_US_INT, 'expectedOutput' : 'anihdyujgcvpmlsr[o;kf.,bt/eqwANIHDYUJGCVPMLSR{O:KF><BT?EQW1234567890'},
      {'input' : inputString, 'from' : KEYBOARD_TYPE.DVORAK_I_DEU2, 'to' : KEYBOARD_TYPE.DVORAK,        'expectedOutput' : 'abcdefghijklmnop/rstuvwxyz.\',ABCDEFGHIJKLMNOP?RSTUVWXYZ>"<1234567890'},
      {'input' : inputString, 'from' : KEYBOARD_TYPE.DVORAK_I_DEU2, 'to' : KEYBOARD_TYPE.DVORAK_II_DEU, 'expectedOutput' : 'abchefgdujkzmnop?tsrivwxy#.ü,ABCHEFGDUJKZMNOPßTSRIVWXY\':Ü;1234567890'},
      {'input' : inputString, 'from' : KEYBOARD_TYPE.DVORAK_I_DEU2, 'to' : KEYBOARD_TYPE.DVORAK_I_DEU1, 'expectedOutput' : 'abcdefghijklmnopqrstuvwxyz.ä,ABCDEFGHIJKLMNOPQRSTUVWXYZ:Ä;1234567890'},
      {'input' : inputString, 'from' : KEYBOARD_TYPE.DVORAK_I_DEU2, 'to' : KEYBOARD_TYPE.DVORAK_I_DEU2, 'expectedOutput' : 'abcdefghijklmnopqrstuvwxyzäöüABCDEFGHIJKLMNOPQRSTUVWXYZÄÖÜ1234567890'},
      {'input' : inputString, 'from' : KEYBOARD_TYPE.DVORAK_I_DEU2, 'to' : KEYBOARD_TYPE.DVORAK_I_DEU3, 'expectedOutput' : 'abcdefghijklmnopqrstuvwxyzüäöABCDEFGHIJKLMNOPQRSTUVWXYZÜÄÖ1234567890'},
      {'input' : inputString, 'from' : KEYBOARD_TYPE.DVORAK_I_DEU2, 'to' : KEYBOARD_TYPE.COLEMAK,       'expectedOutput' : 'akuhsjlndcv;mirp[yoet.,bg/fqwAKUHSJLNDCV:MIRP{YOET><BG?FQW1234567890'},
      {'input' : inputString, 'from' : KEYBOARD_TYPE.DVORAK_I_DEU2, 'to' : KEYBOARD_TYPE.NEO,           'expectedOutput' : 'ubgsakhnoäpqmticßfdre.,zwjlxvUBGSAKHNOÄPQMTICẞFDRE•–ZWJLXV1234567890'},
      {'input' : inputString, 'from' : KEYBOARD_TYPE.DVORAK_I_DEU2, 'to' : KEYBOARD_TYPE.RISTOME,       'expectedOutput' : 'zäduabteigmjüsloöwfhn,ßkc.rqpZÄDUABTEIGMJÜSLOÖWFHN;?KC:RQP1234567890'},
      {'input' : inputString, 'from' : KEYBOARD_TYPE.DVORAK_I_DEU2, 'to' : KEYBOARD_TYPE.FRA_AZERTY,    'expectedOutput' : 'qnihdyujgcvp.lsr-omkf:,bt;eazQNIHDYUJGCVP?LSR–OMKF…!BT=EAZàéèê()‘’«»'},
      {'input' : inputString, 'from' : KEYBOARD_TYPE.DVORAK_I_DEU2, 'to' : KEYBOARD_TYPE.FRA_BEPO,      'expectedOutput' : 'a\'dci^vt,x.jqruozlnsehgkèfpbéA?DCI!VT;X:JQRUOZLNSEHGKÈFPBÉ"«»()@+-/*'},
      {'input' : inputString, 'from' : KEYBOARD_TYPE.DVORAK_I_DEU2, 'to' : KEYBOARD_TYPE.BONE,          'expectedOutput' : 'cylbiphnoüäwzstaßmgre.,öxkujdCYLBIPHNOÜÄWZSTAẞMGRE•–ÖXKUJD1234567890'},
    ];

    for (var elem in _inputsToExpected) {
      test('input: ${elem['input']}, from: ${elem['from']}, to: ${elem['to']}', () {
        var _actual = encodeKeyboard(elem['input'] as String, elem['from'] as KEYBOARD_TYPE, elem['to'] as KEYBOARD_TYPE);
        expect(_actual, elem['expectedOutput']);
      });
    }
  });

  group("Keyboard.Dvorak_I_DEU3:", () {
	List<Map<String, Object?>> _inputsToExpected = [
      {'input' : inputString, 'from' : KEYBOARD_TYPE.DVORAK_I_DEU3, 'to' : KEYBOARD_TYPE.QWERTZ_T1,     'expectedOutput' : 'anihdzujgcvpmlsrüoökf.,bt-qweANIHDZUJGCVPMLSRÜOÖKF:;BT_QWE1234567890'},
      {'input' : inputString, 'from' : KEYBOARD_TYPE.DVORAK_I_DEU3, 'to' : KEYBOARD_TYPE.QWERTY_US_INT, 'expectedOutput' : 'anihdyujgcvpmlsr[o;kf.,bt/qweANIHDYUJGCVPMLSR{O:KF><BT?QWE1234567890'},
      {'input' : inputString, 'from' : KEYBOARD_TYPE.DVORAK_I_DEU3, 'to' : KEYBOARD_TYPE.DVORAK,        'expectedOutput' : 'abcdefghijklmnop/rstuvwxyz\',.ABCDEFGHIJKLMNOP?RSTUVWXYZ"<>1234567890'},
      {'input' : inputString, 'from' : KEYBOARD_TYPE.DVORAK_I_DEU3, 'to' : KEYBOARD_TYPE.DVORAK_II_DEU, 'expectedOutput' : 'abchefgdujkzmnop?tsrivwxy#ü,.ABCHEFGDUJKZMNOPßTSRIVWXY\'Ü;:1234567890'},
      {'input' : inputString, 'from' : KEYBOARD_TYPE.DVORAK_I_DEU3, 'to' : KEYBOARD_TYPE.DVORAK_I_DEU1, 'expectedOutput' : 'abcdefghijklmnopqrstuvwxyzä,.ABCDEFGHIJKLMNOPQRSTUVWXYZÄ;:1234567890'},
      {'input' : inputString, 'from' : KEYBOARD_TYPE.DVORAK_I_DEU3, 'to' : KEYBOARD_TYPE.DVORAK_I_DEU2, 'expectedOutput' : 'abcdefghijklmnopqrstuvwxyzöüäABCDEFGHIJKLMNOPQRSTUVWXYZÖÜÄ1234567890'},
      {'input' : inputString, 'from' : KEYBOARD_TYPE.DVORAK_I_DEU3, 'to' : KEYBOARD_TYPE.DVORAK_I_DEU3, 'expectedOutput' : 'abcdefghijklmnopqrstuvwxyzäöüABCDEFGHIJKLMNOPQRSTUVWXYZÄÖÜ1234567890'},
      {'input' : inputString, 'from' : KEYBOARD_TYPE.DVORAK_I_DEU3, 'to' : KEYBOARD_TYPE.COLEMAK,       'expectedOutput' : 'akuhsjlndcv;mirp[yoet.,bg/qwfAKUHSJLNDCV:MIRP{YOET><BG?QWF1234567890'},
      {'input' : inputString, 'from' : KEYBOARD_TYPE.DVORAK_I_DEU3, 'to' : KEYBOARD_TYPE.NEO,           'expectedOutput' : 'ubgsakhnoäpqmticßfdre.,zwjxvlUBGSAKHNOÄPQMTICẞFDRE•–ZWJXVL1234567890'},
      {'input' : inputString, 'from' : KEYBOARD_TYPE.DVORAK_I_DEU3, 'to' : KEYBOARD_TYPE.RISTOME,       'expectedOutput' : 'zäduabteigmjüsloöwfhn,ßkc.qprZÄDUABTEIGMJÜSLOÖWFHN;?KC:QPR1234567890'},
      {'input' : inputString, 'from' : KEYBOARD_TYPE.DVORAK_I_DEU3, 'to' : KEYBOARD_TYPE.FRA_AZERTY,    'expectedOutput' : 'qnihdyujgcvp.lsr-omkf:,bt;azeQNIHDYUJGCVP?LSR–OMKF…!BT=AZEàéèê()‘’«»'},
      {'input' : inputString, 'from' : KEYBOARD_TYPE.DVORAK_I_DEU3, 'to' : KEYBOARD_TYPE.FRA_BEPO,      'expectedOutput' : 'a\'dci^vt,x.jqruozlnsehgkèfbépA?DCI!VT;X:JQRUOZLNSEHGKÈFBÉP"«»()@+-/*'},
      {'input' : inputString, 'from' : KEYBOARD_TYPE.DVORAK_I_DEU3, 'to' : KEYBOARD_TYPE.BONE,          'expectedOutput' : 'cylbiphnoüäwzstaßmgre.,öxkjduCYLBIPHNOÜÄWZSTAẞMGRE•–ÖXKJDU1234567890'},
    ];

    for (var elem in _inputsToExpected) {
      test('input: ${elem['input']}, from: ${elem['from']}, to: ${elem['to']}', () {
        var _actual = encodeKeyboard(elem['input'] as String, elem['from'] as KEYBOARD_TYPE, elem['to'] as KEYBOARD_TYPE);
        expect(_actual, elem['expectedOutput']);
      });
    }
  });

  group("Keyboard.COLEMAK:", () {
	List<Map<String, Object?>> _inputsToExpected = [
      {'input' : inputString, 'from' : KEYBOARD_TYPE.COLEMAK, 'to' : KEYBOARD_TYPE.QWERTZ_T1,     'expectedOutput' : 'abcgkethlznumjörqsdfivwxoyABCGKETHLZNUMJÖRQSDFIVWXOY1234567890'},
      {'input' : inputString, 'from' : KEYBOARD_TYPE.COLEMAK, 'to' : KEYBOARD_TYPE.QWERTY_US_INT, 'expectedOutput' : 'abcgkethlynumj;rqsdfivwxozABCGKETHLYNUMJ:RQSDFIVWXOZ1234567890'},
      {'input' : inputString, 'from' : KEYBOARD_TYPE.COLEMAK, 'to' : KEYBOARD_TYPE.DVORAK,        'expectedOutput' : 'axjit.ydnfbgmhsp\'oeuck,qr;AXJIT>YDNFBGMHSP"OEUCK<QR:1234567890'},
      {'input' : inputString, 'from' : KEYBOARD_TYPE.COLEMAK, 'to' : KEYBOARD_TYPE.DVORAK_II_DEU, 'expectedOutput' : 'axjur.yhnfbgmdspüoeick,qtöAXJUR:YHNFBGMDSPÜOEICK;QTÖ1234567890'},
      {'input' : inputString, 'from' : KEYBOARD_TYPE.COLEMAK, 'to' : KEYBOARD_TYPE.DVORAK_I_DEU1, 'expectedOutput' : 'axjit.ydnfbgmhspäoeuck,üröAXJIT:YDNFBGMHSPÄOEUCK;ÜRÖ1234567890'},
      {'input' : inputString, 'from' : KEYBOARD_TYPE.COLEMAK, 'to' : KEYBOARD_TYPE.DVORAK_I_DEU2, 'expectedOutput' : 'axjitäydnfbgmhspöoeuckü,r.AXJITÄYDNFBGMHSPÖOEUCKÜ;R:1234567890'},
      {'input' : inputString, 'from' : KEYBOARD_TYPE.COLEMAK, 'to' : KEYBOARD_TYPE.DVORAK_I_DEU3, 'expectedOutput' : 'axjitüydnfbgmhspäoeuckö,r.AXJITÜYDNFBGMHSPÄOEUCKÖ;R:1234567890'},
      {'input' : inputString, 'from' : KEYBOARD_TYPE.COLEMAK, 'to' : KEYBOARD_TYPE.COLEMAK,       'expectedOutput' : 'abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ1234567890'},
      {'input' : inputString, 'from' : KEYBOARD_TYPE.COLEMAK, 'to' : KEYBOARD_TYPE.NEO,           'expectedOutput' : 'uzäorlwstkbhmndcxiaegpvöfüUZÄORLWSTKBHMNDCXIAEGPVÖFÜ1234567890'},
      {'input' : inputString, 'from' : KEYBOARD_TYPE.COLEMAK, 'to' : KEYBOARD_TYPE.RISTOME,       'expectedOutput' : 'zkgihrcusbätüefoqlandmpvwxZKGIHRCUSBÄTÜEFOQLANDMPVWX1234567890'},
      {'input' : inputString, 'from' : KEYBOARD_TYPE.COLEMAK, 'to' : KEYBOARD_TYPE.FRA_AZERTY,    'expectedOutput' : 'qbcgkethlynu.jmrasdfivzxowQBCGKETHLYNU?JMRASDFIVZXOWàéèê()‘’«»'},
      {'input' : inputString, 'from' : KEYBOARD_TYPE.COLEMAK, 'to' : KEYBOARD_TYPE.FRA_BEPO,      'expectedOutput' : 'akx,spècr^\'vqtnobuied.éylàAKX;SPÈCR!?VQTNOBUIED:ÉYLÀ"«»()@+-/*'},
      {'input' : inputString, 'from' : KEYBOARD_TYPE.COLEMAK, 'to' : KEYBOARD_TYPE.BONE,          'expectedOutput' : 'cöüoruxbspyhzngajtielädvmfCÖÜORUXBSPYHZNGAJTIELÄDVMF1234567890'},
    ];

    for (var elem in _inputsToExpected) {
      test('input: ${elem['input']}, from: ${elem['from']}, to: ${elem['to']}', () {
        var _actual = encodeKeyboard(elem['input'] as String, elem['from'] as KEYBOARD_TYPE, elem['to'] as KEYBOARD_TYPE);
        expect(_actual, elem['expectedOutput']);
      });
    }
  });

  group("Keyboard.NEO:", () {
	List<Map<String, Object?>> _inputsToExpected = [
      {'input' : inputString, 'from' : KEYBOARD_TYPE.NEO, 'to' : KEYBOARD_TYPE.QWERTZ_T1,     'expectedOutput' : 'dnröfoius-zemjgvpkhlawtqäbcxyDNRÖFOIUS_ZEMJGVPKHLAWTQÄBCXY1234567890'},
      {'input' : inputString, 'from' : KEYBOARD_TYPE.NEO, 'to' : KEYBOARD_TYPE.QWERTY_US_INT, 'expectedOutput' : 'dnr;foius/yemjgvpkhlawtq\'bcxzDNR:FOIUS?YEMJGVPKHLAWTQ"BCXZ1234567890'},
      {'input' : inputString, 'from' : KEYBOARD_TYPE.NEO, 'to' : KEYBOARD_TYPE.DVORAK,        'expectedOutput' : 'ebpsurcgozf.mhikltdna,y\'-xjq;EBPSURCGOZF>MHIKLTDNA<Y"_XJQ:1234567890'},
      {'input' : inputString, 'from' : KEYBOARD_TYPE.NEO, 'to' : KEYBOARD_TYPE.DVORAK_II_DEU, 'expectedOutput' : 'ebpsitcgo#f.mdukzrhna,yülxjqöEBPSITCGO\'F:MDUKZRHNA;YÜLXJQÖ1234567890'},
      {'input' : inputString, 'from' : KEYBOARD_TYPE.NEO, 'to' : KEYBOARD_TYPE.DVORAK_I_DEU1, 'expectedOutput' : 'ebpsurcgozf.mhikltdna,yäßxjüöEBPSURCGOZF:MHIKLTDNA;YÄ?XJÜÖ1234567890'},
      {'input' : inputString, 'from' : KEYBOARD_TYPE.NEO, 'to' : KEYBOARD_TYPE.DVORAK_I_DEU2, 'expectedOutput' : 'ebpsurcgozfämhikltdnaüyößxj,.EBPSURCGOZFÄMHIKLTDNAÜYÖ?XJ;:1234567890'},
      {'input' : inputString, 'from' : KEYBOARD_TYPE.NEO, 'to' : KEYBOARD_TYPE.DVORAK_I_DEU3, 'expectedOutput' : 'ebpsurcgozfümhikltdnaöyäßxj,.EBPSURCGOZFÜMHIKLTDNAÖYÄ?XJ;:1234567890'},
      {'input' : inputString, 'from' : KEYBOARD_TYPE.NEO, 'to' : KEYBOARD_TYPE.COLEMAK,       'expectedOutput' : 'skpotyulr/jfmndv;ehiawgq\'bcxzSKPOTYULR?JFMNDV:EHIAWGQ"BCXZ1234567890'},
      {'input' : inputString, 'from' : KEYBOARD_TYPE.NEO, 'to' : KEYBOARD_TYPE.NEO,           'expectedOutput' : 'abcdefghijklmnopqrstuvwxyzäöüABCDEFGHIJKLMNOPQRSTUVWXYZÄÖÜ1234567890'},
      {'input' : inputString, 'from' : KEYBOARD_TYPE.NEO, 'to' : KEYBOARD_TYPE.RISTOME,       'expectedOutput' : 'aäofnwdtl.brüeimjhuszpcqykgvxAÄOFNWDTL:BRÜEIMJHUSZPCQYKGVX1234567890'},
      {'input' : inputString, 'from' : KEYBOARD_TYPE.NEO, 'to' : KEYBOARD_TYPE.FRA_AZERTY,    'expectedOutput' : 'dnrmfoius;ye.jgvpkhlqzta/bcxwDNRMFOIUS=YE?JGVPKHLQZTA\\BCXWàéèê()‘’«»'},
      {'input' : inputString, 'from' : KEYBOARD_TYPE.NEO, 'to' : KEYBOARD_TYPE.FRA_BEPO,      'expectedOutput' : 'i\'oneldvuf^pqt,.jscraéèbmkxyàI?ONELDVUF!PQT;:JSCRAÉÈBMKXYÀ"«»()@+-/*'},
      {'input' : inputString, 'from' : KEYBOARD_TYPE.NEO, 'to' : KEYBOARD_TYPE.BONE,          'expectedOutput' : 'iyagemlhtkpuznoäwrbscdxjqöüvfIYAGEMLHTKPUZNOÄWRBSCDXJQÖÜVF1234567890'},
    ];

    for (var elem in _inputsToExpected) {
      test('input: ${elem['input']}, from: ${elem['from']}, to: ${elem['to']}', () {
        var _actual = encodeKeyboard(elem['input'] as String, elem['from'] as KEYBOARD_TYPE, elem['to'] as KEYBOARD_TYPE);
        expect(_actual, elem['expectedOutput']);
      });
    }
  });

  group("Keyboard.RISTOME:", () {
	List<Map<String, Object?>> _inputsToExpected = [
      {'input' : inputString, 'from' : KEYBOARD_TYPE.RISTOME, 'to' : KEYBOARD_TYPE.QWERTZ_T1,     'expectedOutput' : 'dztijöckgpbsvfrwqeluhxoyäanümDZTIJÖCKGPBSVFRWQELUHXOYÄANÜM1234567890'},
      {'input' : inputString, 'from' : KEYBOARD_TYPE.RISTOME, 'to' : KEYBOARD_TYPE.QWERTY_US_INT, 'expectedOutput' : 'dytij;ckgpbsvfrwqeluhxoz\'an[mDYTIJ:CKGPBSVFRWQELUHXOZ"AN{M1234567890'},
      {'input' : inputString, 'from' : KEYBOARD_TYPE.RISTOME, 'to' : KEYBOARD_TYPE.DVORAK,        'expectedOutput' : 'efychsjtilxokup,\'.ngdqr;-ab/mEFYCHSJTILXOKUP<">NGDQR:_AB?M1234567890'},
      {'input' : inputString, 'from' : KEYBOARD_TYPE.RISTOME, 'to' : KEYBOARD_TYPE.DVORAK_II_DEU, 'expectedOutput' : 'efycdsjruzxokip,ü.nghqtölab?mEFYCDSJRUZXOKIP;Ü:NGHQTÖLABßM1234567890'},
      {'input' : inputString, 'from' : KEYBOARD_TYPE.RISTOME, 'to' : KEYBOARD_TYPE.DVORAK_I_DEU1, 'expectedOutput' : 'efychsjtilxokup,ä.ngdürößabqmEFYCHSJTILXOKUP;Ä:NGDÜRÖ?ABQM1234567890'},
      {'input' : inputString, 'from' : KEYBOARD_TYPE.RISTOME, 'to' : KEYBOARD_TYPE.DVORAK_I_DEU2, 'expectedOutput' : 'efychsjtilxokupüöängd,r.ßabqmEFYCHSJTILXOKUPÜÖÄNGD;R:?ABQM1234567890'},
      {'input' : inputString, 'from' : KEYBOARD_TYPE.RISTOME, 'to' : KEYBOARD_TYPE.DVORAK_I_DEU3, 'expectedOutput' : 'efychsjtilxokupöäüngd,r.ßabqmEFYCHSJTILXOKUPÖÄÜNGD;R:?ABQM1234567890'},
      {'input' : inputString, 'from' : KEYBOARD_TYPE.RISTOME, 'to' : KEYBOARD_TYPE.COLEMAK,       'expectedOutput' : 'sjgunoced;brvtpwqfilhxyz\'ak[mSJGUNOCED:BRVTPWQFILHXYZ"AK{M1234567890'},
      {'input' : inputString, 'from' : KEYBOARD_TYPE.RISTOME, 'to' : KEYBOARD_TYPE.NEO,           'expectedOutput' : 'akwgndäroqzipecvxlthsöfüyubßmAKWGNDÄROQZIPECVXLTHSÖFÜYUBẞM1234567890'},
      {'input' : inputString, 'from' : KEYBOARD_TYPE.RISTOME, 'to' : KEYBOARD_TYPE.RISTOME,       'expectedOutput' : 'abcdefghijklmnopqrstuvwxyzäöüABCDEFGHIJKLMNOPQRSTUVWXYZÄÖÜ1234567890'},
      {'input' : inputString, 'from' : KEYBOARD_TYPE.RISTOME, 'to' : KEYBOARD_TYPE.FRA_AZERTY,    'expectedOutput' : 'dytijmckgpbsvfrzaeluhxow/qn-.DYTIJMCKGPBSVFRZAELUHXOW\\QN–?àéèê()‘’«»'},
      {'input' : inputString, 'from' : KEYBOARD_TYPE.RISTOME, 'to' : KEYBOARD_TYPE.FRA_BEPO,      'expectedOutput' : 'i^èdtnxs,jku.eoébprvcylàma\'zqI!ÈDTNXS;JKU:EOÉBPRVCYLÀMA?ZQ"«»()@+-/*'},
      {'input' : inputString, 'from' : KEYBOARD_TYPE.RISTOME, 'to' : KEYBOARD_TYPE.BONE,          'expectedOutput' : 'ipxlngürowötäeadjushbvmfqcyßzIPXLNGÜROWÖTÄEADJUSHBVMFQCYẞZ1234567890'},
    ];

    for (var elem in _inputsToExpected) {
      test('input: ${elem['input']}, from: ${elem['from']}, to: ${elem['to']}', () {
        var _actual = encodeKeyboard(elem['input'] as String, elem['from'] as KEYBOARD_TYPE, elem['to'] as KEYBOARD_TYPE);
        expect(_actual, elem['expectedOutput']);
      });
    }
  });

  group("Keyboard.FRA_AZERTY:", () {
	List<Map<String, Object?>> _inputsToExpected = [
      {'input' : inputString, 'from' : KEYBOARD_TYPE.FRA_AZERTY, 'to' : KEYBOARD_TYPE.QWERTZ_T1,     'expectedOutput' : 'qbcdefghijklönoparstuvyxzwQBCDEFGHIJKLÖNOPARSTUVYXZW!"§\$%&/()='},
      {'input' : inputString, 'from' : KEYBOARD_TYPE.FRA_AZERTY, 'to' : KEYBOARD_TYPE.QWERTY_US_INT, 'expectedOutput' : 'qbcdefghijkl;noparstuvzxywQBCDEFGHIJKL:NOPARSTUVZXYW!@#\$%^&*()'},
      {'input' : inputString, 'from' : KEYBOARD_TYPE.FRA_AZERTY, 'to' : KEYBOARD_TYPE.DVORAK,        'expectedOutput' : '\'xje.uidchtnsbrlapoygk;qf,"XJE>UIDCHTNSBRLAPOYGK:QF<!@#\$%^&*()'},
      {'input' : inputString, 'from' : KEYBOARD_TYPE.FRA_AZERTY, 'to' : KEYBOARD_TYPE.DVORAK_II_DEU, 'expectedOutput' : 'üxje.iuhcdrnsbtzapoygköqf,ÜXJE:IUHCDRNSBTZAPOYGKÖQF;!"§\$%&/()='},
      {'input' : inputString, 'from' : KEYBOARD_TYPE.FRA_AZERTY, 'to' : KEYBOARD_TYPE.DVORAK_I_DEU1, 'expectedOutput' : 'äxje.uidchtnsbrlapoygköüf,ÄXJE:UIDCHTNSBRLAPOYGKÖÜF;!"§\$%&/()='},
      {'input' : inputString, 'from' : KEYBOARD_TYPE.FRA_AZERTY, 'to' : KEYBOARD_TYPE.DVORAK_I_DEU2, 'expectedOutput' : 'öxjeäuidchtnsbrlapoygk.,füÖXJEÄUIDCHTNSBRLAPOYGK:;FÜ!"§\$%&/()='},
      {'input' : inputString, 'from' : KEYBOARD_TYPE.FRA_AZERTY, 'to' : KEYBOARD_TYPE.DVORAK_I_DEU3, 'expectedOutput' : 'äxjeüuidchtnsbrlapoygk.,föÄXJEÜUIDCHTNSBRLAPOYGK:;FÖ!"§\$%&/()='},
      {'input' : inputString, 'from' : KEYBOARD_TYPE.FRA_AZERTY, 'to' : KEYBOARD_TYPE.COLEMAK,       'expectedOutput' : 'qbcsftdhuneioky;aprglvzxjwQBCSFTDHUNEIOKY:APRGLVZXJW!@#\$%^&*()'},
      {'input' : inputString, 'from' : KEYBOARD_TYPE.FRA_AZERTY, 'to' : KEYBOARD_TYPE.NEO,           'expectedOutput' : 'xzäaleosgnrtdbfquciwhpüökvXZÄALEOSGNRTDBFQUCIWHPÜÖKV°§ℓ»«\$€„“”'},
      {'input' : inputString, 'from' : KEYBOARD_TYPE.FRA_AZERTY, 'to' : KEYBOARD_TYPE.RISTOME,       'expectedOutput' : 'qkgarniudehsfäwjzolctmxvbpQKGARNIUDEHSFÄWJZOLCTMXVBP!"§\$%&/()='},
      {'input' : inputString, 'from' : KEYBOARD_TYPE.FRA_AZERTY, 'to' : KEYBOARD_TYPE.FRA_AZERTY,    'expectedOutput' : 'abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ1234567890'},
      {'input' : inputString, 'from' : KEYBOARD_TYPE.FRA_AZERTY, 'to' : KEYBOARD_TYPE.FRA_BEPO,      'expectedOutput' : 'bkxipe,cdtsrn\'ljaouèv.ày^éBKXIPE;CDTSRN?LJAOUÈV:ÀY!É1234567890'},
      {'input' : inputString, 'from' : KEYBOARD_TYPE.FRA_AZERTY, 'to' : KEYBOARD_TYPE.BONE,          'expectedOutput' : 'jöüiueoblnrsgymwcatxhäfvpdJÖÜIUEOBLNRSGYMWCATXHÄFVPD°§ℓ»«\$€„“”'},
    ];

    for (var elem in _inputsToExpected) {
      test('input: ${elem['input']}, from: ${elem['from']}, to: ${elem['to']}', () {
        var _actual = encodeKeyboard(elem['input'] as String, elem['from'] as KEYBOARD_TYPE, elem['to'] as KEYBOARD_TYPE);
        expect(_actual, elem['expectedOutput']);
      });
    }
  });

  group("Keyboard.FRA_BEPO:", () {
	List<Map<String, Object?>> _inputsToExpected = [
      {'input' : inputString, 'from' : KEYBOARD_TYPE.FRA_BEPO, 'to' : KEYBOARD_TYPE.QWERTZ_T1,     'expectedOutput' : 'aqhif-,.dpboäöremlkjsu+cxüAQHIF_;:DPBOÄÖREMLKJSU*CXÜ!"§\$%&/()='},
      {'input' : inputString, 'from' : KEYBOARD_TYPE.FRA_BEPO, 'to' : KEYBOARD_TYPE.QWERTY_US_INT, 'expectedOutput' : 'aqhif/,.dpbo\';remlkjsu]cx[AQHIF?<>DPBO":REMLKJSU}CX{!@#\$%^&*()'},
      {'input' : inputString, 'from' : KEYBOARD_TYPE.FRA_BEPO, 'to' : KEYBOARD_TYPE.DVORAK,        'expectedOutput' : 'a\'dcuzwvelxr-sp.mnthog=jq/A"DCUZWVELXR_SP>MNTHOG+JQ?!@#\$%^&*()'},
      {'input' : inputString, 'from' : KEYBOARD_TYPE.FRA_BEPO, 'to' : KEYBOARD_TYPE.DVORAK_II_DEU, 'expectedOutput' : 'aühci#wvezxtlsp.mnrdog/jq?AÜHCI\'WVEZXTLSP:MNRDOG\\JQß!"§\$%&/()='},
      {'input' : inputString, 'from' : KEYBOARD_TYPE.FRA_BEPO, 'to' : KEYBOARD_TYPE.DVORAK_I_DEU1, 'expectedOutput' : 'aädcuzwvelxrßsp.mnthog\\jüqAÄDCUZWVELXR?SP:MNTHOG/JÜQ!"§\$%&/()='},
      {'input' : inputString, 'from' : KEYBOARD_TYPE.FRA_BEPO, 'to' : KEYBOARD_TYPE.DVORAK_I_DEU2, 'expectedOutput' : 'aödcuzwvelxrßspämnthog\\j,qAÖDCUZWVELXR?SPÄMNTHOG/J;Q!"§\$%&/()='},
      {'input' : inputString, 'from' : KEYBOARD_TYPE.FRA_BEPO, 'to' : KEYBOARD_TYPE.DVORAK_I_DEU3, 'expectedOutput' : 'aädcuzwvelxrßspümnthog\\j,qAÄDCUZWVELXR?SPÜMNTHOG/J;Q!"§\$%&/()='},
      {'input' : inputString, 'from' : KEYBOARD_TYPE.FRA_BEPO, 'to' : KEYBOARD_TYPE.COLEMAK,       'expectedOutput' : 'aqhut/,.s;by\'opfmienrl]cx[AQHUT?<>S:BY"OPFMIENRL}CX{!@#\$%^&*()'},
      {'input' : inputString, 'from' : KEYBOARD_TYPE.FRA_BEPO, 'to' : KEYBOARD_TYPE.NEO,           'expectedOutput' : 'uxsgej,.aqzfydclmtrnih´äößUXSGEJ–•AQZFYDCLMTRNIH˜ÄÖẞ°§ℓ»«\$€„“”'},
      {'input' : inputString, 'from' : KEYBOARD_TYPE.FRA_BEPO, 'to' : KEYBOARD_TYPE.RISTOME,       'expectedOutput' : 'zqudn.ß,ajkwyforüshelt+gvöZQUDN:?;AJKWYFORÜSHELT*GVÖ!"§\$%&/()='},
      {'input' : inputString, 'from' : KEYBOARD_TYPE.FRA_BEPO, 'to' : KEYBOARD_TYPE.FRA_AZERTY,    'expectedOutput' : 'qahif;,:dpbo/mre.lkjsu+cx-QAHIF=!…DPBO\\MRE?LKJSU±CX–1234567890'},
      {'input' : inputString, 'from' : KEYBOARD_TYPE.FRA_BEPO, 'to' : KEYBOARD_TYPE.FRA_BEPO,      'expectedOutput' : 'abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ1234567890'},
      {'input' : inputString, 'from' : KEYBOARD_TYPE.FRA_BEPO, 'to' : KEYBOARD_TYPE.BONE,          'expectedOutput' : 'cjblek,.iwömqgauzsrnth´üvßCJBLEK–•IWÖMQGAUZSRNTH˜ÜVẞ°§ℓ»«\$€„“”'},
    ];

    for (var elem in _inputsToExpected) {
      test('input: ${elem['input']}, from: ${elem['from']}, to: ${elem['to']}', () {
        var _actual = encodeKeyboard(elem['input'] as String, elem['from'] as KEYBOARD_TYPE, elem['to'] as KEYBOARD_TYPE);
        expect(_actual, elem['expectedOutput']);
      });
    }
  });

  group("Keyboard.encodeKeyboardNumbers:", () {
    List<Map<String, Object?>> _inputsToExpected = [
      {'input' : '1234567890', 'expectedOutput' : [
        ['keyboard_mode_qwertz_ristome_dvorak', '!"§\$%&/()='],
        ['keyboard_mode_neo', '°§ℓ»«\$€„“”'],
        ['keyboard_mode_neo_3', '¹²³›‹¢¥‚‘’'],
        ['keyboard_mode_neo_5', '₁₂₃♀♂⚥ϰ⟨⟩₀'],
        ['keyboard_mode_neo_6', '¬∨∧⊥∡∥→∞∝∅'],
        ['keyboard_mode_fra_azerty', '&é"\'(-è_çà'],
        ['keyboard_mode_fra_bepo', '"«»()@+-/*'],
        ['keyboard_mode_qwerty_us_int_colemak_dvorak', '!@#\$%^&*()'],
        ['keyboard_mode_iphone_de', '-/:;()€&@"'],
        ['keyboard_mode_iphone_en', r'-/:;()$&@"'],
        ['keyboard_mode_iphone_1', '`|{}?%^*/’'],
        ['keyboard_mode_iphone_2', '[]{}#%^*+='],
        ['keyboard_mode_iphone_3', r'_\|~<>$£¥•'],
        ['keyboard_mode_android_de', '@#€_&-+()/'],
        ['keyboard_mode_android_en', r'@#$_&-+()/'],
        ['keyboard_mode_android_samsung_1', '!@#€%^&*()'],
        ['keyboard_mode_android_samsung_2', '+×÷=/_<>[]'],
        ['keyboard_mode_android_samsung_3', r'`~\|{}$£¥₩'],
        ['keyboard_mode_android_samsung_4', '•∙○●□■♤♡♢♧']
      ]},
    ];

    for (var elem in _inputsToExpected) {
      test('input: ${elem['input']}', () {
        var _actual = encodeKeyboardNumbers(elem['input'] as String);
        expect(_actual, elem['expectedOutput']);
      });
    }
  });

  group("Keyboard.decodeKeyboardNumbers:", () {
    List<Map<String, Object?>> _inputsToExpected = [
      {'input' : '!"§\$%&/()=°§ℓ»«\$€„“”¹²³›‹₵¥‚‘’³♀♂⚥𝛘〈〉𝛐¬∨∧⊥∡∥→∞∝∅"«»()@+-/*', 'expectedOutput' : [
        ['keyboard_mode_qwertz_ristome_dvorak',
          '1234567890 3   4     23       3                 2  89   7 '],
        ['keyboard_mode_neo',
          '  26      1234567890                             54       '],
        ['keyboard_mode_neo_3',
          '                    12345678903                           '],
        ['keyboard_mode_neo_5',
          '                    123       34567890                    '],
        ['keyboard_mode_neo_6',
          '                                      1234567890          '],
        ['keyboard_mode_fra_azerty',
          ' 3   1 5                                        3  5 0 6  '],
        ['keyboard_mode_fra_bepo',
          ' 1    945    32                                 1234567890'],
        ['keyboard_mode_qwerty_us_int_colemak_dvorak',
          '1  457 90      4                                   902   8'],
        ['keyboard_mode_iphone_de',
          ' 0   8256       7                               0  569 12 '],
        ['keyboard_mode_iphone_en',
          ' 0 7 8256      7                                0  569 12 '],
        ['keyboard_mode_iphone_1',
          '    6 9                      0                          98'],
        ['keyboard_mode_iphone_2',
          '    6    0                                            9  8'],
        ['keyboard_mode_iphone_3',
          '   7           7          9                               '],
        ['keyboard_mode_android_de',
          '     5089       3                                  891760 '],
        ['keyboard_mode_android_en',
          '   3 5089      3                                   891760 '],
        ['keyboard_mode_android_samsung_1',
          '1   57 90       4                                  902   8'],
        ['keyboard_mode_android_samsung_2',
          '      5  4                                            1 5 '],
        ['keyboard_mode_android_samsung_3',
          '   7           7          9                               '],
        ['keyboard_mode_android_samsung_4',
          '                                                          ']
      ]},
    ];

    for (var elem in _inputsToExpected) {
      test('input: ${elem['input']}', () {
        var _actual = decodeKeyboardNumbers(elem['input'] as String);
        expect(_actual, elem['expectedOutput']);
      });
    }
  });


  group("Keyboard.corrected keys:", () {
    List<Map<String, Object?>> _inputsToExpected = [
      {'input' : '[]{}', 'from' : KEYBOARD_TYPE.DVORAK, 'to' : KEYBOARD_TYPE.QWERTY_US_INT, 'expectedOutput' : '-=_+'},
      {'input' : '\\|', 'from' : KEYBOARD_TYPE.QWERTY_US_INT, 'to' : KEYBOARD_TYPE.QWERTZ_T1, 'expectedOutput' : '#\''},
      {'input' : '^-–•', 'from' : KEYBOARD_TYPE.NEO, 'to' : KEYBOARD_TYPE.QWERTZ_T1, 'expectedOutput' : '^ß;:'},
      {'input' : '\'#', 'from' : KEYBOARD_TYPE.DVORAK_II_DEU, 'to' : KEYBOARD_TYPE.QWERTZ_T1, 'expectedOutput' : '_-'},
      {'input' : '#\'', 'from' : KEYBOARD_TYPE.QWERTZ_T1, 'to' : KEYBOARD_TYPE.DVORAK_I_DEU2, 'expectedOutput' : '-_'},
      {'input' : '/', 'from' : KEYBOARD_TYPE.DVORAK_II_DEU, 'to' : KEYBOARD_TYPE.QWERTZ_T1, 'expectedOutput' : '+'},
      {'input' : '&/', 'from' : KEYBOARD_TYPE.QWERTZ_T1, 'to' : KEYBOARD_TYPE.DVORAK_II_DEU, 'expectedOutput' : '&/'},
      {'input' : '{[]}~µ', 'from' : KEYBOARD_TYPE.QWERTZ_T1, 'to' : KEYBOARD_TYPE.DVORAK_II_DEU, 'expectedOutput' : '{[]}´µ'},
    ];

    for (var elem in _inputsToExpected) {
      test('input: ${elem['input']}, from: ${elem['from']}, to: ${elem['to']}', () {
        var _actual = encodeKeyboard(elem['input'] as String, elem['from'] as KEYBOARD_TYPE, elem['to'] as KEYBOARD_TYPE);
        expect(_actual, elem['expectedOutput']);
      });
    }
  });

  group("Keyboard.numbers:", () {
    test('encode and decode are inverse', () {
      for (var encoded in encodeKeyboardNumbers('1234567890 .')) {
        var decoded = decodeKeyboardNumbers(encoded[1]).firstWhere((line) => line[0] == encoded[0]);
        expect(decoded[1], '1234567890 .', reason: encoded[0]);
      }
    });

    test('Neo layer 3 and 5', () {
      var encoded = {for (var line in encodeKeyboardNumbers('1234567890')) line[0]: line[1]};
      expect(encoded['keyboard_mode_neo_3'], '¹²³›‹¢¥‚‘’');
      expect(encoded['keyboard_mode_neo_5'], '₁₂₃♀♂⚥ϰ⟨⟩₀');
    });
  });
}
