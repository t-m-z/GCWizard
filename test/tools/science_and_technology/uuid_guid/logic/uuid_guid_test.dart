import 'dart:math';

import "package:flutter_test/flutter_test.dart";
import 'package:gc_wizard/tools/science_and_technology/uuid_guid/logic/uuid_guid.dart';

// Test vectors: https://www.rfc-editor.org/rfc/rfc9562.html#name-test-vectors

Matcher _errorWithKey(String key) => throwsA(isA<FormatException>().having((e) => e.message, 'message', key));

void main() {
  var rfcDate = DateTime.utc(2022, 2, 22, 19, 22, 22);

  group("uuid_guid.uuidGuidDecode.integer:", () {
    List<Map<String, Object?>> _inputsToExpected = [
      {'input' : '', 'expectedOutput' : null},
      {'input' : 'abc', 'expectedOutput' : null},
      {'input' : '8be4df61-93ca-11d2-aa0d-00e098032b8', 'expectedOutput' : null},
      {'input' : '8be4df61-93ca-11d2-aa0d-00e098032b8cc', 'expectedOutput' : null},
      {'input' : '8be4df61-93ca-11d2-aa0d-00e098032b8g', 'expectedOutput' : null},
      {'input' : '{8be4df61-93ca-11d2-aa0d-00e098032b8c', 'expectedOutput' : null},

      {'input' : '00000000-0000-0000-0000-000000000000', 'expectedOutput' : '0'},
      {'input' : 'ffffffff-ffff-ffff-ffff-ffffffffffff', 'expectedOutput' : '340282366920938463463374607431768211455'},
      {'input' : '8be4df61-93ca-11d2-aa0d-00e098032b8c', 'expectedOutput' : '185951065806061208864679216937405983628'},
      {'input' : '8BE4DF61-93CA-11D2-AA0D-00E098032B8C', 'expectedOutput' : '185951065806061208864679216937405983628'},
      {'input' : '8be4df6193ca11d2aa0d00e098032b8c', 'expectedOutput' : '185951065806061208864679216937405983628'},
      {'input' : ' {8BE4DF61-93CA-11D2-AA0D-00E098032B8C} ', 'expectedOutput' : '185951065806061208864679216937405983628'},
      {'input' : '(8be4df61-93ca-11d2-aa0d-00e098032b8c)', 'expectedOutput' : '185951065806061208864679216937405983628'},
      {'input' : 'urn:uuid:8be4df61-93ca-11d2-aa0d-00e098032b8c', 'expectedOutput' : '185951065806061208864679216937405983628'},
    ];

    for (var elem in _inputsToExpected) {
      test('input: ${elem['input']}', () {
        var _actual = uuidGuidDecode(elem['input'] as String);
        expect(_actual?.integer.toString(), elem['expectedOutput']);
      });
    }
  });

  group("uuid_guid.uuidGuidEncode:", () {
    List<Map<String, Object?>> _inputsToExpected = [
      {'input' : '0', 'expectedOutput' : '00000000-0000-0000-0000-000000000000'},
      {'input' : '1', 'expectedOutput' : '00000000-0000-0000-0000-000000000001'},
      {'input' : '185951065806061208864679216937405983628', 'expectedOutput' : '8be4df61-93ca-11d2-aa0d-00e098032b8c'},
      {'input' : '340282366920938463463374607431768211455', 'expectedOutput' : 'ffffffff-ffff-ffff-ffff-ffffffffffff'},
    ];

    for (var elem in _inputsToExpected) {
      test('input: ${elem['input']}', () {
        var _actual = uuidGuidEncode(BigInt.parse(elem['input'] as String));
        expect(_actual.uuid, elem['expectedOutput']);
      });
    }

    for (var input in ['-1', '340282366920938463463374607431768211456']) {
      test('input: $input', () {
        expect(() => uuidGuidEncode(BigInt.parse(input)), _errorWithKey(UUID_GUID_ERROR_INTEGER));
      });
    }
  });

  group("uuid_guid.uuidGuidDecode.variantAndVersion:", () {
    List<Map<String, Object?>> _inputsToExpected = [
      {'input' : '00000000-0000-0000-0000-000000000000', 'variant': UUIDGUIDVariant.NCS, 'version': null},
      {'input' : 'ffffffff-ffff-ffff-ffff-ffffffffffff', 'variant': UUIDGUIDVariant.RESERVED, 'version': null},
      {'input' : '00000000-0000-4000-7000-000000000000', 'variant': UUIDGUIDVariant.NCS, 'version': null},
      {'input' : '00000000-0000-4000-8000-000000000000', 'variant': UUIDGUIDVariant.RFC9562, 'version': 4},
      {'input' : '00000000-0000-4000-b000-000000000000', 'variant': UUIDGUIDVariant.RFC9562, 'version': 4},
      {'input' : '00000000-0000-f000-9000-000000000000', 'variant': UUIDGUIDVariant.RFC9562, 'version': 15},
      {'input' : '00000000-0000-0000-c000-000000000046', 'variant': UUIDGUIDVariant.MICROSOFT, 'version': null},
      {'input' : '00000000-0000-4000-e000-000000000000', 'variant': UUIDGUIDVariant.RESERVED, 'version': null},
    ];

    for (var elem in _inputsToExpected) {
      test('input: ${elem['input']}', () {
        var _actual = uuidGuidDecode(elem['input'] as String)!;
        expect(_actual.variant, elem['variant']);
        expect(_actual.version, elem['version']);
      });
    }

    test('nil and max', () {
      expect(uuidGuidDecode('00000000-0000-0000-0000-000000000000')!.isNil, true);
      expect(uuidGuidDecode('ffffffff-ffff-ffff-ffff-ffffffffffff')!.isMax, true);
    });
  });

  group("uuid_guid.uuidGuidDecode.notations:", () {
    test('8be4df61-93ca-11d2-aa0d-00e098032b8c', () {
      var _actual = uuidGuidDecode('8be4df6193ca11d2aa0d00e098032b8c')!;
      expect(_actual.hex, '8be4df6193ca11d2aa0d00e098032b8c');
      expect(_actual.uuid, '8be4df61-93ca-11d2-aa0d-00e098032b8c');
      expect(_actual.guid, '{8BE4DF61-93CA-11D2-AA0D-00E098032B8C}');
      expect(_actual.urn, 'urn:uuid:8be4df61-93ca-11d2-aa0d-00e098032b8c');
      expect(_actual.guidBytes, '61 df e4 8b ca 93 d2 11 aa 0d 00 e0 98 03 2b 8c');
    });
  });

  group("uuid_guid.uuidGuidDecode.fields:", () {
    List<Map<String, Object?>> _inputsToExpected = [
      {'input' : '8be4df61-93ca-11d2-aa0d-00e098032b8c', 'timestamp': '131329837286874977',
        'date': '1998-12-15 03:02:08.6874977 UTC', 'clock': 10765, 'node': '00:e0:98:03:2b:8c', 'random': false},
      {'input' : 'c232ab00-9414-11ec-b3c8-9f6bdeced846', 'timestamp': '138648505420000000',
        'date': '2022-02-22 19:22:22.0000000 UTC', 'clock': 13256, 'node': '9f:6b:de:ce:d8:46', 'random': true},
      {'input' : '1ec9414c-232a-6b00-b3c8-9f6bdeced846', 'timestamp': '138648505420000000',
        'date': '2022-02-22 19:22:22.0000000 UTC', 'clock': 13256, 'node': '9f:6b:de:ce:d8:46', 'random': true},
      {'input' : '000003e8-9414-21ec-aa01-9f6bdeced846', 'timestamp': '138648502161899520',
        'date': '2022-02-22 19:16:56.1899520 UTC', 'clock': 42, 'node': '9f:6b:de:ce:d8:46', 'random': true},
      {'input' : '00000000-0000-1000-8000-000000000000', 'timestamp': '0',
        'date': '1582-10-15 00:00:00.0000000 UTC', 'clock': 0, 'node': '00:00:00:00:00:00', 'random': false},
      {'input' : '00000000-0000-4000-8000-000000000000', 'timestamp': null,
        'date': null, 'clock': null, 'node': null, 'random': false},
    ];

    for (var elem in _inputsToExpected) {
      test('input: ${elem['input']}', () {
        var _actual = uuidGuidDecode(elem['input'] as String)!;
        expect(_actual.gregorianTimestamp?.toString(), elem['timestamp']);
        expect(_actual.formattedDateTime, elem['date']);
        expect(_actual.clockSequence, elem['clock']);
        expect(_actual.node, elem['node']);
        expect(_actual.isRandomNode, elem['random']);
      });
    }

    test('version 2: domain and local id', () {
      var _actual = uuidGuidDecode('000003e8-9414-21ec-aa01-9f6bdeced846')!;
      expect(_actual.localDomain, 1);
      expect(_actual.localId, 1000);
    });

    test('version 7', () {
      var _actual = uuidGuidDecode('017F22E2-79B0-7CC3-98C4-DC0C0C07398F')!;
      expect(_actual.unixTimestamp, BigInt.from(1645557742000));
      expect(_actual.dateTime, rfcDate);
      expect(_actual.formattedDateTime, '2022-02-22 19:22:22.000 UTC');
      expect(_actual.dataB, 'cc3');
      expect(_actual.dataC, '18c4dc0c0c07398f');
    });

    test('version 3: data blocks', () {
      var _actual = uuidGuidDecode('5df41881-3aed-3515-88a7-2f4a814cf09e')!;
      expect(_actual.dataA, '5df418813aed');
      expect(_actual.dataB, '515');
      expect(_actual.dataC, '08a72f4a814cf09e');
    });
  });

  group("uuid_guid.create:", () {
    test('version 1', () {
      expect(uuidGuidCreateV1(rfcDate, clockSequence: 0x33C8, node: '9F:6B:DE:CE:D8:46').uuid,
          'c232ab00-9414-11ec-b3c8-9f6bdeced846');
    });

    test('version 2', () {
      expect(uuidGuidCreateV2(rfcDate, 1, 1000, clockSequence: 42, node: '9f6bdeced846').uuid,
          '000003e8-9414-21ec-aa01-9f6bdeced846');
    });

    test('version 3', () {
      expect(uuidGuidCreateV3(UUID_GUID_NAMESPACES['DNS']!, 'www.example.com').uuid,
          '5df41881-3aed-3515-88a7-2f4a814cf09e');
    });

    test('version 5', () {
      expect(uuidGuidCreateV5(UUID_GUID_NAMESPACES['DNS']!, 'www.example.com').uuid,
          '2ed6657d-e927-568b-95e1-2665a8aea6a2');
      expect(uuidGuidCreateV5(UUID_GUID_NAMESPACES['URL']!, 'https://gcwizard.net/ä').uuid,
          '2e3fdeda-319b-5f0f-a975-656034504081');
    });

    test('version 6', () {
      expect(uuidGuidCreateV6(rfcDate, clockSequence: 0x33C8, node: '9F-6B-DE-CE-D8-46').uuid,
          '1ec9414c-232a-6b00-b3c8-9f6bdeced846');
    });

    test('version 7', () {
      var _actual = uuidGuidCreateV7(rfcDate);
      expect(_actual.uuid.startsWith('017f22e2-79b0-7'), true);
      expect(_actual.dateTime, rfcDate);
    });

    test('version 8', () {
      expect(uuidGuidCreateV8(customData: '2489E9AD-2EE2-8E00-8EC9-32D5F69181C0').uuid,
          '2489e9ad-2ee2-8e00-8ec9-32d5f69181c0');
      expect(uuidGuidCreateV8(customData: '1234').uuid, '00000000-0000-8000-8000-000000001234');
    });
  });

  group("uuid_guid.create.random:", () {
    var random = Random(42);

    Map<int, UUIDGUIDData Function()> _creators = {
      1: () => uuidGuidCreateV1(rfcDate, random: random),
      2: () => uuidGuidCreateV2(rfcDate, 2, 4294967295, random: random),
      4: () => uuidGuidCreateV4(random: random),
      6: () => uuidGuidCreateV6(rfcDate, random: random),
      7: () => uuidGuidCreateV7(rfcDate, random: random),
      8: () => uuidGuidCreateV8(random: random),
    };

    _creators.forEach((version, create) {
      test('version: $version', () {
        for (var i = 0; i < 200; i++) {
          var _actual = create();
          expect(_actual.version, version);
          expect(_actual.variant, UUIDGUIDVariant.RFC9562);
          expect(uuidGuidDecode(_actual.uuid)!.integer, _actual.integer);
          expect(create().uuid == _actual.uuid, false);

          if ([1, 2, 6].contains(version)) expect(_actual.isRandomNode, true);
          if ([1, 6, 7].contains(version)) expect(_actual.dateTime, rfcDate);
        }
      });
    });
  });

  group("uuid_guid.create.errors:", () {
    test('timestamp', () {
      expect(() => uuidGuidCreateV1(DateTime.utc(1582, 10, 14)), _errorWithKey(UUID_GUID_ERROR_TIMESTAMP));
      expect(() => uuidGuidCreateV6(DateTime.utc(5300)), _errorWithKey(UUID_GUID_ERROR_TIMESTAMP));
      expect(() => uuidGuidCreateV7(DateTime.utc(1969, 12, 31)), _errorWithKey(UUID_GUID_ERROR_TIMESTAMP));
    });

    test('clock sequence', () {
      expect(() => uuidGuidCreateV1(rfcDate, clockSequence: 16384), _errorWithKey(UUID_GUID_ERROR_CLOCKSEQUENCE));
      expect(() => uuidGuidCreateV2(rfcDate, 0, 0, clockSequence: 64), _errorWithKey(UUID_GUID_ERROR_CLOCKSEQUENCE));
      expect(() => uuidGuidCreateV6(rfcDate, clockSequence: -1), _errorWithKey(UUID_GUID_ERROR_CLOCKSEQUENCE));
    });

    test('node', () {
      expect(() => uuidGuidCreateV1(rfcDate, node: '9F:6B:DE'), _errorWithKey(UUID_GUID_ERROR_NODE));
    });

    test('local id', () {
      expect(() => uuidGuidCreateV2(rfcDate, 0, -1), _errorWithKey(UUID_GUID_ERROR_LOCALID));
      expect(() => uuidGuidCreateV2(rfcDate, 0, 4294967296), _errorWithKey(UUID_GUID_ERROR_LOCALID));
    });

    test('namespace', () {
      expect(() => uuidGuidCreateV3('', 'name'), _errorWithKey(UUID_GUID_ERROR_NAMESPACE));
      expect(() => uuidGuidCreateV5('abc', 'name'), _errorWithKey(UUID_GUID_ERROR_NAMESPACE));
    });

    test('custom data', () {
      expect(() => uuidGuidCreateV8(customData: 'xyz'), _errorWithKey(UUID_GUID_ERROR_CUSTOMDATA));
      expect(() => uuidGuidCreateV8(customData: '0' * 33), _errorWithKey(UUID_GUID_ERROR_CUSTOMDATA));
    });
  });
}
