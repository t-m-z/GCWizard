import 'package:material_ui/material_ui.dart';
import 'package:gc_wizard/application/app_builder.dart';
import 'package:gc_wizard/application/category_views/all_tools_view.dart';
import 'package:gc_wizard/application/i18n/logic/app_language.dart';
import 'package:gc_wizard/application/i18n/logic/app_localizations.dart';
import 'package:gc_wizard/application/i18n/logic/supported_locales.dart';
import 'package:gc_wizard/application/settings/logic/preferences.dart';
import 'package:gc_wizard/application/theme/text_size.dart';
import 'package:gc_wizard/application/theme/theme.dart';
import 'package:gc_wizard/application/theme/theme_colors.dart';
import 'package:gc_wizard/application/tools/logic/tool_usage.dart';
import 'package:gc_wizard/application/welcome/logic/welcome_profile.dart';
import 'package:gc_wizard/common_widgets/dropdowns/gcw_dropdown.dart';
import 'package:gc_wizard/common_widgets/gcw_expandable_card.dart';
import 'package:gc_wizard/common_widgets/gcw_text.dart';
import 'package:gc_wizard/common_widgets/spinners/gcw_integer_spinner.dart';
import 'package:gc_wizard/common_widgets/switches/gcw_onoff_switch.dart';
import 'package:gc_wizard/common_widgets/switches/gcw_segmented_button.dart';
import 'package:gc_wizard/common_widgets/switches/gcw_twooptions_switch.dart';
import 'package:gc_wizard/common_widgets/units/gcw_unit_dropdown.dart';
import 'package:gc_wizard/tools/science_and_technology/unit_converter/logic/default_units_getter.dart';
import 'package:gc_wizard/tools/science_and_technology/unit_converter/logic/length.dart';
import 'package:gc_wizard/utils/ui_dependent_utils/common_widget_utils.dart';
import 'package:prefs/prefs.dart';
import 'package:provider/provider.dart';

class GeneralSettings extends StatefulWidget {
  const GeneralSettings({super.key});

  @override
  _GeneralSettingsState createState() => _GeneralSettingsState();
}

