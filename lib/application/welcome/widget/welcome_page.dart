import 'package:gc_wizard/application/category_views/all_tools_view.dart';
import 'package:gc_wizard/application/i18n/logic/app_localizations.dart';
import 'package:gc_wizard/application/navigation/no_animation_material_page_route.dart';
import 'package:gc_wizard/application/settings/logic/preferences.dart';
import 'package:gc_wizard/application/theme/theme.dart';
import 'package:gc_wizard/application/theme/theme_colors.dart';
import 'package:gc_wizard/common_widgets/buttons/gcw_button.dart';
import 'package:gc_wizard/common_widgets/dividers/gcw_text_divider.dart';
import 'package:gc_wizard/common_widgets/switches/gcw_switch.dart';
import 'package:material_ui/material_ui.dart';
import 'package:prefs/prefs.dart';

class WelcomePage extends StatefulWidget {
  const WelcomePage({super.key});

  @override
  _WelcomePageState createState() => _WelcomePageState();
}

class _WelcomePageState extends State<WelcomePage> {
  static const _LOGO_SIZE = 128.0;
  static const _SECTION_SPACE = 40.0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(DEFAULT_DESCRIPTION_MARGIN),
          child: Column(
            children: <Widget>[
              const SizedBox(height: _SECTION_SPACE / 2),
              Image.asset(applogoFilename(), width: _LOGO_SIZE, height: _LOGO_SIZE),
              const SizedBox(height: DEFAULT_DESCRIPTION_MARGIN),
              Text(
                i18n(context, 'welcome_title'),
                textAlign: TextAlign.center,
                style: gcwTextStyle(fontSize: defaultFontSize() + 6),
              ),
              const SizedBox(height: _SECTION_SPACE),
              GCWTextDivider(text: i18n(context, 'welcome_profile')),
              _buildProfileButton(WELCOME_PROFILE_ROOKIE),
              _buildProfileButton(WELCOME_PROFILE_EXPERIENCED),
              const SizedBox(height: _SECTION_SPACE),
              _buildSwitch(
                title: i18n(context, 'welcome_donotshowagain'),
                description: i18n(context, 'welcome_donotshowagain_description'),
                value: Prefs.getBool(PREFERENCE_WELCOME_DO_NOT_SHOW_AGAIN),
                onChanged: (value) {
                  setState(() {
                    Prefs.setBool(PREFERENCE_WELCOME_DO_NOT_SHOW_AGAIN, value);
                  });
                },
              ),
              const SizedBox(height: _SECTION_SPACE),
              GCWButton(text: i18n(context, 'common_start'), onPressed: _openMainView),
            ],
          ),
        ),
      ),
    );
  }

  // The profiles exclude each other: Selecting one deselects the other one.
  Widget _buildProfileButton(String profile) {
    var selected = Prefs.getString(PREFERENCE_WELCOME_PROFILE) == profile;
    var textColor = selected ? themeColors().dialogText() : themeColors().mainFont();

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: DOUBLE_DEFAULT_MARGIN),
      child: Semantics(
        selected: selected,
        inMutuallyExclusiveGroup: true,
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: selected ? themeColors().secondary() : themeColors().primaryBackground(),
            side: BorderSide(color: themeColors().secondary()),
            padding: const EdgeInsets.all(DEFAULT_DESCRIPTION_MARGIN),
          ),
          onPressed: () => _selectProfile(profile),
          child: Row(
            children: <Widget>[
              Icon(selected ? Icons.radio_button_checked : Icons.radio_button_unchecked, color: textColor),
              const SizedBox(width: DEFAULT_DESCRIPTION_MARGIN),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(i18n(context, 'welcome_profile_$profile'), style: gcwTextStyle().copyWith(color: textColor)),
                    Text(i18n(context, 'welcome_profile_${profile}_description'),
                        style: gcwDescriptionTextStyle().copyWith(color: textColor)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _selectProfile(String profile) {
    if (Prefs.getString(PREFERENCE_WELCOME_PROFILE) == profile) return;

    setState(() {
      Prefs.setString(PREFERENCE_WELCOME_PROFILE, profile);

      // Rookies get the hints in the tool lists, experienced users do not
      var showHints = profile == WELCOME_PROFILE_ROOKIE;
      Prefs.setBool(PREFERENCE_TOOLLIST_SHOW_DESCRIPTIONS, showHints);
      Prefs.setBool(PREFERENCE_TOOLLIST_SHOW_EXAMPLES, showHints);
    });
  }

  Widget _buildSwitch(
      {required String title,
      required String description,
      required bool value,
      required void Function(bool) onChanged}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: DOUBLE_DEFAULT_MARGIN),
      child: MergeSemantics(
        child: Row(
          children: <Widget>[
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(title, style: gcwTextStyle()),
                  Text(description, style: gcwDescriptionTextStyle()),
                ],
              ),
            ),
            const SizedBox(width: DEFAULT_DESCRIPTION_MARGIN),
            GCWSwitch(
              value: value,
              onChanged: onChanged,
              activeThumbColor: themeColors().switchThumb2(),
              activeTrackColor: themeColors().switchTrack2(),
              inactiveThumbColor: themeColors().switchThumb1(),
              inactiveTrackColor: themeColors().switchTrack1(),
            ),
          ],
        ),
      ),
    );
  }

  void _openMainView() {
    Navigator.pushReplacement(context, NoAnimationMaterialPageRoute<Object?>(builder: (context) => MainView()));
  }
}
