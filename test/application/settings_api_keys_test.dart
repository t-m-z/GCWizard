import 'package:flutter_test/flutter_test.dart';
import 'package:gc_wizard/application/settings/logic/default_settings.dart';
import 'package:gc_wizard/application/settings/logic/preferences.dart';
import 'package:gc_wizard/application/settings/logic/preferences_utils.dart';
import 'package:prefs/prefs.dart';

const _API_KEYS = [
  PREFERENCE_CHATGPT_API_KEY,
  PREFERENCE_WTF_GREYNOISE,
  PREFERENCE_WTF_MAIL,
  PREFERENCE_WTF_PT,
  PREFERENCE_WTF_SHODAN,
  PREFERENCE_WTF_VT,
  PREFERENCE_WTF_WHOIS,
];

void main() {
  setUp(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    SharedPreferences.setMockInitialValues({});
    await Prefs.init();
    restoreAllDefaultPreferences();
  });

  for (var key in _API_KEYS) {
    test('$key is empty by default and can be restored', () {
      expect(Prefs.get(key), '');
      expect(isValidPreference(key), true);
      expect(isCorrectType(key, 'abc'), true);

      setUntypedPref(key, 'abc');
      expect(Prefs.getString(key), 'abc');
    });
  }
}
