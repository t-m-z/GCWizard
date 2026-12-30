// RUN-019 im Server: Ein Lauf über dem Zeitlimit endet als failed + limit/time.
import 'package:gcw_core/gcw_core.dart';
import 'package:gcw_server/src/config.dart';
import 'package:gcw_server/src/jobs.dart';
import 'package:test/test.dart';

import 'support/slow_counter.dart';

void main() {
  test(
    'wirksames Limit ist das kleinere aus Tool-Limit und jobTimeout',
    () async {
      final registry = JobRegistry(
        const ServerConfig(jobTimeout: Duration(milliseconds: 150)),
        catalog: testCatalog,
      );
      final job = registry.start(slowCounterEntry, {'limit': 2000000000});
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
    expect(slowCounterEntry.timeLimit, defaultTimeLimit);
    expect(const ServerConfig().jobTimeout, greaterThan(defaultTimeLimit));
  });
}
