/// Vertrag des Erweiterungspunkts „Multitool-Decoder“ (TOOL-020, EXT-016, EXT-037).
///
/// Ein Decoder ist eine reine Funktion Text → Text. Welche Decoder es gibt
/// (ID, Textschlüssel), steht als Daten in `multi_tool/members_data.dart`;
/// die Funktionen hängen in `multi_tool/members.dart` an derselben ID. Ein Test
/// hält beide Seiten gleich (`members_consistency_test.dart`).
library;

/// Funktionstyp eines Decoders. `typedef` gibt einem Funktionstyp einen Namen,
/// damit Signaturen lesbar bleiben (`Map<String, Decoder>` statt
/// `Map<String, String Function(String)>`).
typedef Decoder = String Function(String input);
