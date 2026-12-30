import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:gc_wizard/tools/general_tools/gcwizardscript/logic/gcwizard_script.dart';
import 'package:latlong2/latlong.dart';

Future<GCWizardScriptOutput> _run(String code, [ScriptState? state]) =>
    GCWizardScriptInterpretScript(code, '', const LatLng(0.0, 0.0), state);

// Spaces between the columns are not the subject here.
String _words(String text) => text.replaceAll(RegExp(r'\s+'), ' ').trim();

void main() {
  group('gcwizard_script.fixes:', () {
    const inputsToExpected = [
    {'code': 'REM https://www.geocaching.com/geocache/GC98G??\nfor z = 1 to 9\n for a = 1 to 9\n  for h = 1 to 9\n   for l = 0 to 9\n    c = 0\n    u = z*1000 + a*100 + h*10 + l\n    v = a*1000 + h*100 + z*10 + l\n    w = h*1000 + a*100 + z*10 + l\n    e=sqrt(u)\n    f=sqrt(v)\n    g=sqrt(w)\n    k = frac(e)\n    i = frac(f)\n    j = frac(g)\n    if k=0 then c=c+1\n    endif\n    if i=0 then c=c+1\n    endif\n    if j=0 then c=c+1\n    endif\n    if c=3 then print z,a,h,l\n    endif\n   next\n  next\n next\nnext\nend\n', 'expectedOutput': '1       2       9       6'},
    {'code': 'a="HALLO"\nprint rot13(a)', 'expectedOutput': 'UNYYB'},
    {'code': 'a="HALLO123"\nprint rot18(a)', 'expectedOutput': 'UNYYB678'},
    {'code': 'FOR I=1 TO 3\nFOR J=1 TO 3\nIF J=2 THEN\nBREAK\nENDIF\nPRINT I,J\nNEXT\nNEXT\nPRINT "e"', 'expectedOutput': '1       1\n2       1\n3       1\ne'},
    {'code': 'FOR I=1 TO 3\nFOR J=1 TO 3\nIF J=2 THEN\nCONTINUE\nENDIF\nPRINT I,J\nNEXT\nNEXT', 'expectedOutput': '1       1\n1       3\n2       1\n2       3\n3       1\n3       3'},
    {'code': 'I=0\nWHILE I<3\nI=I+1\nFOR J=1 TO 2\nNEXT\nIF I=2 THEN\nBREAK\nENDIF\nPRINT I\nWEND\nPRINT "e"', 'expectedOutput': '1\ne'},
    {'code': 'I=0\nWHILE I<4\nI=I+1\nIF I=2 THEN\nCONTINUE\nENDIF\nPRINT I\nWEND', 'expectedOutput': '1\n3\n4'},
    {'code': 'I=0\nREPEAT\nI=I+1\nJ=0\nREPEAT\nJ=J+1\nIF J=2 THEN\nBREAK\nENDIF\nPRINT I,J\nUNTIL J=5\nUNTIL I=3\nPRINT "e"', 'expectedOutput': '1       1\n2       1\n3       1\ne'},
    {'code': 'FOR I=1 TO 3\nSWITCH I\nCASE 1\nPRINT "a"\nBREAK\nCASE 2\nPRINT "b"\nBREAK\nDEFAULT\nPRINT "c"\nENDSWITCH\nNEXT\nPRINT "e"', 'expectedOutput': 'a\nb\nc\ne'},
    {'code': 'FOR I=1 TO 3\nIF I=1 THEN\nPRINT "x"\nELSEIF I=2 THEN\nIF I=5 THEN\nPRINT 1\nELSEIF I=2 THEN\nPRINT "y"\nENDIF\nELSE\nPRINT "z"\nENDIF\nNEXT', 'expectedOutput': 'x\ny\nz'},
    {'code': 'I=5\nIF I=1 THEN\nIF I=5 THEN\nPRINT 1\nELSEIF I=2 THEN\nPRINT "y"\nENDIF \nELSE\nPRINT "z"\nENDIF', 'expectedOutput': 'z'},
    {'code': 'FOR I=1 TO 1 STEP -1\nPRINT I\nNEXT', 'expectedOutput': '1'},
    {'code': 'FOR I=5 TO 1 STEP -2\nPRINT I\nNEXT', 'expectedOutput': '5\n3\n1'},
    {'code': 'FOR I=1 TO 5 STEP -1\nPRINT I\nNEXT\nPRINT "e"', 'expectedOutput': 'e'},
    {'code': 'FOR I=3 TO 1\nFOR J=1 TO 2\nPRINT J\nNEXT\nNEXT\nPRINT "e"', 'expectedOutput': 'e'},
    {'code': 'WHILE 1\nPRINT 1\nBREAK\nWEND\nPRINT 2', 'expectedOutput': '1\n2'},
    {'code': 'REPEAT\nPRINT 1\nUNTIL 1', 'expectedOutput': '1'},
    {'code': 'IF "a"<="b" THEN\nPRINT "k"\nENDIF\nIF "b">"a" THEN\nPRINT "g"\nENDIF', 'expectedOutput': 'k\ng'},
    {'code': 'DATA "Hallo Welt", ab, 5\nREAD A, B, C\nPRINT A; B; C', 'expectedOutput': 'Hallo Welt AB 5'},
    {'code': 'PRINT ROUND(5,2)', 'expectedOutput': '5.0'},
    {'code': 'NEWFILE\nWRITETOFILE("abc")\nWRITETOFILE("de")\nPRINT READFROMFILE(0,0)\nPRINT READFROMFILE(0,-1)\nPRINT EOF()', 'expectedOutput': 'abc\nde\n1'},
    ];

    for (var elem in inputsToExpected) {
      test('code: ${elem['code']}', () async {
        var _actual = await _run(elem['code']!).timeout(const Duration(seconds: 20));
        expect(_words(_actual.STDOUT), _words(elem['expectedOutput']!));
        expect(_actual.ErrorMessage, '');
      });
    }

    test('STEP 0 is an error, not an endless loop', () async {
      var _actual = await _run('FOR I=1 TO 2 STEP 0\nNEXT');
      expect(_actual.ErrorMessage, isNotEmpty);
    });

    test('an opened file keeps its last byte', () async {
      const code = 'OPENFILE\nWHILE EOF()=0\nPRINT READFROMFILE(1,-1)\nWEND';
      var _actual = await _run(code);
      _actual.continueState!.addFile(Uint8List.fromList([65, 66, 67]));
      _actual = await _run(code, _actual.continueState);
      expect(_words(_actual.STDOUT), '65 66 67');
    });
  });
}
