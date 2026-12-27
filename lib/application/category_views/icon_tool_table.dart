import 'package:material_ui/material_ui.dart';
import 'package:gc_wizard/application/i18n/logic/app_localizations.dart';
import 'package:gc_wizard/application/navigation/no_animation_material_page_route.dart';
import 'package:gc_wizard/application/theme/theme.dart';
import 'package:gc_wizard/application/tools/widget/gcw_tool.dart';
import 'package:gc_wizard/application/tools/widget/gcw_toollist.dart';

const _ICON_SIZE = 75.0;

const _COLUMNS_PORTRAIT = 5;
const _COLUMNS_LANDSCAPE = 10;

class IconToolEntry {
  /// Name of the PNG file in the icon path, without extension
  final String icon;

  /// Widget type of the GC Wizard tool; if null, the entry is greyed out and not tappable
  final Type? toolType;

  /// i18n key of the label, if it differs from the title of the tool
  final String? titleKey;

  /// Untranslated label, if it differs from the title of the tool or if there is no tool
  final String? title;

  const IconToolEntry(this.icon, this.toolType, {this.titleKey, this.title})
      : assert(toolType != null || titleKey != null || title != null);
}

/// Table of tools with large icons, used by the views which imitate other geocaching apps
class IconToolTable extends StatelessWidget {
  /// Asset directory of the icons, with trailing slash
  final String iconPath;
  final List<IconToolEntry> entries;

  const IconToolTable({super.key, required this.iconPath, required this.entries});

  @override
  Widget build(BuildContext context) {
    final columns = MediaQuery.of(context).orientation == Orientation.portrait
        ? _COLUMNS_PORTRAIT
        : _COLUMNS_LANDSCAPE;

    final rows = <TableRow>[];
    for (var start = 0; start < entries.length; start += columns) {
      rows.add(TableRow(
        children: List<Widget>.generate(columns, (column) {
          final index = start + column;
          return index < entries.length ? _buildEntry(context, entries[index]) : Container();
        }),
      ));
    }

    return SingleChildScrollView(
      scrollDirection: Axis.vertical,
      child: Table(children: rows),
    );
  }

  String _label(BuildContext context, IconToolEntry entry, GCWTool? tool) {
    if (entry.title != null) return entry.title!;
    if (entry.titleKey != null) return i18n(context, entry.titleKey!);
    return tool == null ? '' : toolName(context, tool);
  }

  Widget _buildEntry(BuildContext context, IconToolEntry entry) {
    final toolType = entry.toolType;
    final tool = toolType == null ? null : filterFirstTool(toolType);

    final content = Column(
      children: [
        Image.asset('$iconPath${entry.icon}.png', width: _ICON_SIZE, height: _ICON_SIZE),
        Text(_label(context, entry, tool), textAlign: TextAlign.center),
      ],
    );

    return Padding(
      padding: const EdgeInsets.all(DOUBLE_DEFAULT_MARGIN),
      child: tool == null
          ? Opacity(opacity: 0.35, child: content)
          : GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => Navigator.push(
                  context, NoAnimationMaterialPageRoute<GCWTool>(builder: (context) => tool)),
              child: content,
            ),
    );
  }
}
