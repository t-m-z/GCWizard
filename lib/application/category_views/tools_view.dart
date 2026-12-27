import 'dart:ui';

import 'package:gc_wizard/application/category_views/all_tools_selection.dart';
import 'package:gc_wizard/application/category_views/tabs.dart';
import 'package:gc_wizard/application/i18n/logic/app_localizations.dart';
import 'package:gc_wizard/application/settings/logic/preferences.dart';
import 'package:gc_wizard/application/theme/theme.dart';
import 'package:gc_wizard/application/theme/theme_colors.dart';
import 'package:gc_wizard/application/tools/widget/gcw_tool.dart';
import 'package:gc_wizard/application/tools/widget/gcw_toolcard.dart';
import 'package:gc_wizard/common_widgets/gcw_snackbar.dart';
import 'package:gc_wizard/utils/constants.dart';
import 'package:material_ui/material_ui.dart';
import 'package:prefs/prefs.dart';
import 'package:provider/provider.dart';

class ToolCategoryEntry {
  final GCWTool tool;
  final IconData? icon;
  final int toolCount;

  const ToolCategoryEntry({required this.tool, required this.icon, required this.toolCount});
}

/// Tools page: entry to the list of all tools, below it the tool categories
class ToolsView extends StatelessWidget {
  final List<GCWTool> allTools;
  final List<ToolCategoryEntry> categories;

  const ToolsView({super.key, required this.allTools, required this.categories});

  @override
  Widget build(BuildContext context) {
    return ScrollConfiguration(
      behavior: ScrollConfiguration.of(context).copyWith(
        dragDevices: {PointerDeviceKind.touch, PointerDeviceKind.mouse},
      ),
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        children: [
          GCWToolCard(rows: [_buildAllToolsRow(context)]),
          Padding(
            padding: const EdgeInsets.only(top: 20, bottom: 12),
            child: Text(
              i18n(context, 'common_tabs_categories'),
              style: gcwBoldTextStyle().copyWith(fontSize: defaultFontSize() + 2),
            ),
          ),
          GCWToolCard(rows: categories.map((entry) => _buildCategoryRow(context, entry)).toList()),
        ],
      ),
    );
  }

  Widget _buildAllToolsRow(BuildContext context) {
    final title = i18n(context, 'toolsview_alltools');
    final isAlphabetical = !Prefs.getBool(PREFERENCE_TOOL_COUNT_SORT);

    return _ToolsViewRow(
      icon: Icons.format_list_bulleted,
      title: isAlphabetical ? title + ' (A–Z)' : title,
      count: i18n(context, 'toolsview_entrycount', parameters: [allTools.length]),
      createTool: () => GCWTool(
        tool: AllToolsSelection(toolList: allTools),
        toolName: title,
        id: 'alltools',
        suppressAppBarButtons: true,
      ),
    );
  }

  Widget _buildCategoryRow(BuildContext context, ToolCategoryEntry entry) {
    return _ToolsViewRow(
      icon: entry.icon,
      title: entry.tool.toolName ?? UNKNOWN_ELEMENT,
      description: entry.tool.description,
      count: entry.toolCount == 1
          ? i18n(context, 'common_toolcount_one')
          : i18n(context, 'common_toolcount', parameters: [entry.toolCount]),
      createTool: () => entry.tool,
    );
  }
}

/// Icon, name, description (depending on the settings), number of tools and a chevron
class _ToolsViewRow extends StatelessWidget {
  final IconData? icon;
  final String title;
  final String? description;
  final String count;
  final GCWTool Function() createTool;

  const _ToolsViewRow({
    required this.icon,
    required this.title,
    this.description,
    required this.count,
    required this.createTool,
  });

  @override
  Widget build(BuildContext context) {
    final descriptionText = description ?? '';
    final showDescription = descriptionText.isNotEmpty && Prefs.getBool(PREFERENCE_TOOLLIST_SHOW_DESCRIPTIONS);

    return InkWell(
      onTap: () => openTool(context, createTool()),
      onLongPress: () {
        final tool = createTool();
        context.read<TabsModel>().addTab(tool);
        showSnackBar(i18n(context, 'tabs_tab_created', parameters: [tool.toolName]), context);
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            Icon(icon, color: themeColors().secondary()),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: gcwBoldTextStyle()),
                  if (showDescription) Text(descriptionText, style: gcwDescriptionTextStyle()),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Text(count, style: gcwDescriptionTextStyle()),
            const SizedBox(width: 10),
            Icon(Icons.chevron_right, color: themeColors().mainFont()),
          ],
        ),
      ),
    );
  }
}
