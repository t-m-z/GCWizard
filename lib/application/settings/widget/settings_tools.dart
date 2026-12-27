import 'package:material_ui/material_ui.dart';
import 'package:gc_wizard/application/i18n/logic/app_localizations.dart';
import 'package:gc_wizard/application/settings/logic/preferences.dart';
import 'package:gc_wizard/common_widgets/dropdowns/gcw_dropdown.dart';
import 'package:gc_wizard/common_widgets/gcw_expandable_card.dart';
import 'package:gc_wizard/common_widgets/textfields/gcw_textfield.dart';
import 'package:gc_wizard/tools/science_and_technology/maya_calendar/logic/maya_calendar.dart';
import 'package:prefs/prefs.dart';

class ToolSettings extends StatefulWidget {
  const ToolSettings({super.key});

  @override
  _ToolSettingsState createState() => _ToolSettingsState();
}

class _ToolSettingsState extends State<ToolSettings> {
  late TextEditingController _chatGPTAPIKeyController;
  String _chatgpt_api_key = Prefs.getString(PREFERENCE_CHATGPT_API_KEY);

  late TextEditingController _inputControllerSHODAN;
  late TextEditingController _inputControllerWhoIs;
  late TextEditingController _inputControllerPT;
  late TextEditingController _inputControllerVT;
  late TextEditingController _inputControllerMail;
  late TextEditingController _inputControllerGreyNoise;

  String _currentInputMail = Prefs.getString(PREFERENCE_WTF_MAIL);
  String _currentInputSHODAN = Prefs.getString(PREFERENCE_WTF_SHODAN);
  String _currentInputPT = Prefs.getString(PREFERENCE_WTF_PT);
  String _currentInputVT = Prefs.getString(PREFERENCE_WTF_VT);
  String _currentInputWhoIs = Prefs.getString(PREFERENCE_WTF_WHOIS);
  String _currentInputGreyNoise = Prefs.getString(PREFERENCE_WTF_GREYNOISE);

  late TextEditingController _inputControllerOpenGTINDBApiKey;
  String _currentInputOpenGTINDBApiKey = Prefs.getString(PREFERENCE_EAN_DEFAULT_OPENGTIN_APIKEY);

  late TextEditingController _inputControllerW3WAPIKey;
  String _currentW3WAPIKey = Prefs.getString(PREFERENCE_COORD_DEFAULT_W3W_APIKEY);

  @override
  void initState() {
    super.initState();

    _chatGPTAPIKeyController = TextEditingController(text: _chatgpt_api_key);
    _inputControllerOpenGTINDBApiKey = TextEditingController(text: _currentInputOpenGTINDBApiKey);

    _inputControllerWhoIs = TextEditingController(text: _currentInputWhoIs);
    _inputControllerSHODAN = TextEditingController(text: _currentInputSHODAN);
    _inputControllerVT = TextEditingController(text: _currentInputVT);
    _inputControllerPT = TextEditingController(text: _currentInputPT);
    _inputControllerMail = TextEditingController(text: _currentInputMail);
    _inputControllerGreyNoise = TextEditingController(text: _currentInputGreyNoise);

    _inputControllerOpenGTINDBApiKey = TextEditingController(text: _currentInputOpenGTINDBApiKey);

    _inputControllerW3WAPIKey = TextEditingController(text: _currentW3WAPIKey.toString());
  }

