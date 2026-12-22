import 'package:material_ui/material_ui.dart';
import 'package:gc_wizard/application/category_views/tabs.dart';
import 'package:gc_wizard/application/i18n/logic/app_localizations.dart';
import 'package:gc_wizard/application/main_menu/about.dart';
import 'package:gc_wizard/application/main_menu/call_for_contribution.dart';
import 'package:gc_wizard/application/main_menu/changelog.dart';
import 'package:gc_wizard/application/main_menu/nightly.dart';
import 'package:gc_wizard/application/navigation/no_animation_material_page_route.dart';
import 'package:gc_wizard/application/settings/widget/settings_coordinates.dart';
import 'package:gc_wizard/application/settings/widget/settings_general.dart';
import 'package:gc_wizard/application/settings/widget/settings_saverestore.dart';
import 'package:gc_wizard/application/settings/widget/settings_tools.dart';
import 'package:gc_wizard/application/theme/theme.dart';
import 'package:gc_wizard/application/theme/theme_colors.dart';
import 'package:gc_wizard/application/tools/widget/gcw_tool.dart';
import 'package:gc_wizard/application/tools/widget/gcw_toollist.dart';
import 'package:provider/provider.dart';

/// Shows the main menu as a modal bottom sheet.
Future<void> showMainMenu(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true, // the sheet may grow when the settings are expanded
    useSafeArea: true,
    showDragHandle: true,
    backgroundColor: themeColors().primaryBackground(),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
    ),
    clipBehavior: Clip.antiAlias,
    builder: (context) => _buildMainMenu(context),
  );
}

Widget _buildMainMenu(BuildContext context) {
  var menuEntries = <Widget>[];
  menuEntries.add(_buildSettingsItem(context));

  final otherMenuItems = [
    _CategoryMetaData(filterFirstTool(Changelog), Icons.show_chart),
    _CategoryMetaData(filterFirstTool(Nightly), Icons.data_exploration),
    _CategoryMetaData(filterFirstTool(About), Icons.info)
  ];

  menuEntries.addAll(otherMenuItems.map((_CategoryMetaData item) {
    return _buildMenuItem(context, item);
  }).toList());

  var footer = ListTile(
    tileColor: themeColors().dialog(),
    leading: Icon(Icons.group, color: themeColors().dialogText()),
    title: Text(
      i18n(context, 'mainmenu_callforcontribution_title'),
      style: TextStyle(fontWeight: FontWeight.bold, color: themeColors().dialogText(), fontSize: defaultFontSize()),
    ),
    onTap: () => _closeMenuOpenTool(context, filterFirstTool(CallForContribution)),
  );

  return SafeArea(
    top: false,
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Flexible(
          child: SingleChildScrollView(
            child: Column(children: menuEntries),
          ),
        ),
        footer,
      ],
    ),
  );
}

void _closeMenuOpenTool(BuildContext context, GCWTool tool) {
  final model = context.read<TabsModel>();
  Navigator.pop(context);

  model.tabs[model.currentTabIndex].navKey.currentState?.push(
    NoAnimationMaterialPageRoute<Object?>(
      settings: RouteSettings(name: Uri.encodeComponent(tool.toolName ?? '')),
      builder: (context) => tool,
    ),
  );
}

class _CategoryMetaData {
  final GCWTool tool;
  final String? toolName;
  final IconData icon;

  _CategoryMetaData(this.tool, this.icon, [this.toolName]);
}

ExpansionTile _buildSettingsItem(BuildContext context) {
  // TODO class type
  final settingsItems = [
    _CategoryMetaData(
      filterFirstTool(GeneralSettings),
      Icons.settings,
      i18n(context, 'mainmenu_settings_general_title'),
    ),
    _CategoryMetaData(
      filterFirstTool(CoordinatesSettings),
      Icons.language,
      i18n(context, 'mainmenu_settings_coordinates_title'),
    ),
    _CategoryMetaData(
      filterFirstTool(ToolSettings),
      Icons.category,
      i18n(context, 'mainmenu_settings_tools_title'),
    ),
    _CategoryMetaData(
      filterFirstTool(SaveRestoreSettings),
      Icons.save,
      i18n(context, 'mainmenu_settings_saverestore_title'),
    )
  ];

  return ExpansionTile(
      title: Text(i18n(context, 'mainmenu_settings_title'), style: _menuItemStyle()),
      iconColor: themeColors().secondary(),
      collapsedIconColor: themeColors().secondary(),
      leading: Icon(
        Icons.settings,
        color: themeColors().mainFont(),
      ),
      children: settingsItems.map((item) {
        return Padding(padding: const EdgeInsets.only(left: 25), child: _buildMenuItem(context, item));
      }).toList());
}

ListTile _buildMenuItem(BuildContext context, _CategoryMetaData item) {
  return ListTile(
      leading: Icon(
        item.icon,
        color: themeColors().mainFont(),
      ),
      title: Text(item.toolName ?? item.tool.toolName ?? '', style: _menuItemStyle()),
      onTap: () {
        _closeMenuOpenTool(context, item.tool);
      });
}

TextStyle _menuItemStyle() {
  return TextStyle(color: themeColors().mainFont(), fontSize: defaultFontSize(), fontWeight: FontWeight.normal);
}
