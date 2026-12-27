import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:gc_wizard/application/app_builder.dart';
import 'package:gc_wizard/application/category_views/tabs.dart';
import 'package:gc_wizard/application/settings/logic/preferences.dart';
import 'package:gc_wizard/application/theme/theme_colors.dart';
import 'package:gc_wizard/tools/coords/_common/logic/coordinate_format_constants.dart';
import 'package:gc_wizard/tools/coords/_common/logic/coordinate_format_definition.dart';
import 'package:gc_wizard/tools/coords/_common/logic/coordinates.dart';
import 'package:gc_wizard/tools/coords/_common/logic/ellipsoid.dart';
import 'package:gc_wizard/tools/coords/map_view/widget/gcw_mapview.dart';
import 'package:gc_wizard/tools/coords/map_view/widget/map_geometries.dart';
import 'package:gc_wizard/tools/crypto_and_encodings/general_codebreakers/multi_decoder/persistence/json_provider.dart';
import 'package:gc_wizard/tools/formula_solver/persistence/json_provider.dart';
import 'package:gc_wizard/tools/science_and_technology/maya_calendar/logic/maya_calendar.dart';
import 'package:gc_wizard/utils/alphabets.dart';
import 'package:material_ui/material_ui.dart';
import 'package:prefs/prefs.dart';
import 'package:provider/provider.dart';

enum PreferencesInitMode { STARTUP, REINIT_ALL, REINIT_SINGLE }

void restoreAllDefaultPreferencesAndRebuild(BuildContext context) {
  _initDefaultSettings(PreferencesInitMode.REINIT_ALL, context: context);
}

void restoreAllDefaultPreferences() {
  _initDefaultSettings(PreferencesInitMode.REINIT_ALL);
}

void restoreSingleDefaultPreferenceAndRebuild(String preferenceKey, BuildContext context) {
  _initDefaultSettings(PreferencesInitMode.REINIT_SINGLE, reinitSinglePreference: preferenceKey, context: context);
}

void restoreSingleDefaultPreference(String preferenceKey) {
  _initDefaultSettings(PreferencesInitMode.REINIT_SINGLE, reinitSinglePreference: preferenceKey);
}

void initializePreferences() {
  _initDefaultSettings(PreferencesInitMode.STARTUP);
}