  @override
  void dispose() {
    _chatGPTAPIKeyController.dispose();

    _inputControllerWhoIs.dispose();
    _inputControllerSHODAN.dispose();
    _inputControllerVT.dispose();
    _inputControllerPT.dispose();
    _inputControllerMail.dispose();
    _inputControllerGreyNoise.dispose();

    _inputControllerOpenGTINDBApiKey.dispose();

    _inputControllerW3WAPIKey.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        GCWExpandableCard(
          title: i18n(context, 'settings_mayacalendar_title'),
          child: GCWDropDown<String>(
            suppressTopSpace: true,
            suppressBottomSpace: true,
            value: Prefs.getString(PREFERENCE_MAYACALENDAR_CORRELATION),
            onChanged: (String value) {
              setState(() {
                Prefs.setString(PREFERENCE_MAYACALENDAR_CORRELATION, value);
              });
            },
            items: CORRELATION_SYSTEMS.entries.map((mode) {
              // Map<String, String> CORRELATION_SYSTEMS = {
              //   THOMPSON: 'Thompson (584283)',
              //   SMILEY: 'Smiley (482699)',
              //   WEITZEL: 'Weitzel (774078)',
              // };
              return GCWDropDownMenuItem(
                value: mode.key,
                child: mode.value,
              );
            }).toList(),
          ),
        ),
        GCWExpandableCard(
          title: i18n(context, 'settings_chatgpt_title'),
          child: GCWTextField(
            controller: _chatGPTAPIKeyController,
            onChanged: (text) {
              setState(() {
                _chatgpt_api_key = text;
                Prefs.setString(PREFERENCE_CHATGPT_API_KEY, _chatgpt_api_key);
              });
            },
          ),
        ),
        GCWExpandableCard(
          title: i18n(context, 'settings_wtf_title'),
          child: Column(
            spacing: 8,
            children: [
              GCWTextField(
                title: i18n(context, 'settings_wtf_virustotal'),
                suppressTopSpace: true,
                suppressBottomSpace: true,
                suppressTitleSpace: true,
                controller: _inputControllerVT,
                onChanged: (text) {
                  setState(() {
                    _currentInputVT = text;
                    Prefs.setString(PREFERENCE_WTF_VT, text);
                  });
                },
              ),
              GCWTextField(
                title: i18n(context, 'settings_wtf_passivetotal'),
                suppressTopSpace: true,
                suppressBottomSpace: true,
                suppressTitleSpace: true,
                controller: _inputControllerPT,
                onChanged: (text) {
                  setState(() {
                    _currentInputPT = text;
                    Prefs.setString(PREFERENCE_WTF_PT, text);
                  });
                },
              ),
              GCWTextField(
                title: i18n(context, 'settings_wtf_email'),
                suppressTopSpace: true,
                suppressBottomSpace: true,
                suppressTitleSpace: true,
                controller: _inputControllerMail,
                onChanged: (text) {
                  setState(() {
                    _currentInputMail = text;
                    Prefs.setString(PREFERENCE_WTF_MAIL, text);
                  });
                },
              ),
              GCWTextField(
                title: i18n(context, 'settings_wtf_shodan'),
                suppressTopSpace: true,
                suppressBottomSpace: true,
                suppressTitleSpace: true,
                controller: _inputControllerSHODAN,
                onChanged: (text) {
                  setState(() {
                    _currentInputSHODAN = text;
                    Prefs.setString(PREFERENCE_WTF_SHODAN, text);
                  });
                },
              ),
              GCWTextField(
                title: i18n(context, 'settings_wtf_whois'),
                suppressTopSpace: true,
                suppressBottomSpace: true,
                suppressTitleSpace: true,
                controller: _inputControllerWhoIs,
                onChanged: (text) {
                  setState(() {
                    _currentInputWhoIs = text;
                    Prefs.setString(PREFERENCE_WTF_WHOIS, text);
                  });
                },
              ),
              GCWTextField(
                title: i18n(context, 'settings_wtf_greynoise'),
                suppressTopSpace: true,
                suppressBottomSpace: true,
                suppressTitleSpace: true,
                controller: _inputControllerGreyNoise,
                onChanged: (text) {
                  setState(() {
                    _currentInputGreyNoise = text;
                    Prefs.setString(PREFERENCE_WTF_GREYNOISE, text);
                  });
                },
              ),
            ],
          ),
        ),
        GCWExpandableCard(
          title: i18n(context, 'settings_tools_defaultopengtindb_apikey'),
          child: GCWTextField(
            controller: _inputControllerOpenGTINDBApiKey,
            onChanged: (text) {
              setState(() {
                _currentInputOpenGTINDBApiKey = text;
                Prefs.setString(PREFERENCE_EAN_DEFAULT_OPENGTIN_APIKEY, text);
              });
            },
          ),
        ),
        GCWExpandableCard(
          title: i18n(context, 'settings_coordinates_defaultw3wapikey'),
          child: GCWTextField(
            controller: _inputControllerW3WAPIKey,
            onChanged: (value) {
              setState(() {
                _currentW3WAPIKey = value;
                Prefs.setString(PREFERENCE_COORD_DEFAULT_W3W_APIKEY, value);
              });
            },
          ),
        ),
      ],
    );
  }
}
