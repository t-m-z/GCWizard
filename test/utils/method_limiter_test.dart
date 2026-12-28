import 'dart:math';

import "package:flutter_test/flutter_test.dart";
import 'package:gc_wizard/utils/method_limiter.dart';

Future<void> main() async {

  group("MethodLimiter.callMethod:", () {
    List<Map<String, Object?>> _inputsToExpected = [
      {'count' : 10, 'parallel': 2},
      {'count' : 10, 'parallel': 3},
      {'count' : 10, 'parallel': 4},
    ];

    for (var elem in _inputsToExpected) {
      test('count: ${elem['count']}, parallel: ${elem['parallel']}', () async {
        var count = elem['count'] as int;
        var parallel = elem['parallel'] as int;
        var limiter = MethodLimiter(parallel);

        // Whether a new call starts before or after the next one finishes depends on the timer,
        // so only the guaranteed behavior is checked.
        var started = <int>[];
        var finished = <int>[];
        var maxRunning = 0;

        Future<void> _doWork(int index) async {
          started.add(index);
          maxRunning = max(maxRunning, started.length - finished.length);
          await Future<void>.delayed(const Duration(milliseconds: 10));
          finished.add(index);
        }

        for (var i = 0; i < count; i++) {
          limiter.callMethod(() => _doWork(i));
        }
        await Future<void>.delayed(Duration(milliseconds: count * 20));

        var all = List<int>.generate(count, (index) => index);
        expect(started, all);
        expect(finished, unorderedEquals(all));
        expect(maxRunning, parallel);
      });
    }
  });
}
