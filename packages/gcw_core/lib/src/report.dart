/// Optionaler Fehlerbericht an das Team (Q1, ERR-010, ERR-016, ADR-0007).
///
/// Der Kern kennt nur den **Port**: was gesendet wird und dass es gesendet
/// werden kann. Wohin (E-Mail, Webdienst), entscheidet ein Adapter in der App.
/// Der Bericht enthält absichtlich **keine** Eingabewerte, nur den Fehlercode.
library;

final class ErrorReport {
  final String code;
  const ErrorReport(this.code);
}

abstract interface class ReportSink {
  Future<void> send(ErrorReport report);
}

/// Standard: sendet nichts. Der Prototyp hat keinen Empfänger.
final class NoopReportSink implements ReportSink {
  const NoopReportSink();
  @override
  Future<void> send(ErrorReport report) async {}
}
