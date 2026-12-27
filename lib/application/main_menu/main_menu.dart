import 'package:gc_wizard/application/app_builder.dart';
import 'package:gc_wizard/application/category_views/all_tools_view.dart';
import 'package:gc_wizard/application/category_views/tabs.dart';
import 'package:gc_wizard/application/i18n/logic/app_localizations.dart';
import 'package:gc_wizard/application/main_menu/about.dart';
import 'package:gc_wizard/application/main_menu/call_for_contribution.dart';
import 'package:gc_wizard/application/main_menu/changelog.dart';
import 'package:gc_wizard/application/main_menu/nightly.dart';
import 'package:gc_wizard/application/navigation/no_animation_material_page_route.dart';
import 'package:gc_wizard/application/settings/logic/preferences.dart';
import 'package:gc_wizard/application/settings/widget/settings_coordinates.dart';
import 'package:gc_wizard/application/settings/widget/settings_general.dart';
import 'package:gc_wizard/application/settings/widget/settings_saverestore.dart';
import 'package:gc_wizard/application/settings/widget/settings_tools.dart';
import 'package:gc_wizard/application/theme/theme.dart';
import 'package:gc_wizard/application/theme/theme_colors.dart';
import 'package:gc_wizard/application/tools/widget/gcw_tool.dart';
import 'package:gc_wizard/application/tools/widget/gcw_toolcard.dart';
import 'package:gc_wizard/application/tools/widget/gcw_toollist.dart';
import 'package:gc_wizard/application/welcome/logic/welcome_profile.dart';
import 'package:gc_wizard/common_widgets/switches/gcw_switch.dart';
import 'package:gc_wizard/utils/ui_dependent_utils/common_widget_utils.dart';
import 'package:material_ui/material_ui.dart';
import 'package:prefs/prefs.dart';
import 'package:provider/provider.dart';

const _ROW_PADDING = 16.0;
const _ICON_SIZE = 24.0;
const _SUB_ENTRY_INDENT = 24.0;
const _EXPAND_DURATION = Duration(milliseconds: 200);

/// Shows the main menu as a modal bottom sheet.
Future<void> showMainMenu(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true, // the sheet may grow when the settings are expanded
    useSafeArea: true,
    showDragHandle: true,
    backgroundColor: themeColors().startCard(),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    clipBehavior: Clip.antiAlias,
    builder: (context) => const MainMenu(),
  );
}

class MainMenu extends StatefulWidget {
  const MainMenu({super.key});

  @override
  _MainMenuState createState() => _MainMenuState();
}

class _MainMenuState extends State<MainMenu> {
  var _settingsExpanded = false;
  var _skinsExpanded = false;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              i18n(context, 'common_app_title'),
              style: gcwBoldTextStyle().copyWith(fontSize: defaultFontSize() + 2),
            ),
            const SizedBox(height: 12),
            _buildCard([
              _buildExpertModeRow(),
              _buildSettingsRow(),
              _buildToolRow(
                Icons.save_outlined,
                i18n(context, 'mainmenu_settings_saverestore_title'),
                SaveRestoreSettings,
              ),
            ]),
            const SizedBox(height: 16),
            _buildCard([
              _MenuRow(
                icon: const _MenuIcon(Icons.book_outlined),
                title: i18n(context, 'mainmenu_manual_title'),
                onTap: _openManual,
              ),
              _buildToolRow(Icons.format_list_bulleted, i18n(context, 'mainmenu_changelog_title'), Changelog),
              _buildToolRow(Icons.nights_stay_outlined, i18n(context, 'mainmenu_nightly_title'), Nightly),
              _buildToolRow(Icons.info_outline, i18n(context, 'mainmenu_about_app'), About),
              _buildToolRow(Icons.favorite_border, i18n(context, 'mainmenu_contribute'), CallForContribution),
            ]),
          ],
        ),
      ),
    );
  }

  Widget _buildCard(List<Widget> rows) {
    return GCWToolCard(color: themeColors().primaryBackground(), dividerIndent: _ROW_PADDING, rows: rows);
  }

  Widget _buildToolRow(IconData icon, String title, Type toolType, {double indent = 0}) {
    return _MenuRow(
      icon: _MenuIcon(icon),
      title: title,
      indent: indent,
      onTap: () => _openTool(filterFirstTool(toolType)),
    );
  }

  /// The expert mode is the profile "experienced" of the welcome page
  Widget _buildExpertModeRow() {
    return _MenuSwitchRow(
      title: i18n(context, 'mainmenu_expertmode_title'),
      description: i18n(context, 'mainmenu_expertmode_description'),
      boldTitle: true,
      value: Prefs.getString(PREFERENCE_WELCOME_PROFILE) == WELCOME_PROFILE_EXPERIENCED,
      onChanged: (value) {
        setState(() => setWelcomeProfile(value ? WELCOME_PROFILE_EXPERIENCED : WELCOME_PROFILE_ROOKIE));
        AppBuilder.of(context).rebuild();
      },
    );
  }

  Widget _buildSettingsRow() {
    final general = i18n(context, 'mainmenu_settings_general_title');
    final coordinates = i18n(context, 'mainmenu_settings_coordinates_title');
    final tools = i18n(context, 'mainmenu_settings_tools_title');
    final skins = i18n(context, 'mainmenu_settings_skins_title');

    return _ExpandableMenuRow(
      icon: Icons.settings_outlined,
      title: i18n(context, 'mainmenu_settings_title'),
      description: [general, coordinates, tools, skins].join(', '),
      isExpanded: _settingsExpanded,
      onTap: () => setState(() => _settingsExpanded = !_settingsExpanded),
      children: [
        _buildToolRow(Icons.tune, general, GeneralSettings, indent: _SUB_ENTRY_INDENT),
        _buildToolRow(Icons.language, coordinates, CoordinatesSettings, indent: _SUB_ENTRY_INDENT),
        _buildToolRow(Icons.category_outlined, tools, ToolSettings, indent: _SUB_ENTRY_INDENT),
        _ExpandableMenuRow(
          icon: Icons.palette_outlined,
          title: skins,
          indent: _SUB_ENTRY_INDENT,
          isExpanded: _skinsExpanded,
          onTap: () => setState(() => _skinsExpanded = !_skinsExpanded),
          children: [
            _buildSkinRow('GCC', GCC_LOGO, PREFERENCE_SKIN_GCC),
            _buildSkinRow('Mopsos', MOPSOS_LOGO, PREFERENCE_SKIN_MOPSOS),
          ],
        ),
      ],
    );
  }

  /// Shows or hides the page of a skin in the main view
  Widget _buildSkinRow(String title, String logo, String preference) {
    return _MenuSwitchRow(
      icon: Image.asset(logo, width: _ICON_SIZE, height: _ICON_SIZE),
      title: title,
      indent: 2 * _SUB_ENTRY_INDENT,
      value: Prefs.getBool(preference),
      onChanged: (value) {
        setState(() {
          Prefs.setBool(preference, value);
        });
        context.read<TabsModel>().refreshMainView();
      },
    );
  }

  void _openManual() {
    final url = i18n(context, 'mainmenu_manual_url');
    Navigator.pop(context);
    launchUrl(Uri.parse(url));
  }

  void _openTool(GCWTool tool) {
    final model = context.read<TabsModel>();
    Navigator.pop(context);

    model.tabs[model.currentTabIndex].navKey.currentState?.push(
      NoAnimationMaterialPageRoute<Object?>(
        settings: RouteSettings(name: Uri.encodeComponent(tool.toolName ?? '')),
        builder: (context) => tool,
      ),
    );
  }
}