void _initDefaultSettings(PreferencesInitMode mode, {String reinitSinglePreference = '', BuildContext? context}) {
  switch (mode) {
    case PreferencesInitMode.REINIT_ALL:
      Prefs.clear();
      break;
    case PreferencesInitMode.REINIT_SINGLE:
      if (reinitSinglePreference.isEmpty) {
        return;
      } else {
        break;
      }
    default:
      break;
  }

  var _reinitAll = mode == PreferencesInitMode.REINIT_ALL;

  if (reinitSinglePreference == PREFERENCE_ALPHABET_CUSTOM_ALPHABETS ||
      _reinitAll ||
      Prefs.get(PREFERENCE_ALPHABET_CUSTOM_ALPHABETS) == null) {
    Prefs.setStringList(PREFERENCE_ALPHABET_CUSTOM_ALPHABETS, []);
  }

  if (reinitSinglePreference == PREFERENCE_ALPHABET_DEFAULT_ALPHABET ||
      _reinitAll ||
      Prefs.get(PREFERENCE_ALPHABET_DEFAULT_ALPHABET) == null ||
      Prefs.getString(PREFERENCE_ALPHABET_DEFAULT_ALPHABET).isEmpty) {
    Prefs.setString(PREFERENCE_ALPHABET_DEFAULT_ALPHABET, alphabetAZ.key);
  }

  if (reinitSinglePreference == PREFERENCE_APP_COUNT_OPENED ||
      _reinitAll ||
      Prefs.get(PREFERENCE_APP_COUNT_OPENED) == null) {
    Prefs.setInt(PREFERENCE_APP_COUNT_OPENED, 0);
  } else {
    Prefs.setInt(PREFERENCE_APP_COUNT_OPENED, Prefs.getInt(PREFERENCE_APP_COUNT_OPENED) + 1);
  }

  if (reinitSinglePreference == PREFERENCE_CHATGPT_API_KEY ||
      _reinitAll ||
      Prefs.get(PREFERENCE_CHATGPT_API_KEY) == null) {
    Prefs.setString(PREFERENCE_CHATGPT_API_KEY, '');
  }

  if (reinitSinglePreference == PREFERENCE_CLIPBOARD_MAX_ITEMS ||
      _reinitAll ||
      Prefs.get(PREFERENCE_CLIPBOARD_MAX_ITEMS) == null) {
    Prefs.setInt(PREFERENCE_CLIPBOARD_MAX_ITEMS, 10);
  }

  if (reinitSinglePreference == PREFERENCE_CLIPBOARD_KEEP_ENTRIES_IN_DAYS ||
      _reinitAll ||
      Prefs.get(PREFERENCE_CLIPBOARD_KEEP_ENTRIES_IN_DAYS) == null) {
    Prefs.setInt(PREFERENCE_CLIPBOARD_KEEP_ENTRIES_IN_DAYS, 7);
  }

  var clipboardData = Prefs.getStringList(PREFERENCE_CLIPBOARD_ITEMS);
  if (reinitSinglePreference == PREFERENCE_CLIPBOARD_ITEMS || _reinitAll) {
    Prefs.setStringList(PREFERENCE_CLIPBOARD_ITEMS, []);
  } else {
    clipboardData.removeWhere((item) {
      try {
        var decoded = jsonDecode(item)['created'];
        if (decoded == null || decoded is! String) {
          return true;
        }

        var createdMS = int.tryParse(decoded);
        if (createdMS == null) {
          return true;
        }

        var created = DateTime.fromMillisecondsSinceEpoch(createdMS);
        return created
            .isBefore(DateTime.now().subtract(Duration(days: Prefs.getInt(PREFERENCE_CLIPBOARD_KEEP_ENTRIES_IN_DAYS))));
      } catch (e) {
        return true;
      }
    });
    Prefs.setStringList(PREFERENCE_CLIPBOARD_ITEMS, clipboardData);
  }

  if (reinitSinglePreference == PREFERENCE_COORD_DEFAULT_ELLIPSOID_A ||
      _reinitAll ||
      Prefs.get(PREFERENCE_COORD_DEFAULT_ELLIPSOID_A) == null) {
    Prefs.setDouble(PREFERENCE_COORD_DEFAULT_ELLIPSOID_A, 0.0);
  }

  if (reinitSinglePreference == PREFERENCE_COORD_DEFAULT_ELLIPSOID_INVF ||
      _reinitAll ||
      Prefs.get(PREFERENCE_COORD_DEFAULT_ELLIPSOID_INVF) == null) {
    Prefs.setDouble(PREFERENCE_COORD_DEFAULT_ELLIPSOID_INVF, 0.0);
  }

  if (reinitSinglePreference == PREFERENCE_COORD_DEFAULT_ELLIPSOID_NAME ||
      _reinitAll ||
      Prefs.get(PREFERENCE_COORD_DEFAULT_ELLIPSOID_NAME) == null ||
      Prefs.getString(PREFERENCE_COORD_DEFAULT_ELLIPSOID_NAME).isEmpty) {
    Prefs.setString(PREFERENCE_COORD_DEFAULT_ELLIPSOID_NAME, ELLIPSOID_NAME_WGS84);
  }

  if (reinitSinglePreference == PREFERENCE_COORD_DEFAULT_ELLIPSOID_TYPE ||
      _reinitAll ||
      Prefs.get(PREFERENCE_COORD_DEFAULT_ELLIPSOID_TYPE) == null ||
      Prefs.getString(PREFERENCE_COORD_DEFAULT_ELLIPSOID_TYPE).isEmpty) {
    Prefs.setString(PREFERENCE_COORD_DEFAULT_ELLIPSOID_TYPE, EllipsoidType.STANDARD.toString());
  }

  if (reinitSinglePreference == PREFERENCE_COORD_DEFAULT_FORMAT ||
          _reinitAll ||
          Prefs.get(PREFERENCE_COORD_DEFAULT_FORMAT) == null ||
          Prefs.getString(PREFERENCE_COORD_DEFAULT_FORMAT).isEmpty ||
          Prefs.getString(PREFERENCE_COORD_DEFAULT_FORMAT) == 'coords_deg' //backward compatibility: old name for DMM until v1.1.0
      ) {
    Prefs.setString(
        PREFERENCE_COORD_DEFAULT_FORMAT, coordinateFormatDefinitionByKey(CoordinateFormatKey.DMM).persistenceKey);
  }

  if (reinitSinglePreference == PREFERENCE_COORD_DEFAULT_FORMAT_SUBTYPE ||
      _reinitAll ||
      Prefs.get(PREFERENCE_COORD_DEFAULT_FORMAT_SUBTYPE) == null) {
    Prefs.setString(PREFERENCE_COORD_DEFAULT_FORMAT_SUBTYPE, '');
  }

  if (reinitSinglePreference == PREFERENCE_COORD_DEFAULT_HEMISPHERE_LATITUDE ||
      _reinitAll ||
      Prefs.get(PREFERENCE_COORD_DEFAULT_HEMISPHERE_LATITUDE) == null ||
      Prefs.getString(PREFERENCE_COORD_DEFAULT_HEMISPHERE_LATITUDE).isEmpty) {
    Prefs.setString(PREFERENCE_COORD_DEFAULT_HEMISPHERE_LATITUDE, HemisphereLatitude.North.toString());
  }

  if (reinitSinglePreference == PREFERENCE_COORD_DEFAULT_HEMISPHERE_LONGITUDE ||
      _reinitAll ||
      Prefs.get(PREFERENCE_COORD_DEFAULT_HEMISPHERE_LONGITUDE) == null ||
      Prefs.getString(PREFERENCE_COORD_DEFAULT_HEMISPHERE_LONGITUDE).isEmpty) {
    Prefs.setString(PREFERENCE_COORD_DEFAULT_HEMISPHERE_LONGITUDE, HemisphereLongitude.East.toString());
  }

  if (reinitSinglePreference == PREFERENCE_COORD_MAP_DEFAULT_PRECISION_GEOMETRIES ||
      _reinitAll ||
      Prefs.get(PREFERENCE_COORD_MAP_DEFAULT_PRECISION_GEOMETRIES) == null ||
      Prefs.getString(PREFERENCE_COORD_MAP_DEFAULT_PRECISION_GEOMETRIES).isEmpty) {
    Prefs.setString(PREFERENCE_COORD_MAP_DEFAULT_PRECISION_GEOMETRIES, MapPrecision.LOW.toString());
  }

  if (reinitSinglePreference == PREFERENCE_COORD_PRECISION_DMM_COPY ||
      _reinitAll ||
      Prefs.get(PREFERENCE_COORD_PRECISION_DMM_COPY) == null) {
    Prefs.setInt(PREFERENCE_COORD_PRECISION_DMM_COPY, 3);
  }

  if (reinitSinglePreference == PREFERENCE_COORD_VARIABLECOORDINATE_FORMULAS ||
      _reinitAll ||
      Prefs.get(PREFERENCE_COORD_VARIABLECOORDINATE_FORMULAS) == null) {
    Prefs.setStringList(PREFERENCE_COORD_VARIABLECOORDINATE_FORMULAS, []);
  }

  if (reinitSinglePreference == PREFERENCE_DEFAULT_LENGTH_UNIT ||
      _reinitAll ||
      Prefs.get(PREFERENCE_DEFAULT_LENGTH_UNIT) == null ||
      Prefs.getString(PREFERENCE_DEFAULT_LENGTH_UNIT).isEmpty) {
    Prefs.setString(PREFERENCE_DEFAULT_LENGTH_UNIT, 'm');
  }

  if (reinitSinglePreference == PREFERENCE_EAN_DEFAULT_OPENGTIN_APIKEY ||
      _reinitAll ||
      Prefs.get(PREFERENCE_EAN_DEFAULT_OPENGTIN_APIKEY) == null) {
    Prefs.setString(PREFERENCE_EAN_DEFAULT_OPENGTIN_APIKEY, '');
  }

  var _favorites = Prefs.getStringList(PREFERENCE_FAVORITES);
  if (reinitSinglePreference == PREFERENCE_FAVORITES ||
      _reinitAll ||
      _favorites.where((element) => element.isNotEmpty).isEmpty) {
    Prefs.setStringList(PREFERENCE_FAVORITES, [
      'AlphabetValues_alphabetvalues',
      'Morse_morse',
      'RomanNumbers_romannumbers',
      'Rot13_rotation_rot13',
      'SymbolTableSelection_symboltables_selection',
      'WaypointProjection_coords_waypointprojection',
      'coords_formatconverter'
    ]);
  }

  if (reinitSinglePreference == PREFERENCE_FORMULASOLVER_FORMULAS ||
      _reinitAll ||
      Prefs.get(PREFERENCE_FORMULASOLVER_FORMULAS) == null) {
    Prefs.setStringList(PREFERENCE_FORMULASOLVER_FORMULAS, []);
  }

  if (reinitSinglePreference == PREFERENCE_FORMULASOLVER_COLOREDFORMULAS ||
      _reinitAll ||
      Prefs.get(PREFERENCE_FORMULASOLVER_COLOREDFORMULAS) == null) {
    Prefs.setBool(PREFERENCE_FORMULASOLVER_COLOREDFORMULAS, true);
  }

  if (reinitSinglePreference == PREFERENCE_IMAGECOLORCORRECTIONS_MAXPREVIEWHEIGHT ||
      _reinitAll ||
      Prefs.get(PREFERENCE_IMAGECOLORCORRECTIONS_MAXPREVIEWHEIGHT) == null) {
    Prefs.setInt(PREFERENCE_IMAGECOLORCORRECTIONS_MAXPREVIEWHEIGHT, 250);
  }

  if (reinitSinglePreference == PREFERENCE_MAPVIEW_MAPVIEWS ||
      _reinitAll ||
      Prefs.get(PREFERENCE_MAPVIEW_MAPVIEWS) == null) {
    Prefs.setStringList(PREFERENCE_MAPVIEW_MAPVIEWS, []);
  }

  if (reinitSinglePreference == PREFERENCE_MAPVIEW_MARKER_ICON ||
      _reinitAll ||
      Prefs.get(PREFERENCE_MAPVIEW_MARKER_ICON) == null ||
      Prefs.getString(PREFERENCE_MAPVIEW_MARKER_ICON).isEmpty) {
    Prefs.setString(PREFERENCE_MAPVIEW_MARKER_ICON, MapMarkerIcon.CROSSLINES.name);
  }

  if (reinitSinglePreference == PREFERENCE_MAYACALENDAR_CORRELATION ||
      _reinitAll ||
      Prefs.get(PREFERENCE_MAYACALENDAR_CORRELATION) == null ||
      Prefs.getString(PREFERENCE_MAYACALENDAR_CORRELATION).isEmpty) {
    Prefs.setString(PREFERENCE_MAYACALENDAR_CORRELATION, THOMPSON);
  }

  if (reinitSinglePreference == PREFERENCE_MULTIDECODER_TOOLS ||
      _reinitAll ||
      Prefs.get(PREFERENCE_MULTIDECODER_TOOLS) == null) {
    Prefs.setStringList(PREFERENCE_MULTIDECODER_TOOLS, []);
  } else {
    refreshMultiDecoderTools();
  }

  if (reinitSinglePreference == PREFERENCE_RANDOMIZER_LISTS ||
      _reinitAll ||
      Prefs.get(PREFERENCE_RANDOMIZER_LISTS) == null) {
    Prefs.setString(PREFERENCE_RANDOMIZER_LISTS, '{}');
  }

  if (reinitSinglePreference == PREFERENCE_SKIN_GCC ||
      _reinitAll ||
      Prefs.get(PREFERENCE_SKIN_GCC) == null) {
    Prefs.setBool(PREFERENCE_SKIN_GCC, true);
  }

  if (reinitSinglePreference == PREFERENCE_SKIN_MOPSOS ||
      _reinitAll ||
      Prefs.get(PREFERENCE_SKIN_MOPSOS) == null) {
    Prefs.setBool(PREFERENCE_SKIN_MOPSOS, true);
  }

  if (reinitSinglePreference == PREFERENCE_START_COUNT_FREQUENT ||
      _reinitAll ||
      Prefs.get(PREFERENCE_START_COUNT_FREQUENT) == null) {
    Prefs.setInt(PREFERENCE_START_COUNT_FREQUENT, 5);
  }

  if (reinitSinglePreference == PREFERENCE_START_COUNT_RECENT ||
      _reinitAll ||
      Prefs.get(PREFERENCE_START_COUNT_RECENT) == null) {
    Prefs.setInt(PREFERENCE_START_COUNT_RECENT, 3);
  }

  if (reinitSinglePreference == PREFERENCE_SYMBOLTABLES_COUNTCOLUMNS_PORTRAIT ||
      _reinitAll ||
      Prefs.get(PREFERENCE_SYMBOLTABLES_COUNTCOLUMNS_PORTRAIT) == null) {
    Prefs.setInt(PREFERENCE_SYMBOLTABLES_COUNTCOLUMNS_PORTRAIT, 6);
  }

  if (reinitSinglePreference == PREFERENCE_SYMBOLTABLES_COUNTCOLUMNS_LANDSCAPE ||
      _reinitAll ||
      Prefs.get(PREFERENCE_SYMBOLTABLES_COUNTCOLUMNS_LANDSCAPE) == null) {
    Prefs.setInt(PREFERENCE_SYMBOLTABLES_COUNTCOLUMNS_LANDSCAPE, 10);
  }

  if (reinitSinglePreference == PREFERENCE_TABS_USE_DEFAULT_TAB ||
      _reinitAll ||
      Prefs.get(PREFERENCE_TABS_USE_DEFAULT_TAB) == null) {
    Prefs.setBool(PREFERENCE_TABS_USE_DEFAULT_TAB, kIsWeb);
  }

  if (reinitSinglePreference == PREFERENCE_TABS_DEFAULT_TAB ||
      _reinitAll ||
      Prefs.get(PREFERENCE_TABS_DEFAULT_TAB) == null) {
      Prefs.setInt(PREFERENCE_TABS_DEFAULT_TAB, kIsWeb ? 0 : 4);
  }

  if (reinitSinglePreference == PREFERENCE_TABS_LAST_VIEWED_TAB ||
      _reinitAll ||
      Prefs.get(PREFERENCE_TABS_LAST_VIEWED_TAB) == null) {
    Prefs.setInt(PREFERENCE_TABS_LAST_VIEWED_TAB, 0);
  }

  if (reinitSinglePreference == PREFERENCE_THEME_COLOR || _reinitAll ||
      Prefs.get(PREFERENCE_THEME_COLOR) == null ||
      Prefs.getString(PREFERENCE_THEME_COLOR).isEmpty) {
    Prefs.setString(PREFERENCE_THEME_COLOR, ThemeType.DARK.toString());
  }

  if (reinitSinglePreference == PREFERENCE_THEME_FONT_SIZE ||
      _reinitAll ||
      Prefs.get(PREFERENCE_THEME_FONT_SIZE) == null) {
    var loadedFontSize = Prefs.getDouble('font_size'); //backward compatibility: font_size == pre version 1.2.0
    if (loadedFontSize == 0.0) {
      loadedFontSize = 16.0;
    }

    Prefs.setDouble(PREFERENCE_THEME_FONT_SIZE, loadedFontSize);
  }

  if (reinitSinglePreference == PREFERENCE_TOOL_COUNT || _reinitAll ||
      Prefs.get(PREFERENCE_TOOL_COUNT) == null ||
      Prefs.getString(PREFERENCE_TOOL_COUNT).isEmpty) {
    Prefs.setString(PREFERENCE_TOOL_COUNT, '{}');
  }

  if (reinitSinglePreference == PREFERENCE_TOOL_COUNT_SORT ||
      _reinitAll ||
      Prefs.get(PREFERENCE_TOOL_COUNT_SORT) == null) {
    Prefs.setBool(PREFERENCE_TOOL_COUNT_SORT, false);
  }

  if (reinitSinglePreference == PREFERENCE_TOOL_HISTORY ||
      _reinitAll ||
      Prefs.get(PREFERENCE_TOOL_HISTORY) == null) {
    Prefs.setStringList(PREFERENCE_TOOL_HISTORY, []);
  }

  if (reinitSinglePreference == PREFERENCE_TOOLLIST_SHOW_DESCRIPTIONS ||
      _reinitAll ||
      Prefs.get(PREFERENCE_TOOLLIST_SHOW_DESCRIPTIONS) == null) {
    Prefs.setBool(PREFERENCE_TOOLLIST_SHOW_DESCRIPTIONS, true);
  }

  if (reinitSinglePreference == PREFERENCE_TOOLLIST_SHOW_EXAMPLES ||
      _reinitAll ||
      Prefs.get(PREFERENCE_TOOLLIST_SHOW_EXAMPLES) == null) {
    Prefs.setBool(PREFERENCE_TOOLLIST_SHOW_EXAMPLES, true);
  }

  if (reinitSinglePreference == PREFERENCE_WELCOME_DO_NOT_SHOW_AGAIN ||
      _reinitAll ||
      Prefs.get(PREFERENCE_WELCOME_DO_NOT_SHOW_AGAIN) == null) {
    Prefs.setBool(PREFERENCE_WELCOME_DO_NOT_SHOW_AGAIN, false);
  }

  if (reinitSinglePreference == PREFERENCE_WELCOME_PROFILE ||
      _reinitAll ||
      Prefs.get(PREFERENCE_WELCOME_PROFILE) == null ||
      Prefs.getString(PREFERENCE_WELCOME_PROFILE).isEmpty) {
    Prefs.setString(PREFERENCE_WELCOME_PROFILE, WELCOME_PROFILE_ROOKIE);
  }

  if (reinitSinglePreference == PREFERENCE_WHERIGOANALYZER_EXPERTMODE ||
      _reinitAll ||
      Prefs.get(PREFERENCE_WHERIGOANALYZER_EXPERTMODE) == null) {
    Prefs.setBool(PREFERENCE_WHERIGOANALYZER_EXPERTMODE, false);
  }

  if (reinitSinglePreference == PREFERENCE_WTF_GREYNOISE ||
      _reinitAll ||
      Prefs.get(PREFERENCE_WTF_GREYNOISE) == null) {
    Prefs.setString(PREFERENCE_WTF_GREYNOISE, '');
  }

  if (reinitSinglePreference == PREFERENCE_WTF_MAIL ||
      _reinitAll ||
      Prefs.get(PREFERENCE_WTF_MAIL) == null) {
    Prefs.setString(PREFERENCE_WTF_MAIL, '');
  }

  if (reinitSinglePreference == PREFERENCE_WTF_PT ||
      _reinitAll ||
      Prefs.get(PREFERENCE_WTF_PT) == null) {
    Prefs.setString(PREFERENCE_WTF_PT, '');
  }

  if (reinitSinglePreference == PREFERENCE_WTF_SHODAN ||
      _reinitAll ||
      Prefs.get(PREFERENCE_WTF_SHODAN) == null) {
    Prefs.setString(PREFERENCE_WTF_SHODAN, '');
  }

  if (reinitSinglePreference == PREFERENCE_WTF_VT ||
      _reinitAll ||
      Prefs.get(PREFERENCE_WTF_VT) == null) {
    Prefs.setString(PREFERENCE_WTF_VT, '');
  }

  if (reinitSinglePreference == PREFERENCE_WTF_WHOIS ||
      _reinitAll ||
      Prefs.get(PREFERENCE_WTF_WHOIS) == null) {
    Prefs.setString(PREFERENCE_WTF_WHOIS, '');
  }

  // AFTER /////////////////////////////////////////////////////////////

  switch (mode) {
    case PreferencesInitMode.REINIT_ALL:
    case PreferencesInitMode.REINIT_SINGLE:
      if (context != null) {
        afterRestorePreferences(context);
      }
      break;
    default:
      break;
  }
}

void afterRestorePreferences(BuildContext context) {
  setThemeColorsByName(Prefs.getString(PREFERENCE_THEME_COLOR));
  refreshFormulas();
  context.read<TabsModel>().refreshMainView();
  AppBuilder.of(context).rebuild();
}
