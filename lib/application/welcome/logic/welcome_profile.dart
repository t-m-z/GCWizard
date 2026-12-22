import 'package:gc_wizard/application/settings/logic/preferences.dart';
import 'package:prefs/prefs.dart';

/// Stores the profile and applies its defaults:
/// Rookies get the hints in the tool lists, experienced users do not.
void setWelcomeProfile(String profile) {
  if (Prefs.getString(PREFERENCE_WELCOME_PROFILE) == profile) return;

  Prefs.setString(PREFERENCE_WELCOME_PROFILE, profile);

  var showHints = profile == WELCOME_PROFILE_ROOKIE;
  Prefs.setBool(PREFERENCE_TOOLLIST_SHOW_DESCRIPTIONS, showHints);
  Prefs.setBool(PREFERENCE_TOOLLIST_SHOW_EXAMPLES, showHints);
}
