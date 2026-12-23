import 'dart:ui';

import 'package:gc_wizard/application/app_builder.dart';
import 'package:gc_wizard/application/category_views/all_tools_view.dart';
import 'package:gc_wizard/application/category_views/tabs.dart';
import 'package:gc_wizard/application/i18n/logic/app_localizations.dart';
import 'package:gc_wizard/application/navigation/no_animation_material_page_route.dart';
import 'package:gc_wizard/application/settings/logic/preferences.dart';
import 'package:gc_wizard/application/theme/theme.dart';
import 'package:gc_wizard/application/theme/theme_colors.dart';
import 'package:gc_wizard/application/tools/widget/gcw_tool.dart';
import 'package:gc_wizard/common_widgets/gcw_snackbar.dart';
import 'package:gc_wizard/utils/constants.dart';
import 'package:material_ui/material_ui.dart';
import 'package:prefs/prefs.dart';
import 'package:provider/provider.dart';

class GCWCategoryListEntry {
  final GCWTool tool;
  final IconData? icon;
  final int toolCount;

  const GCWCategoryListEntry({required this.tool, required this.icon, required this.toolCount});
}

/// Compact list of the tool categories: icon, name, number of tools and a chevron
class GCWCategoryList extends StatelessWidget {
  final List<GCWCategoryListEntry> entries;

  const GCWCategoryList({super.key, required this.entries});

  @override
  Widget build(BuildContext context) {
    return ScrollConfiguration(
      behavior: ScrollConfiguration.of(context).copyWith(
        dragDevices: {PointerDeviceKind.touch, PointerDeviceKind.mouse},
      ),
      child: ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),
        itemCount: entries.length,
        separatorBuilder: (context, index) => const Divider(height: 1),
        itemBuilder: (context, index) => _buildRow(context, entries[index]),
      ),
    );
  }

  Widget _buildRow(BuildContext context, GCWCategoryListEntry entry) {
    final tool = entry.tool;

    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 12),
      minLeadingWidth: 24,
      leading: Icon(entry.icon, color: themeColors().secondary()),
      title: Text(tool.toolName ?? UNKNOWN_ELEMENT, style: gcwBoldTextStyle()),
      subtitle: _buildDescription(tool),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            entry.toolCount == 1
                ? i18n(context, 'common_toolcount_one')
                : i18n(context, 'common_toolcount', parameters: [entry.toolCount]),
            style: gcwDescriptionTextStyle(),
          ),
          const SizedBox(width: 10),
          Icon(Icons.chevron_right, color: themeColors().mainFont()),
        ],
      ),
      onLongPress: () {
        context.read<TabsModel>().addTab(tool);
        showSnackBar(i18n(context, 'tabs_tab_created', parameters: [tool.toolName]), context);
      },
      onTap: () {
        Navigator.push(
          context,
          NoAnimationMaterialPageRoute<Object?>(
            settings: RouteSettings(name: Uri.encodeComponent(tool.toolName ?? '')),
            builder: (context) => tool,
          ),
        );
        refreshToolLists();
        AppBuilder.of(context).rebuild();
      },
    );
  }

  Widget? _buildDescription(GCWTool tool) {
    final description = tool.description ?? '';
    if (description.isEmpty || !Prefs.getBool(PREFERENCE_TOOLLIST_SHOW_DESCRIPTIONS)) return null;

    return Text(description, style: gcwDescriptionTextStyle());
  }
}