class _MenuIcon extends StatelessWidget {
  final IconData icon;

  const _MenuIcon(this.icon);

  @override
  Widget build(BuildContext context) {
    return Icon(icon, size: _ICON_SIZE, color: themeColors().listSubtitle());
  }
}

class _MenuRow extends StatelessWidget {
  final Widget? icon;
  final String title;
  final String? description;
  final bool boldTitle;
  final double indent;
  final Widget? trailing;
  final void Function() onTap;

  const _MenuRow({
    this.icon,
    required this.title,
    this.description,
    this.boldTitle = false,
    this.indent = 0,
    this.trailing,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 52),
        child: Padding(
          padding: EdgeInsets.fromLTRB(_ROW_PADDING + indent, 6, _ROW_PADDING, 6),
          child: Row(
            children: [
              if (icon != null) Padding(padding: const EdgeInsets.only(right: 12), child: icon),
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: boldTitle ? gcwBoldTextStyle() : gcwTextStyle()),
                    if (description != null) Text(description!, style: gcwDescriptionTextStyle()),
                  ],
                ),
              ),
              if (trailing != null) trailing!,
            ],
          ),
        ),
      ),
    );
  }
}

class _MenuSwitchRow extends StatelessWidget {
  final Widget? icon;
  final String title;
  final String? description;
  final bool boldTitle;
  final double indent;
  final bool value;
  final void Function(bool) onChanged;

  const _MenuSwitchRow({
    this.icon,
    required this.title,
    this.description,
    this.boldTitle = false,
    this.indent = 0,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return MergeSemantics(
      child: _MenuRow(
        icon: icon,
        title: title,
        description: description,
        boldTitle: boldTitle,
        indent: indent,
        trailing: GCWSwitch(
          value: value,
          onChanged: onChanged,
          activeThumbColor: themeColors().switchThumb2(),
          activeTrackColor: themeColors().switchTrack2(),
          inactiveThumbColor: themeColors().switchThumb1(),
          inactiveTrackColor: themeColors().switchTrack1(),
        ),
        onTap: () => onChanged(!value),
      ),
    );
  }
}

/// Row which shows further rows below it when it is tapped
class _ExpandableMenuRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? description;
  final double indent;
  final bool isExpanded;
  final void Function() onTap;
  final List<Widget> children;

  const _ExpandableMenuRow({
    required this.icon,
    required this.title,
    this.description,
    this.indent = 0,
    required this.isExpanded,
    required this.onTap,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedSize(
      duration: _EXPAND_DURATION,
      alignment: Alignment.topCenter,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Semantics(
            expanded: isExpanded,
            child: _MenuRow(
              icon: _MenuIcon(icon),
              title: title,
              description: description,
              indent: indent,
              trailing: AnimatedRotation(
                turns: isExpanded ? 0.5 : 0,
                duration: _EXPAND_DURATION,
                child: const _MenuIcon(Icons.expand_more),
              ),
              onTap: onTap,
            ),
          ),
          if (isExpanded) ...children,
        ],
      ),
    );
  }
}
