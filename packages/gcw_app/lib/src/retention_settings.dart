/// Einstellungen „Aufräumen“ für Verlauf und App-Zwischenablage.
///
/// Je Bereich zwei Werte: `keepDays` (älter als X Tage fällt weg) und
/// `keepEntries` (nicht unter den neuesten Y fällt weg). `0` = Kriterium aus.
/// Die Regel selbst steht im Kern (`retentionDrops`).
///
/// ANNAHME (offen, Maintainer bestätigen): Standard Verlauf 30 Tage / 0 Einträge,
/// Zwischenablage 7 Tage / 0 Einträge. Mit 0 Einträgen gibt es keine Mengengrenze.
library;

import 'package:gcw_core/gcw_core.dart';

final class RetentionSettings {
  final int historyDays;
  final int historyEntries;
  final int clipboardDays;
  final int clipboardEntries;

  const RetentionSettings({
    this.historyDays = 30,
    this.historyEntries = 0,
    this.clipboardDays = 7,
    this.clipboardEntries = 0,
  });

  /// Schlüssel nach dem Schema `v1/settings/<bereich>.<name>` (wie `font.level`).
  static const historyDaysKey = 'v1/settings/history.keep_days';
  static const historyEntriesKey = 'v1/settings/history.keep_entries';
  static const clipboardDaysKey = 'v1/settings/clipboard.keep_days';
  static const clipboardEntriesKey = 'v1/settings/clipboard.keep_entries';

  RetentionSettings copyWith({
    int? historyDays,
    int? historyEntries,
    int? clipboardDays,
    int? clipboardEntries,
  }) => RetentionSettings(
    historyDays: historyDays ?? this.historyDays,
    historyEntries: historyEntries ?? this.historyEntries,
    clipboardDays: clipboardDays ?? this.clipboardDays,
    clipboardEntries: clipboardEntries ?? this.clipboardEntries,
  );

  /// Fehlt ein Wert oder ist er kaputt/negativ, gilt der Standard.
  static Future<RetentionSettings> load(KeyValueStore store) async {
    const d = RetentionSettings();
    Future<int> read(String key, int fallback) async {
      final n = int.tryParse(await store.readString(key) ?? '');
      return n == null || n < 0 ? fallback : n;
    }

    return RetentionSettings(
      historyDays: await read(historyDaysKey, d.historyDays),
      historyEntries: await read(historyEntriesKey, d.historyEntries),
      clipboardDays: await read(clipboardDaysKey, d.clipboardDays),
      clipboardEntries: await read(clipboardEntriesKey, d.clipboardEntries),
    );
  }

  Future<void> save(KeyValueStore store) async {
    await store.writeString(historyDaysKey, '$historyDays');
    await store.writeString(historyEntriesKey, '$historyEntries');
    await store.writeString(clipboardDaysKey, '$clipboardDays');
    await store.writeString(clipboardEntriesKey, '$clipboardEntries');
  }
}
