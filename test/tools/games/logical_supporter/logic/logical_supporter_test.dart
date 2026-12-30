import "package:flutter_test/flutter_test.dart";
import 'package:gc_wizard/tools/games/logical_supporter/logic/logical_supporter.dart';

void main() {
  group("logical_supporter.setValues:", () {
    List<Map<String, Object?>> _inputsToExpected = [
      {'categoriesCount': 4, 'itemsCount': 4, 'setValues': [[1, 5, Logical.plusValue], [1, 9, Logical.plusValue]],
        'expectedValidOutput' : true,
        'expectedOutput' : '[[[,,,,][,,,,][,,,,][,,,,]][[,,,,][,,,,][,,,,][,,,,]][[,,,,][,,,,][,,,,][,,,,]]][[[,-1,,][-11-1-1][,-1,,][,-1,,]][[,-1,,][-11-1-1][,-1,,][,-1,,]]][[[,-1,,][-11-1-1][,-1,,][,-1,,]]]',
      },
      {'categoriesCount': 4, 'itemsCount': 4, 'setValues': [[1, 5, Logical.plusValue], [1, 2, Logical.plusValue]],
        'expectedValidOutput' : true,
        'expectedOutput' : '[[[,-1,,][,-1,,][-11-1-1][,-1,,]][[,,,,][,,,,][,,,,][,,,,]][[,-1,,][,-1,,][-11-1-1][,-1,,]]][[[,-1,,][-11-1-1][,-1,,][,-1,,]][[,,,,][,,,,][,,,,][,,,,]]][[[,,,,][,,,,][,,,,][,,,,]]]',
      },
      {'categoriesCount': 4, 'itemsCount': 4, 'setValues': [[1, 5, Logical.plusValue], [1, 3, Logical.minusValue]],
        'expectedValidOutput' : true,
        'expectedOutput' : '[[[,,,,][,,,,][,,,,][,-1,,]][[,,,,][,,,,][,,,,][,,,,]][[,,,,][,,,,][,,,,][,-1,,]]][[[,-1,,][-11-1-1][,-1,,][,-1,,]][[,,,,][,,,,][,,,,][,,,,]]][[[,,,,][,,,,][,,,,][,,,,]]]',
      },
      {'categoriesCount': 4, 'itemsCount': 4, 'setValues': [[1, 5, Logical.plusValue], [5, 5, Logical.plusValue]],
        'expectedValidOutput' : true,
        'expectedOutput' : '[[[,,,,][,,,,][,,,,][,,,,]][[,,,,][,,,,][,,,,][,,,,]][[,,,,][,,,,][,,,,][,,,,]]][[[,-1,,][-11-1-1][,-1,,][,-1,,]][[,-1,,][-11-1-1][,-1,,][,-1,,]]][[[,-1,,][-11-1-1][,-1,,][,-1,,]]]',
      },
      {'categoriesCount': 4, 'itemsCount': 4, 'setValues': [[1, 5, Logical.plusValue], [1, 6, Logical.plusValue]],
        'expectedValidOutput' : false,
        'expectedOutput' : '[[[,,,,][,,,,][,,,,][,,,,]][[,,,,][,,,,][,,,,][,,,,]][[,,,,][,,,,][,,,,][,,,,]]][[[,,,,][,1,,][,,,,][,,,,]][[,,,,][,,,,][,,,,][,,,,]]][[[,,,,][,,,,][,,,,][,,,,]]]',
      },
    ];

    for (var elem in _inputsToExpected) {
      test('categoriesCount: ${elem['categoriesCount']} itemsCount: ${elem['itemsCount']}  setValues: ${elem['setValues']}', () {

        var _actual = Logical(elem['categoriesCount'] as int, elem['itemsCount'] as int);
        var valid = true;
        for (var e in (elem['setValues'] as List<List<int>>)) {
          valid &= _actual.setValue(e[0], e[1], e[2], LogicalFillType.USER_FILLED);
        }
        expect(valid, elem['expectedValidOutput']);

        expect(_actual.blocksToString(), elem['expectedOutput']);
      });
    }
  });

  group("logical_supporter.json:", () {
    for (var itemsCount in [5, 12]) {
      test('itemsCount: $itemsCount', () {
        var logical = Logical(3, itemsCount);
        logical.setValue(itemsCount - 1, itemsCount - 2, Logical.plusValue, LogicalFillType.USER_FILLED);
        logical.setValue(itemsCount + 1, itemsCount - 1, Logical.minusValue, LogicalFillType.USER_FILLED);

        var _actual = Logical.parseJson(logical.toJson()!);
        expect(_actual.state, LogicalState.Ok);
        expect(_actual.blocksToString(), logical.blocksToString());
      });
    }

    test('invalid relations', () {
      for (var relation in ['', 'b', 'b0a9', 'x']) {
        var _actual = Logical.parseJson('{"nc":3,"ni":5,"items":[],"n":[],"p":["$relation"]}');
        expect(_actual.state, LogicalState.InvalidData);
      }
    });
  });
}
