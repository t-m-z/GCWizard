// RUN-019 im Server: Ein Lauf über dem Zeitlimit endet als failed + limit/time.
import 'package:gcw_core/all_tools.dart';
import 'package:gcw_core/gcw_core.dart';
import 'package:gcw_server/src/config.dart';
import 'package:gcw_server/src/jobs.dart';
import 'package:test/test.dart';

void main() {
  test(
    'wirksames Limit ist das kleinere aus Tool-Limit und jobTimeout',
    () async {
      final entry = toolEntries.firstWhere((e) => e.id == 'slow_counter');
      final registry = JobRegistry(
        const ServerConfig(jobTimeout: Duration(milliseconds: 150)),
      );
      final job = registry.start(entry, {'limit': 2000000000});
      await job.finished.future;
      expect(job.state, JobState.failed);
      expect(job.error!.kind, ErrorKind.limit);
      expect(job.error!.limitKind, LimitKind.time);
      expect(
        job.ctx.isCancelled,
        isTrue,
      ); // das Tool wird an checkpoint() gestoppt
    },
  );

  test('ohne kleineres jobTimeout gilt das Tool-Limit (Standard 30 s)', () {
    final entry = toolEntries.firstWhere((e) => e.id == 'slow_counter');
    expect(entry.timeLimit, defaultTimeLimit);
    expect(const ServerConfig().jobTimeout, greaterThan(defaultTimeLimit));
  });
}