class _GeneralSettingsState extends State<GeneralSettings> {
  @override
  Widget build(BuildContext context) {
    var appLanguage = Provider.of<AppLanguage>(context);

    return Column(
      children: <Widget>[
        GCWExpandableCard(
          title: i18n(context, 'settings_general_i18n_title'),
          child: Column(
            spacing: 12,
            children: [
              Row(
                children: [
                  Expanded(
                      child: GCWText(
                        text: i18n(context, 'settings_general_i18n_language'),
                        suppressTopSpace: true,
                        suppressBottomSpace: true,
                      )),
                  Expanded(
                      child: FutureBuilder<Locale>(
                          future: appLanguage.fetchLocale(),
                          builder:
                              (BuildContext context, AsyncSnapshot<Locale> snapshot) {
                            if (!snapshot.hasData) {
                              // while data is loading:
                              return const Center(
                                child: CircularProgressIndicator(),
                              );
                            } else {
                              // data loaded:
                              final Locale? currentLocale = snapshot.data;

                              return GCWDropDown<String>(
                                  suppressTopSpace: true,
                                  suppressBottomSpace: true,
                                  items: SUPPORTED_LOCALES.entries.map((locale) {
                                    String languageName =
                                        locale.value['name_native'] as String;

                                    String? subtitle;
                                    if (locale.value['percent_translated'] as int <
                                        90) {
                                      subtitle = i18n(context,
                                          'settings_general_i18n_language_partlytranslated',
                                          parameters: [
                                            locale.value['percent_translated']
                                          ]);
                                    }

                                    return GCWDropDownMenuItem(
                                        value: locale.key.languageCode,
                                        child: languageName,
                                        subtitle: subtitle);
                                  }).toList(),
                                  value: currentLocale != null &&
                                          isLocaleSupported(currentLocale)
                                      ? currentLocale.languageCode
                                      : DEFAULT_LOCALE.languageCode,
                                  onChanged: (newValue) {
                                    setState(() {
                                      appLanguage.changeLanguage(newValue);
                                    });
                                  });
                            }
                          })),
                ],
              ),
              InkWell(
                child: Text(
                  i18n(context,
                      'settings_general_i18n_language_contributetranslation'),
                  style: gcwHyperlinkTextStyle(),
                ),
                onTap: () {
                  launchUrl(Uri.parse(i18n(context, 'about_crowdin_url')));
                },
              ),
              Row(children: [
                Expanded(
                    child: GCWText(
                      text: i18n(context, 'settings_general_i18n_defaultlengthunit'),
                      suppressTopSpace: true,
                      suppressBottomSpace: true,
                    )),
                Expanded(
                  child: GCWUnitDropDown<Length>(
                      suppressTopSpace: true,
                      suppressBottomSpace: true,
                      unitList: allLengths(),
                      value: defaultLengthUnit,
                      onChanged: (Length value) {
                        setState(() {
                          Prefs.setString(
                              PREFERENCE_DEFAULT_LENGTH_UNIT, value.symbol);
                        });
                      }),
                ),
              ]),
            ],
          ),
        ),
        GCWExpandableCard(
          title: i18n(context, 'settings_general_theme'),
          child: Column(
            spacing: 12,
            children: [
              GCWTwoOptionsSwitch(
                suppressTopSpace: true,
                suppressBottomSpace: true,
                suppressTitleSpace: true,
                style: GCWSwitchstyle.button,
                title: i18n(context, 'settings_general_theme_color'),
                value: Prefs.getString(PREFERENCE_THEME_COLOR) ==
                        ThemeType.DARK.toString()
                    ? GCWSwitchPosition.left
                    : GCWSwitchPosition.right,
                leftValue: i18n(context, 'settings_general_theme_color_dark'),
                rightValue: i18n(context, 'settings_general_theme_color_light'),
                onChanged: (value) {
                  setState(() {
                    if (value == GCWSwitchPosition.left) {
                      Prefs.setString(
                          PREFERENCE_THEME_COLOR, ThemeType.DARK.toString());
                      setThemeColors(ThemeType.DARK);
                    } else {
                      Prefs.setString(
                          PREFERENCE_THEME_COLOR, ThemeType.LIGHT.toString());
                      setThemeColors(ThemeType.LIGHT);
                    }

                    AppBuilder.of(context).rebuild();
                  });
                },
              ),
              GCWSegmentedButton<GCWTextSize>(
                suppressTopSpace: true,
                suppressBottomSpace: true,
                title: i18n(context, 'settings_general_theme_font_size'),
                segments: {
                  GCWTextSize.small:
                      i18n(context, 'image_colorcorrections_previewsize_small_title'),
                  GCWTextSize.medium: i18n(
                      context, 'image_colorcorrections_previewsize_medium_title'),
                  GCWTextSize.big:
                      i18n(context, 'image_colorcorrections_previewsize_big_title'),
                },
                value: currentTextSize(),
                onChanged: (value) {
                  setState(() {
                    setTextSize(value);

                    // source: https://hillel.dev/2018/08/15/flutter-how-to-rebuild-the-entire-app-to-change-the-theme-or-locale/
                    AppBuilder.of(context).rebuild();
                  });
                },
              ),
            ],
          ),
        ),
        GCWExpandableCard(
          title: i18n(context, 'settings_general_toollist'),
          child: Column(
            spacing: 12,
            children: [
              GCWOnOffSwitch(
                suppressTitleSpace: true,
                flexValues: const [2, 1, 0],
                value: Prefs.getBool(PREFERENCE_TOOLLIST_SHOW_DESCRIPTIONS),
                title: i18n(context, 'settings_general_toollist_showdescriptions'),
                onChanged: (value) {
                  setState(() {
                    Prefs.setBool(PREFERENCE_TOOLLIST_SHOW_DESCRIPTIONS, value);
                    AppBuilder.of(context).rebuild();
                  });
                },
              ),
              GCWOnOffSwitch(
                suppressTitleSpace: true,
                flexValues: const [2, 1, 0],
                value: Prefs.getBool(PREFERENCE_TOOLLIST_SHOW_EXAMPLES),
                title: i18n(context, 'settings_general_toollist_showexamples'),
                onChanged: (value) {
                  setState(() {
                    Prefs.setBool(PREFERENCE_TOOLLIST_SHOW_EXAMPLES, value);
                    AppBuilder.of(context).rebuild();
                  });
                },
              ),
              GCWTwoOptionsSwitch(
                suppressTopSpace: true,
                suppressBottomSpace: true,
                suppressTitleSpace: true,
                style: GCWSwitchstyle.button,
                value: Prefs.getBool(PREFERENCE_TOOL_COUNT_SORT)
                    ? GCWSwitchPosition.left
                    : GCWSwitchPosition.right,
                leftValue:
                    i18n(context, 'settings_general_toollist_toolcount_sort_on'),
                rightValue:
                    i18n(context, 'settings_general_toollist_toolcount_sort_off'),
                title: i18n(context, 'settings_general_toollist_toolcount_sort'),
                onChanged: (value) {
                  setState(() {
                    Prefs.setBool(
                        PREFERENCE_TOOL_COUNT_SORT, value == GCWSwitchPosition.left);
                    refreshToolLists();
                    AppBuilder.of(context).rebuild();
                  });
                },
              ),
            ],
          ),
        ),
        GCWExpandableCard(
          title: i18n(context, 'settings_general_start'),
          child: Column(
            spacing: 12,
            children: [
              GCWIntegerSpinner(
                suppressTitleSpace: true,
                flexValues: const [2, 3],
                title: i18n(context, 'start_recentlyused'),
                value: Prefs.getInt(PREFERENCE_START_COUNT_RECENT),
                min: 1,
                max: MAX_START_ENTRIES,
                onChanged: (value) {
                  setState(() {
                    Prefs.setInt(PREFERENCE_START_COUNT_RECENT, value);
                    AppBuilder.of(context).rebuild();
                  });
                },
              ),
              GCWIntegerSpinner(
                suppressTitleSpace: true,
                flexValues: const [2, 3],
                title: i18n(context, 'start_frequentlyused'),
                value: Prefs.getInt(PREFERENCE_START_COUNT_FREQUENT),
                min: 1,
                max: MAX_START_ENTRIES,
                onChanged: (value) {
                  setState(() {
                    Prefs.setInt(PREFERENCE_START_COUNT_FREQUENT, value);
                    AppBuilder.of(context).rebuild();
                  });
                },
              ),
            ],
          ),
        ),
        GCWExpandableCard(
          title: i18n(context, 'settings_general_defaulttab'),
          child: Column(
            spacing: 12,
            children: [
              GCWTwoOptionsSwitch(
                suppressTopSpace: true,
                suppressBottomSpace: true,
                suppressTitleSpace: true,
                style: GCWSwitchstyle.button,
                title: i18n(context, 'settings_general_defaulttab_atstart'),
                value: Prefs.getBool(PREFERENCE_TABS_USE_DEFAULT_TAB)
                    ? GCWSwitchPosition.right
                    : GCWSwitchPosition.left,
                leftValue: i18n(context, 'settings_general_defaulttab_uselasttab'),
                rightValue:
                    i18n(context, 'settings_general_defaulttab_usedefaulttab'),
                onChanged: (value) {
                  setState(() {
                    Prefs.setBool(PREFERENCE_TABS_USE_DEFAULT_TAB,
                        value == GCWSwitchPosition.right);
                  });
                },
              ),
              if (Prefs.getBool(PREFERENCE_TABS_USE_DEFAULT_TAB))
                GCWDropDown<int>(
                  suppressTopSpace: true,
                  suppressBottomSpace: true,
                  value: validMainViewTab(Prefs.getInt(PREFERENCE_TABS_DEFAULT_TAB)),
                  // keys are the stored tab numbers, see MAINVIEW_TAB_START etc.
                  items: {
                    MAINVIEW_TAB_START: Row(children: [
                      Icon(Icons.home, color: themeColors().mainFont()),
                      Container(width: 10),
                      Text(i18n(context, 'common_tabs_start'))
                    ]),
                    MAINVIEW_TAB_TOOLS: Row(children: [
                      Icon(Icons.grid_view, color: themeColors().mainFont()),
                      Container(width: 10),
                      Text(i18n(context, 'common_tabs_tools'))
                    ]),
                    MAINVIEW_TAB_LINKS: Row(children: [
                      Icon(Icons.link, color: themeColors().mainFont()),
                      Container(width: 10),
                      const Text('Links')
                    ]),
                    MAINVIEW_TAB_GCC: Row(children: [
                      Image.asset(GCC_LOGO, width: 24, height: 24),
                      Container(width: 10),
                      const Text('GCC')
                    ]),
                    MAINVIEW_TAB_MOPSOS: Row(children: [
                      Image.asset(MOPSOS_LOGO, width: 24, height: 24),
                      Container(width: 10),
                      const Text('Mopsos')
                    ]),
                    MAINVIEW_TAB_FAVORITES: Row(children: [
                      Icon(Icons.star, color: themeColors().mainFont()),
                      Container(width: 10),
                      Text(i18n(context, 'common_tabs_favorites'))
                    ])
                  }.entries.where((item) => visibleMainViewTabs().contains(item.key)).map((MapEntry<int, Row> item) {
                    return GCWDropDownMenuItem(
                      value: item.key,
                      child: item.value,
                    );
                  }).toList(),
                  onChanged: (int value) {
                    setState(() {
                      Prefs.setInt(PREFERENCE_TABS_DEFAULT_TAB, value);
                    });
                  },
                ),
            ],
          ),
        ),
        GCWExpandableCard(
          title: i18n(context, 'settings_general_welcome'),
          child: Column(
            spacing: 12,
            children: [
              GCWTwoOptionsSwitch(
                suppressTopSpace: true,
                suppressBottomSpace: true,
                suppressTitleSpace: true,
                title: i18n(context, 'welcome_profile'),
                style: GCWSwitchstyle.button,
                value: Prefs.getString(PREFERENCE_WELCOME_PROFILE) ==
                        WELCOME_PROFILE_EXPERIENCED
                    ? GCWSwitchPosition.right
                    : GCWSwitchPosition.left,
                leftValue: i18n(context, 'welcome_profile_rookie'),
                rightValue: i18n(context, 'welcome_profile_experienced'),
                onChanged: (value) {
                  setState(() {
                    setWelcomeProfile(value == GCWSwitchPosition.left
                        ? WELCOME_PROFILE_ROOKIE
                        : WELCOME_PROFILE_EXPERIENCED);
                    AppBuilder.of(context).rebuild();
                  });
                },
              ),
              GCWOnOffSwitch(
                suppressTitleSpace: true,
                flexValues: const [2, 1, 0],
                value: !Prefs.getBool(PREFERENCE_WELCOME_DO_NOT_SHOW_AGAIN),
                title: i18n(context, 'settings_general_welcome_showatstart'),
                onChanged: (value) {
                  setState(() {
                    Prefs.setBool(PREFERENCE_WELCOME_DO_NOT_SHOW_AGAIN, !value);
                  });
                },
              ),
            ],
          ),
        ),
        GCWExpandableCard(
          title: i18n(context, 'settings_general_clipboard'),
          child: Column(
            spacing: 12,
            children: [
              GCWIntegerSpinner(
                suppressTitleSpace: true,
                flexValues: const [2, 3],
                title: i18n(context, 'settings_general_clipboard_maxitems'),
                value: Prefs.getInt(PREFERENCE_CLIPBOARD_MAX_ITEMS),
                min: 1,
                max: 100,
                onChanged: (value) {
                  setState(() {
                    Prefs.setInt(PREFERENCE_CLIPBOARD_MAX_ITEMS, value);
                  });
                },
              ),
              GCWIntegerSpinner(
                suppressTitleSpace: true,
                flexValues: const [2, 3],
                title:
                    i18n(context, 'settings_general_clipboard_keep.entries.in.days'),
                value: Prefs.getInt(PREFERENCE_CLIPBOARD_KEEP_ENTRIES_IN_DAYS),
                min: 1,
                max: 1000,
                onChanged: (value) {
                  setState(() {
                    Prefs.setInt(PREFERENCE_CLIPBOARD_KEEP_ENTRIES_IN_DAYS, value);
                  });
                },
              )
            ],
          ),
        ),
      ],
    );
  }
}
