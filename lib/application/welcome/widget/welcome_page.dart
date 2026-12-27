import 'package:gc_wizard/application/category_views/all_tools_view.dart';
import 'package:gc_wizard/application/i18n/logic/app_localizations.dart';
import 'package:gc_wizard/application/navigation/no_animation_material_page_route.dart';
import 'package:gc_wizard/application/settings/logic/preferences.dart';
import 'package:gc_wizard/application/theme/theme.dart';
import 'package:gc_wizard/application/theme/theme_colors.dart';
import 'package:gc_wizard/application/welcome/logic/welcome_profile.dart';
import 'package:gc_wizard/common_widgets/buttons/gcw_button.dart';
import 'package:gc_wizard/common_widgets/dividers/gcw_text_divider.dart';
import 'package:gc_wizard/common_widgets/switches/gcw_switch.dart';
import 'package:gc_wizard/common_widgets/switches/gcw_twooptions_switch.dart';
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
              const SizedBox(height: DEFAULT_DESCRIPTION_MARGIN),
              Text(
                i18n(context, 'welcome_subtitle'),
                textAlign: TextAlign.center,
                style: gcwTextStyle(fontSize: defaultFontSize() + 3),
              ),
              const SizedBox(height: _SECTION_SPACE),
              GCWTextDivider(text: i18n(context, 'welcome_profile')),
              _buildProfileSelection(),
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

  Widget _buildProfileSelection() {
    return Column(
      children: <Widget>[
        GCWTwoOptionsSwitch(
          notitle: true,
          style: GCWSwitchstyle.button,
          suppressTopSpace: true,
          suppressBottomSpace: true,
          value: Prefs.getString(PREFERENCE_WELCOME_PROFILE) == WELCOME_PROFILE_EXPERIENCED
              ? GCWSwitchPosition.right
              : GCWSwitchPosition.left,
          leftValue: i18n(context, 'welcome_profile_rookie'),
          rightValue: i18n(context, 'welcome_profile_experienced'),
          onChanged: (value) {
            setState(() {
              setWelcomeProfile(value == GCWSwitchPosition.left ? WELCOME_PROFILE_ROOKIE : WELCOME_PROFILE_EXPERIENCED);
            });
          },
        ),
        // each description is placed below its option
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            _buildProfileDescription('welcome_profile_rookie_description'),
            const SizedBox(width: DEFAULT_DESCRIPTION_MARGIN),
            _buildProfileDescription('welcome_profile_experienced_description'),
          ],
        ),
      ],
    );
  }

  Widget _buildProfileDescription(String key) {
    return Expanded(
      child: Text(i18n(context, key), textAlign: TextAlign.center, style: gcwDescriptionTextStyle()),
    );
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
