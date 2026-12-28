import 'package:gcw_core/domain/segment_display/segment_display.dart';
import 'package:gcw_core/domain/segment_display/segments.dart';
import 'package:test/test.dart';

void main() {
  group('encodeSegment', () {
    final cases = <(String, SegmentDisplayType, List<List<String>>)>[
      ('', SegmentDisplayType.seven, []),
      (
        'A',
        SegmentDisplayType.seven,
        [
          ['a', 'b', 'c', 'e', 'f', 'g'],
        ],
      ),
      (
        'AB',
        SegmentDisplayType.seven,
        [
          ['a', 'b', 'c', 'e', 'f', 'g'],
          ['c', 'd', 'e', 'f', 'g'],
        ],
      ),
      (
        '1',
        SegmentDisplayType.seven,
        [
          ['b', 'c'],
        ],
      ),
      (
        '.',
        SegmentDisplayType.seven,
        [
          ['dp'],
        ],
      ),
      (
        '..',
        SegmentDisplayType.seven,
        [
          ['dp'],
          ['dp'],
        ],
      ),
      (
        '1.',
        SegmentDisplayType.seven,
        [
          ['b', 'c', 'dp'],
        ],
      ),
      (
        '1..',
        SegmentDisplayType.seven,
        [
          ['b', 'c', 'dp'],
          ['dp'],
        ],
      ),
      (
        '.1.',
        SegmentDisplayType.seven,
        [
          ['dp'],
          ['b', 'c', 'dp'],
        ],
      ),
      (
        '.1..',
        SegmentDisplayType.seven,
        [
          ['dp'],
          ['b', 'c', 'dp'],
          ['dp'],
        ],
      ),
      (
        '..1.',
        SegmentDisplayType.seven,
        [
          ['dp'],
          ['dp'],
          ['b', 'c', 'dp'],
        ],
      ),
      (
        '..1..',
        SegmentDisplayType.seven,
        [
          ['dp'],
          ['dp'],
          ['b', 'c', 'dp'],
          ['dp'],
        ],
      ),
      (
        '11.',
        SegmentDisplayType.seven,
        [
          ['b', 'c'],
          ['b', 'c', 'dp'],
        ],
      ),
      (
        '1.1',
        SegmentDisplayType.seven,
        [
          ['b', 'c', 'dp'],
          ['b', 'c'],
        ],
      ),
      (
        '1.1.',
        SegmentDisplayType.seven,
        [
          ['b', 'c', 'dp'],
          ['b', 'c', 'dp'],
        ],
      ),
      (
        '.1.1.',
        SegmentDisplayType.seven,
        [
          ['dp'],
          ['b', 'c', 'dp'],
          ['b', 'c', 'dp'],
        ],
      ),
      (
        '..1.1.',
        SegmentDisplayType.seven,
        [
          ['dp'],
          ['dp'],
          ['b', 'c', 'dp'],
          ['b', 'c', 'dp'],
        ],
      ),
      (
        '..1.1..',
        SegmentDisplayType.seven,
        [
          ['dp'],
          ['dp'],
          ['b', 'c', 'dp'],
          ['b', 'c', 'dp'],
          ['dp'],
        ],
      ),
      (
        '1..1',
        SegmentDisplayType.seven,
        [
          ['b', 'c', 'dp'],
          ['dp'],
          ['b', 'c'],
        ],
      ),
      (
        '1..1.',
        SegmentDisplayType.seven,
        [
          ['b', 'c', 'dp'],
          ['dp'],
          ['b', 'c', 'dp'],
        ],
      ),
      (
        '1..1..',
        SegmentDisplayType.seven,
        [
          ['b', 'c', 'dp'],
          ['dp'],
          ['b', 'c', 'dp'],
          ['dp'],
        ],
      ),
      (
        '..1..1..',
        SegmentDisplayType.seven,
        [
          ['dp'],
          ['dp'],
          ['b', 'c', 'dp'],
          ['dp'],
          ['b', 'c', 'dp'],
          ['dp'],
        ],
      ),
      (
        '1.11',
        SegmentDisplayType.seven,
        [
          ['b', 'c', 'dp'],
          ['b', 'c'],
          ['b', 'c'],
        ],
      ),
      (
        '1.11.',
        SegmentDisplayType.seven,
        [
          ['b', 'c', 'dp'],
          ['b', 'c'],
          ['b', 'c', 'dp'],
        ],
      ),
      (' ', SegmentDisplayType.seven, [[]]),
      ('  ', SegmentDisplayType.seven, [[], []]),
      (
        ' .',
        SegmentDisplayType.seven,
        [
          ['dp'],
        ],
      ),
      (
        '  .',
        SegmentDisplayType.seven,
        [
          [],
          ['dp'],
        ],
      ),
      (
        '1 1',
        SegmentDisplayType.seven,
        [
          ['b', 'c'],
          [],
          ['b', 'c'],
        ],
      ),
      ('ö', SegmentDisplayType.seven, []),
      (
        'öa',
        SegmentDisplayType.seven,
        [
          ['a', 'b', 'c', 'e', 'f', 'g'],
        ],
      ),
      (
        'ö.',
        SegmentDisplayType.seven,
        [
          ['dp'],
        ],
      ),
      (
        'aö',
        SegmentDisplayType.seven,
        [
          ['a', 'b', 'c', 'e', 'f', 'g'],
        ],
      ),
      (
        '.ö',
        SegmentDisplayType.seven,
        [
          ['dp'],
        ],
      ),
      (
        'aö.',
        SegmentDisplayType.seven,
        [
          ['a', 'b', 'c', 'e', 'f', 'g', 'dp'],
        ],
      ),
      (
        '.öa',
        SegmentDisplayType.seven,
        [
          ['dp'],
          ['a', 'b', 'c', 'e', 'f', 'g'],
        ],
      ),
      (
        'ö.a',
        SegmentDisplayType.seven,
        [
          ['dp'],
          ['a', 'b', 'c', 'e', 'f', 'g'],
        ],
      ),
      (
        'A',
        SegmentDisplayType.seven12345678,
        [
          ['1', '2', '3', '5', '6', '7'],
        ],
      ),
      (
        'AB',
        SegmentDisplayType.seven12345678,
        [
          ['1', '2', '3', '5', '6', '7'],
          ['3', '4', '5', '6', '7'],
        ],
      ),
      (
        '1',
        SegmentDisplayType.seven12345678,
        [
          ['2', '3'],
        ],
      ),
      (
        '2',
        SegmentDisplayType.seven12345678,
        [
          ['1', '2', '4', '5', '7'],
        ],
      ),
      ('/', SegmentDisplayType.seven12345678, []),
      (
        'A',
        SegmentDisplayType.fourteen,
        [
          ['a', 'b', 'c', 'e', 'f', 'g1', 'g2'],
        ],
      ),
      (
        'AB',
        SegmentDisplayType.fourteen,
        [
          ['a', 'b', 'c', 'e', 'f', 'g1', 'g2'],
          ['a', 'b', 'c', 'd', 'g2', 'i', 'l'],
        ],
      ),
      (
        '1',
        SegmentDisplayType.fourteen,
        [
          ['b', 'c', 'j'],
        ],
      ),
      (
        '2',
        SegmentDisplayType.fourteen,
        [
          ['a', 'b', 'd', 'e', 'g1', 'g2'],
        ],
      ),
      (
        '/',
        SegmentDisplayType.fourteen,
        [
          ['j', 'k'],
        ],
      ),
      (
        'A',
        SegmentDisplayType.fourteenHijG1g2Mlk,
        [
          ['a', 'b', 'c', 'e', 'f', 'g1', 'g2'],
        ],
      ),
      (
        'AB',
        SegmentDisplayType.fourteenHijG1g2Mlk,
        [
          ['a', 'b', 'c', 'e', 'f', 'g1', 'g2'],
          ['a', 'b', 'c', 'd', 'g2', 'i', 'l'],
        ],
      ),
      (
        '1',
        SegmentDisplayType.fourteenHijG1g2Mlk,
        [
          ['b', 'c', 'j'],
        ],
      ),
      (
        '2',
        SegmentDisplayType.fourteenHijG1g2Mlk,
        [
          ['a', 'b', 'd', 'e', 'g1', 'g2'],
        ],
      ),
      (
        '/',
        SegmentDisplayType.fourteenHijG1g2Mlk,
        [
          ['j', 'm'],
        ],
      ),
      (
        'A',
        SegmentDisplayType.fourteenPghNjMlk,
        [
          ['a', 'b', 'c', 'e', 'f', 'n', 'j'],
        ],
      ),
      (
        'AB',
        SegmentDisplayType.fourteenPghNjMlk,
        [
          ['a', 'b', 'c', 'e', 'f', 'n', 'j'],
          ['a', 'b', 'c', 'd', 'j', 'g', 'l'],
        ],
      ),
      (
        '1',
        SegmentDisplayType.fourteenPghNjMlk,
        [
          ['b', 'c', 'h'],
        ],
      ),
      (
        '2',
        SegmentDisplayType.fourteenPghNjMlk,
        [
          ['a', 'b', 'd', 'e', 'n', 'j'],
        ],
      ),
      (
        '/',
        SegmentDisplayType.fourteenPghNjMlk,
        [
          ['h', 'm'],
        ],
      ),
      (
        'A',
        SegmentDisplayType.fourteenKmnG1g2Rst,
        [
          ['a', 'b', 'c', 'e', 'f', 'g1', 'g2'],
        ],
      ),
      (
        'AB',
        SegmentDisplayType.fourteenKmnG1g2Rst,
        [
          ['a', 'b', 'c', 'e', 'f', 'g1', 'g2'],
          ['a', 'b', 'c', 'd', 'g2', 'm', 's'],
        ],
      ),
      (
        '1',
        SegmentDisplayType.fourteenKmnG1g2Rst,
        [
          ['b', 'c', 'n'],
        ],
      ),
      (
        '2',
        SegmentDisplayType.fourteenKmnG1g2Rst,
        [
          ['a', 'b', 'd', 'e', 'g1', 'g2'],
        ],
      ),
      (
        '/',
        SegmentDisplayType.fourteenKmnG1g2Rst,
        [
          ['n', 'r'],
        ],
      ),
      (
        'A',
        SegmentDisplayType.fourteenGhjPkNmi,
        [
          ['a', 'b', 'c', 'e', 'f', 'p', 'k'],
        ],
      ),
      (
        'AB',
        SegmentDisplayType.fourteenGhjPkNmi,
        [
          ['a', 'b', 'c', 'e', 'f', 'p', 'k'],
          ['a', 'b', 'c', 'd', 'k', 'h', 'm'],
        ],
      ),
      (
        '1',
        SegmentDisplayType.fourteenGhjPkNmi,
        [
          ['b', 'c', 'j'],
        ],
      ),
      (
        '2',
        SegmentDisplayType.fourteenGhjPkNmi,
        [
          ['a', 'b', 'd', 'e', 'p', 'k'],
        ],
      ),
      (
        '/',
        SegmentDisplayType.fourteenGhjPkNmi,
        [
          ['j', 'n'],
        ],
      ),
      (
        'A',
        SegmentDisplayType.fourteenHjkG1g2Nml,
        [
          ['a', 'b', 'c', 'e', 'f', 'g1', 'g2'],
        ],
      ),
      (
        'AB',
        SegmentDisplayType.fourteenHjkG1g2Nml,
        [
          ['a', 'b', 'c', 'e', 'f', 'g1', 'g2'],
          ['a', 'b', 'c', 'd', 'g2', 'j', 'm'],
        ],
      ),
      (
        '1',
        SegmentDisplayType.fourteenHjkG1g2Nml,
        [
          ['b', 'c', 'k'],
        ],
      ),
      (
        '2',
        SegmentDisplayType.fourteenHjkG1g2Nml,
        [
          ['a', 'b', 'd', 'e', 'g1', 'g2'],
        ],
      ),
      (
        '/',
        SegmentDisplayType.fourteenHjkG1g2Nml,
        [
          ['k', 'n'],
        ],
      ),
      (
        'A',
        SegmentDisplayType.fourteenHjkGmQpn,
        [
          ['a', 'b', 'c', 'e', 'f', 'g', 'm'],
        ],
      ),
      (
        'AB',
        SegmentDisplayType.fourteenHjkGmQpn,
        [
          ['a', 'b', 'c', 'e', 'f', 'g', 'm'],
          ['a', 'b', 'c', 'd', 'm', 'j', 'p'],
        ],
      ),
      (
        '1',
        SegmentDisplayType.fourteenHjkGmQpn,
        [
          ['b', 'c', 'k'],
        ],
      ),
      (
        '2',
        SegmentDisplayType.fourteenHjkGmQpn,
        [
          ['a', 'b', 'd', 'e', 'g', 'm'],
        ],
      ),
      (
        '/',
        SegmentDisplayType.fourteenHjkGmQpn,
        [
          ['k', 'q'],
        ],
      ),
      (
        'A',
        SegmentDisplayType.sixteen,
        [
          ['a1', 'a2', 'b', 'c', 'e', 'f', 'g1', 'g2'],
        ],
      ),
      (
        'AB',
        SegmentDisplayType.sixteen,
        [
          ['a1', 'a2', 'b', 'c', 'e', 'f', 'g1', 'g2'],
          ['a1', 'a2', 'b', 'c', 'd1', 'd2', 'g2', 'i', 'l'],
        ],
      ),
      (
        '1',
        SegmentDisplayType.sixteen,
        [
          ['b', 'c', 'j'],
        ],
      ),
      (
        '2',
        SegmentDisplayType.sixteen,
        [
          ['a1', 'a2', 'b', 'd1', 'd2', 'e', 'g1', 'g2'],
        ],
      ),
      (
        '/',
        SegmentDisplayType.sixteen,
        [
          ['j', 'k'],
        ],
      ),
      (
        'A',
        SegmentDisplayType.sixteenKmnUpTsr,
        [
          ['a', 'b', 'c', 'd', 'g', 'h', 'u', 'p'],
        ],
      ),
      (
        'AB',
        SegmentDisplayType.sixteenKmnUpTsr,
        [
          ['a', 'b', 'c', 'd', 'g', 'h', 'u', 'p'],
          ['a', 'b', 'c', 'd', 'e', 'f', 'p', 'm', 's'],
        ],
      ),
      (
        '1',
        SegmentDisplayType.sixteenKmnUpTsr,
        [
          ['c', 'd', 'n'],
        ],
      ),
      (
        '2',
        SegmentDisplayType.sixteenKmnUpTsr,
        [
          ['a', 'b', 'c', 'e', 'f', 'g', 'u', 'p'],
        ],
      ),
      (
        '/',
        SegmentDisplayType.sixteenKmnUpTsr,
        [
          ['n', 't'],
        ],
      ),
    ];
    for (final (input, type, expected) in cases) {
      test('"$input", ${type.name}', () {
        expect(encodeSegment(input, type).displays, expected);
      });
    }
  });

  group('decodeSegment', () {
    final cases = <(String, SegmentDisplayType, List<List<String>>, String)>[
      ('', SegmentDisplayType.seven, [], ''),
      (
        'bc',
        SegmentDisplayType.seven,
        [
          ['b', 'c'],
        ],
        '1',
      ),
      (
        'bc bc',
        SegmentDisplayType.seven,
        [
          ['b', 'c'],
          ['b', 'c'],
        ],
        '11',
      ),
      (
        'bbcc',
        SegmentDisplayType.seven,
        [
          ['b', 'c'],
        ],
        '1',
      ),
      (
        'cb',
        SegmentDisplayType.seven,
        [
          ['b', 'c'],
        ],
        '1',
      ),
      (
        'ba',
        SegmentDisplayType.seven,
        [
          ['a', 'b'],
        ],
        unknownSegmentCharacter,
      ),
      (
        'a',
        SegmentDisplayType.seven,
        [
          ['a'],
        ],
        unknownSegmentCharacter,
      ),
      (
        'bc a',
        SegmentDisplayType.seven,
        [
          ['b', 'c'],
          ['a'],
        ],
        '1' + unknownSegmentCharacter,
      ),
      (
        'a cb',
        SegmentDisplayType.seven,
        [
          ['a'],
          ['b', 'c'],
        ],
        unknownSegmentCharacter + '1',
      ),
      (
        'a CB',
        SegmentDisplayType.seven,
        [
          ['a'],
          ['b', 'c'],
        ],
        unknownSegmentCharacter + '1',
      ),
      ('z', SegmentDisplayType.seven, [], ''),
      (
        'z bc',
        SegmentDisplayType.seven,
        [
          ['b', 'c'],
        ],
        '1',
      ),
      (
        'bc z',
        SegmentDisplayType.seven,
        [
          ['b', 'c'],
        ],
        '1',
      ),
      (
        'bczbc',
        SegmentDisplayType.seven,
        [
          ['b', 'c'],
          ['b', 'c'],
        ],
        '11',
      ),
      (
        'bczzz zzzbc',
        SegmentDisplayType.seven,
        [
          ['b', 'c'],
          ['b', 'c'],
        ],
        '11',
      ),
      (
        'dp',
        SegmentDisplayType.seven,
        [
          ['dp'],
        ],
        '.',
      ),
      (
        'dpdp',
        SegmentDisplayType.seven,
        [
          ['dp'],
        ],
        '.',
      ),
      (
        'dp dp',
        SegmentDisplayType.seven,
        [
          ['dp'],
          ['dp'],
        ],
        '..',
      ),
      (
        'bcdp',
        SegmentDisplayType.seven,
        [
          ['b', 'c', 'dp'],
        ],
        '1.',
      ),
      (
        'bc dp',
        SegmentDisplayType.seven,
        [
          ['b', 'c'],
          ['dp'],
        ],
        '1.',
      ),
      (
        'bcdp dp',
        SegmentDisplayType.seven,
        [
          ['b', 'c', 'dp'],
          ['dp'],
        ],
        '1..',
      ),
      (
        'dpcb bdpc',
        SegmentDisplayType.seven,
        [
          ['b', 'c', 'dp'],
          ['b', 'c', 'dp'],
        ],
        '1.1.',
      ),
      (
        'dp bc',
        SegmentDisplayType.seven,
        [
          ['dp'],
          ['b', 'c'],
        ],
        '.1',
      ),
      (
        'dp bcdp',
        SegmentDisplayType.seven,
        [
          ['dp'],
          ['b', 'c', 'dp'],
        ],
        '.1.',
      ),
      (
        'dp bcdpdp',
        SegmentDisplayType.seven,
        [
          ['dp'],
          ['b', 'c', 'dp'],
        ],
        '.1.',
      ),
      (
        'dp bcdp dp',
        SegmentDisplayType.seven,
        [
          ['dp'],
          ['b', 'c', 'dp'],
          ['dp'],
        ],
        '.1..',
      ),
      (
        '23 12457',
        SegmentDisplayType.seven12345678,
        [
          ['b', 'c'],
          ['a', 'b', 'd', 'e', 'g'],
        ],
        '12',
      ),
      (
        '23 12457',
        SegmentDisplayType.sevenAuto,
        [
          ['b', 'c'],
          ['a', 'b', 'd', 'e', 'g'],
        ],
        '12',
      ),
      (
        'cb',
        SegmentDisplayType.sevenAuto,
        [
          ['b', 'c'],
        ],
        '1',
      ),
      (
        '123567',
        SegmentDisplayType.seven12345678,
        [
          ['a', 'b', 'c', 'e', 'f', 'g'],
        ],
        'A',
      ),
      (
        '123567 34567',
        SegmentDisplayType.seven12345678,
        [
          ['a', 'b', 'c', 'e', 'f', 'g'],
          ['c', 'd', 'e', 'f', 'g'],
        ],
        'AB',
      ),
      (
        '23',
        SegmentDisplayType.seven12345678,
        [
          ['b', 'c'],
        ],
        '1',
      ),
      (
        '12457',
        SegmentDisplayType.seven12345678,
        [
          ['a', 'b', 'd', 'e', 'g'],
        ],
        '2',
      ),
      (
        'abcefg1g2',
        SegmentDisplayType.fourteen,
        [
          ['a', 'b', 'c', 'e', 'f', 'g1', 'g2'],
        ],
        'A',
      ),
      (
        'abcefg1g2 abcdg2il',
        SegmentDisplayType.fourteen,
        [
          ['a', 'b', 'c', 'e', 'f', 'g1', 'g2'],
          ['a', 'b', 'c', 'd', 'g2', 'i', 'l'],
        ],
        'AB',
      ),
      (
        'bcj',
        SegmentDisplayType.fourteen,
        [
          ['b', 'c', 'j'],
        ],
        '1',
      ),
      (
        'abdeg1g2',
        SegmentDisplayType.fourteen,
        [
          ['a', 'b', 'd', 'e', 'g1', 'g2'],
        ],
        '2',
      ),
      (
        'jk',
        SegmentDisplayType.fourteen,
        [
          ['j', 'k'],
        ],
        '/',
      ),
      (
        'abcefg1g2',
        SegmentDisplayType.fourteenHijG1g2Mlk,
        [
          ['a', 'b', 'c', 'e', 'f', 'g1', 'g2'],
        ],
        'A',
      ),
      (
        'abcefg1g2 abcdg2il',
        SegmentDisplayType.fourteenHijG1g2Mlk,
        [
          ['a', 'b', 'c', 'e', 'f', 'g1', 'g2'],
          ['a', 'b', 'c', 'd', 'g2', 'i', 'l'],
        ],
        'AB',
      ),
      (
        'bcj',
        SegmentDisplayType.fourteenHijG1g2Mlk,
        [
          ['b', 'c', 'j'],
        ],
        '1',
      ),
      (
        'abdeg1g2',
        SegmentDisplayType.fourteenHijG1g2Mlk,
        [
          ['a', 'b', 'd', 'e', 'g1', 'g2'],
        ],
        '2',
      ),
      (
        'jm',
        SegmentDisplayType.fourteenHijG1g2Mlk,
        [
          ['j', 'k'],
        ],
        '/',
      ),
      (
        'abcefnj',
        SegmentDisplayType.fourteenPghNjMlk,
        [
          ['a', 'b', 'c', 'e', 'f', 'g1', 'g2'],
        ],
        'A',
      ),
      (
        'abcefnj abcdjgl',
        SegmentDisplayType.fourteenPghNjMlk,
        [
          ['a', 'b', 'c', 'e', 'f', 'g1', 'g2'],
          ['a', 'b', 'c', 'd', 'g2', 'i', 'l'],
        ],
        'AB',
      ),
      (
        'bch',
        SegmentDisplayType.fourteenPghNjMlk,
        [
          ['b', 'c', 'j'],
        ],
        '1',
      ),
      (
        'abdenj',
        SegmentDisplayType.fourteenPghNjMlk,
        [
          ['a', 'b', 'd', 'e', 'g1', 'g2'],
        ],
        '2',
      ),
      (
        'hm',
        SegmentDisplayType.fourteenPghNjMlk,
        [
          ['j', 'k'],
        ],
        '/',
      ),
      (
        'abcefg1g2',
        SegmentDisplayType.fourteenKmnG1g2Rst,
        [
          ['a', 'b', 'c', 'e', 'f', 'g1', 'g2'],
        ],
        'A',
      ),
      (
        'abcefg1g2 abcdg2ms',
        SegmentDisplayType.fourteenKmnG1g2Rst,
        [
          ['a', 'b', 'c', 'e', 'f', 'g1', 'g2'],
          ['a', 'b', 'c', 'd', 'g2', 'i', 'l'],
        ],
        'AB',
      ),
      (
        'bcn',
        SegmentDisplayType.fourteenKmnG1g2Rst,
        [
          ['b', 'c', 'j'],
        ],
        '1',
      ),
      (
        'abdeg1g2',
        SegmentDisplayType.fourteenKmnG1g2Rst,
        [
          ['a', 'b', 'd', 'e', 'g1', 'g2'],
        ],
        '2',
      ),
      (
        'nr',
        SegmentDisplayType.fourteenKmnG1g2Rst,
        [
          ['j', 'k'],
        ],
        '/',
      ),
      (
        'abcefpk',
        SegmentDisplayType.fourteenGhjPkNmi,
        [
          ['a', 'b', 'c', 'e', 'f', 'g1', 'g2'],
        ],
        'A',
      ),
      (
        'abcefpk abcdkhm',
        SegmentDisplayType.fourteenGhjPkNmi,
        [
          ['a', 'b', 'c', 'e', 'f', 'g1', 'g2'],
          ['a', 'b', 'c', 'd', 'g2', 'i', 'l'],
        ],
        'AB',
      ),
      (
        'bcj',
        SegmentDisplayType.fourteenGhjPkNmi,
        [
          ['b', 'c', 'j'],
        ],
        '1',
      ),
      (
        'abdepk',
        SegmentDisplayType.fourteenGhjPkNmi,
        [
          ['a', 'b', 'd', 'e', 'g1', 'g2'],
        ],
        '2',
      ),
      (
        'jn',
        SegmentDisplayType.fourteenGhjPkNmi,
        [
          ['j', 'k'],
        ],
        '/',
      ),
      (
        'abcefg1g2',
        SegmentDisplayType.fourteenHjkG1g2Nml,
        [
          ['a', 'b', 'c', 'e', 'f', 'g1', 'g2'],
        ],
        'A',
      ),
      (
        'abcefg1g2 abcdg2jm',
        SegmentDisplayType.fourteenHjkG1g2Nml,
        [
          ['a', 'b', 'c', 'e', 'f', 'g1', 'g2'],
          ['a', 'b', 'c', 'd', 'g2', 'i', 'l'],
        ],
        'AB',
      ),
      (
        'bck',
        SegmentDisplayType.fourteenHjkG1g2Nml,
        [
          ['b', 'c', 'j'],
        ],
        '1',
      ),
      (
        'abdeg1g2',
        SegmentDisplayType.fourteenHjkG1g2Nml,
        [
          ['a', 'b', 'd', 'e', 'g1', 'g2'],
        ],
        '2',
      ),
      (
        'kn',
        SegmentDisplayType.fourteenHjkG1g2Nml,
        [
          ['j', 'k'],
        ],
        '/',
      ),
      (
        'abcefgm',
        SegmentDisplayType.fourteenHjkGmQpn,
        [
          ['a', 'b', 'c', 'e', 'f', 'g1', 'g2'],
        ],
        'A',
      ),
      (
        'abcefgm abcdmjp',
        SegmentDisplayType.fourteenHjkGmQpn,
        [
          ['a', 'b', 'c', 'e', 'f', 'g1', 'g2'],
          ['a', 'b', 'c', 'd', 'g2', 'i', 'l'],
        ],
        'AB',
      ),
      (
        'bck',
        SegmentDisplayType.fourteenHjkGmQpn,
        [
          ['b', 'c', 'j'],
        ],
        '1',
      ),
      (
        'abdegm',
        SegmentDisplayType.fourteenHjkGmQpn,
        [
          ['a', 'b', 'd', 'e', 'g1', 'g2'],
        ],
        '2',
      ),
      (
        'kq',
        SegmentDisplayType.fourteenHjkGmQpn,
        [
          ['j', 'k'],
        ],
        '/',
      ),
      (
        'abcefg1g2 abcdg2il',
        SegmentDisplayType.fourteenAuto,
        [
          ['a', 'b', 'c', 'e', 'f', 'g1', 'g2'],
          ['a', 'b', 'c', 'd', 'g2', 'i', 'l'],
        ],
        'AB',
      ),
      (
        'abcefnj abcdjgl',
        SegmentDisplayType.fourteenAuto,
        [
          ['a', 'b', 'c', 'e', 'f', 'g1', 'g2'],
          ['a', 'b', 'c', 'd', 'g2', 'i', 'l'],
        ],
        'AB',
      ),
      (
        'abcefg1g2 abcdg2ms',
        SegmentDisplayType.fourteenAuto,
        [
          ['a', 'b', 'c', 'e', 'f', 'g1', 'g2'],
          ['a', 'b', 'c', 'd', 'g2', 'i', 'l'],
        ],
        'AB',
      ),
      (
        'a1',
        SegmentDisplayType.sixteen,
        [
          ['a1'],
        ],
        unknownSegmentCharacter,
      ),
      (
        'a1a1',
        SegmentDisplayType.sixteen,
        [
          ['a1'],
        ],
        unknownSegmentCharacter,
      ),
      (
        'ba1a2c',
        SegmentDisplayType.sixteen,
        [
          ['a1', 'a2', 'b', 'c'],
        ],
        '7',
      ),
      ('b1', SegmentDisplayType.sixteen, [], ''),
      (
        'a1 b1',
        SegmentDisplayType.sixteen,
        [
          ['a1'],
        ],
        unknownSegmentCharacter,
      ),
      (
        'a1 b1a2',
        SegmentDisplayType.sixteen,
        [
          ['a1'],
          ['a2'],
        ],
        unknownSegmentCharacter * 2,
      ),
      ('a3', SegmentDisplayType.sixteen, [], ''),
      ('b1a', SegmentDisplayType.sixteen, [], ''),
      ('1a', SegmentDisplayType.sixteen, [], ''),
      (
        '1a1',
        SegmentDisplayType.sixteen,
        [
          ['a1'],
        ],
        unknownSegmentCharacter,
      ),
      (
        'abcdghup',
        SegmentDisplayType.sixteenKmnUpTsr,
        [
          ['a1', 'a2', 'b', 'c', 'e', 'f', 'g1', 'g2'],
        ],
        'A',
      ),
      (
        'abcdghup abcdefpms',
        SegmentDisplayType.sixteenKmnUpTsr,
        [
          ['a1', 'a2', 'b', 'c', 'e', 'f', 'g1', 'g2'],
          ['a1', 'a2', 'b', 'c', 'd1', 'd2', 'g2', 'i', 'l'],
        ],
        'AB',
      ),
      (
        'cdn',
        SegmentDisplayType.sixteenKmnUpTsr,
        [
          ['b', 'c', 'j'],
        ],
        '1',
      ),
      (
        'abcefgup',
        SegmentDisplayType.sixteenKmnUpTsr,
        [
          ['a1', 'a2', 'b', 'd1', 'd2', 'e', 'g1', 'g2'],
        ],
        '2',
      ),
      (
        'nt',
        SegmentDisplayType.sixteenKmnUpTsr,
        [
          ['j', 'k'],
        ],
        '/',
      ),
      (
        'cdn',
        SegmentDisplayType.sixteenKmnUpTsr,
        [
          ['b', 'c', 'j'],
        ],
        '1',
      ),
      (
        'abcdghup',
        SegmentDisplayType.sixteenAuto,
        [
          ['a1', 'a2', 'b', 'c', 'e', 'f', 'g1', 'g2'],
        ],
        'A',
      ),
      (
        'ba1a2c',
        SegmentDisplayType.sixteenAuto,
        [
          ['a1', 'a2', 'b', 'c'],
        ],
        '7',
      ),
      (
        'cdn',
        SegmentDisplayType.sixteenAuto,
        [
          ['b', 'c', 'j'],
        ],
        '1',
      ),
    ];
    for (final (input, type, displays, text) in cases) {
      test('"$input", ${type.name}', () {
        final result = decodeSegment(input, type);
        expect(result.displays, displays);
        expect(result.text, text);
      });
    }
  });

  group('mapToVariant', () {
    test('übersetzt in die Beschriftung der Anzeige', () {
      const segments = Segments([
        ['b', 'c', 'dp'],
        ['a'],
      ]);
      expect(
        mapToVariant(segments, SegmentDisplayType.seven12345678).displays,
        [
          ['2', '3', '8'],
          ['1'],
        ],
      );
    });

    test('Grundbeschriftung und Auto bleiben unverändert', () {
      final segments = encodeSegment('GC 4.0', SegmentDisplayType.sixteen);
      for (final type in [
        SegmentDisplayType.sixteen,
        SegmentDisplayType.sixteenAuto,
      ]) {
        expect(mapToVariant(segments, type), same(segments));
      }
    });

    for (final type in SegmentDisplayType.values) {
      if (type.isAuto) continue;
      test('${type.name}: Rückweg über decodeSegment', () {
        final segments = encodeSegment('GC 42', type.base);
        final mapped = mapToVariant(segments, type);
        // Die leere Anzeige des Leerzeichens geht beim Lesen verloren.
        expect(decodeSegment(mapped.names.join(' '), type).text, 'GC42');
      });
    }
  });

  test('Zeichentabellen: Segmente gehören zur Bauart', () {
    for (final type in SegmentDisplayType.values) {
      if (type != type.base) continue;
      for (var code = 0x20; code < 0x100; code++) {
        final character = String.fromCharCode(code);
        final names = encodeSegment(character, type).names.join(' ');
        if (names.isEmpty) continue;
        final text = decodeSegment(names, type).text;
        expect(text, isNot(contains(unknownSegmentCharacter)));
      }
    }
  });
}
