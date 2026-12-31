/// Beschreibung und Beispiel in den Toollisten (ui:APP-97, ui:ST-167/168).
library;

import 'package:gcw_core/gcw_core.dart';

import 'profile.dart';

/// Was eine Zeile außer dem Namen zeigt.
final class RowTexts {
  const RowTexts({this.descriptionLines = 0, this.example = false});

  /// Höchstens so viele Zeilen Beschreibung; 0 = keine.
  final int descriptionLines;
  final bool example;
}

/// Die beiden Einstellungen. `null` = Vorgabe des Profils.
final class ToolListTexts {
  const ToolListTexts({this.descriptions, this.examples});

  final bool? descriptions;
  final bool? examples;

  static const descriptionsKey = 'toollist.show_descriptions';
  static const examplesKey = 'toollist.show_examples';
  static const _prefix = 'v1/settings/';

  ToolListTexts copyWith({bool? descriptions, bool? examples}) => ToolListTexts(
    descriptions: descriptions ?? this.descriptions,
    examples: examples ?? this.examples,
  );

  bool showsDescriptions(Profile profile) => descriptions ?? true;
  bool showsExamples(Profile profile) => examples ?? profile == .newcomer;

  /// Zeile einer Liste. In [compact] Listen (Startseite, Suche) steht nie ein
  /// Beispiel.
  RowTexts forRow(Profile profile, {bool compact = false}) => RowTexts(
    descriptionLines: switch (profile) {
      _ when !showsDescriptions(profile) => 0,
      Profile.newcomer => 2,
      Profile.expert => 1,
    },
    example: !compact && showsExamples(profile),
  );

  static Future<ToolListTexts> load(KeyValueStore store) async {
    Future<bool?> read(String key) async =>
        switch (await store.readString('$_prefix$key')) {
          'true' => true,
          'false' => false,
          _ => null,
        };
    return ToolListTexts(
      descriptions: await read(descriptionsKey),
      examples: await read(examplesKey),
    );
  }

  Future<void> save(KeyValueStore store) async {
    for (final (key, value) in [
      (descriptionsKey, descriptions),
      (examplesKey, examples),
    ]) {
      if (value != null) await store.writeString('$_prefix$key', '$value');
    }
  }
}
