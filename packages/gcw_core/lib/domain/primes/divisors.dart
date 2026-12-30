/// Teiler einer ganzen Zahl.
library;

import '../../src/run_contract.dart';

/// Teiler aufsteigend: Zu jedem Teiler bis zur Wurzel gehört ein zweiter
/// darüber.
Future<List<int>> divisorsOf(int number, RunContext ctx) async {
  final small = <int>[];
  final large = <int>[];
  for (var i = 1; i * i <= number; i++) {
    if (i % 0x10000 == 0) await ctx.checkpoint();
    if (number % i != 0) continue;
    small.add(i);
    if (i * i != number) large.add(number ~/ i);
  }
  return [...small, ...large.reversed];
}
