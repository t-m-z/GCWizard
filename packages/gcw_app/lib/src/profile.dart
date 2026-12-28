/// Profil „Neu hier“ oder „Erfahren“ und die Frage, ob die Willkommensseite
/// noch aussteht (UIX-APP-005, ui:ST-43, ui:ST-140).
///
/// `ChangeNotifier`: Startseite, Menü und Einstellungen lesen dieselbe Quelle.
library;

import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:gcw_core/gcw_core.dart';

import 'home_layout.dart';

/// `newcomer` = „Neu hier“, `expert` = „Erfahren“.
enum Profile { newcomer, expert }

final class ProfileStore extends ChangeNotifier {
  ProfileStore(this._store);

  final KeyValueStore _store;
  static const _profileKey = 'v1/settings/profile';
  static const _homeKey = 'v1/settings/home.layout';
  static const _metaKey = 'v1/meta/app';

  /// Ohne gültigen Wert gilt „Neu hier“; es gibt kein automatisches „Erfahren“.
  Profile profile = Profile.newcomer;

  /// Startseite von „Erfahren“; „Neu hier“ hat eine feste Seite.
  HomeLayout home = HomeLayout.standard;

  bool _onboarded = false;
  bool _dismissed = false;

  /// Steht die Willkommensseite noch aus? Erst nach [ready] verlässlich.
  bool get needsWelcome => !_onboarded && !_dismissed;

  /// Fertig, sobald der Speicher gelesen ist. Liest nur einmal.
  late final Future<void> ready = _load();

  Future<void> _load() async {
    final stored = await _store.readString(_profileKey);
    final layout = await _store.readString(_homeKey);
    final meta = await _store.readString(_metaKey);
    profile = Profile.values.asNameMap()[stored] ?? profile;
    home = HomeLayout.parse(layout);
    _onboarded = _readOnboarded(meta);
    notifyListeners();
  }

  static bool _readOnboarded(String? raw) {
    if (raw == null) return false;
    try {
      return switch (jsonDecode(raw)) {
        {'v': 1, 'data': {'onboarded': final bool value}} => value,
        _ => false,
      };
    } on FormatException {
      return false; // kaputter Datensatz: die Seite erscheint noch einmal
    }
  }

  /// Hat der Nutzer die Startseite verändert? Dann fragt der Profilwechsel.
  bool get homeCustomized => profile == Profile.expert && home.customized;

  Future<void> setHome(HomeLayout value) async {
    home = value;
    notifyListeners();
    await _store.writeString(_homeKey, value.encode());
  }

  /// Ein Wechsel setzt die Startseite zurück (ui:ST-49); dasselbe Profil noch
  /// einmal ändert nichts (ui:ST-51).
  Future<void> setProfile(Profile value) async {
    if (value == profile) return;
    profile = value;
    home = HomeLayout.standard;
    notifyListeners();
    await _store.remove(_homeKey);
    await _store.writeString(_profileKey, value.name);
  }

  /// Willkommensseite erledigt: für diese Sitzung oder [forever].
  Future<void> dismissWelcome({required bool forever}) async {
    _dismissed = true;
    if (!forever) return;
    _onboarded = true;
    await _store.writeString(
      _metaKey,
      jsonEncode({
        'v': 1,
        'data': {'onboarded': true},
      }),
    );
  }
}
