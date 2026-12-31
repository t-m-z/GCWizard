/// Info-Panel rechts neben einer Toolliste, nur auf breiten Bildschirmen
/// (ui:APP-107/108). Es zeigt die Zeile unter der Maus oder mit dem Fokus.
library;

import 'dart:math' as math;

import 'package:gcw_core/gcw_core.dart';
import 'package:material_ui/material_ui.dart';

import 'l10n.dart';
import 'tokens.dart';
import 'tool_summary.dart';
import 'tool_tile.dart';

class ToolDetailPanel extends StatelessWidget {
  /// Ein Tool mit den Angaben seiner Zeile.
  ToolDetailPanel.tool(
    ToolDefinition tool, {
    super.key,
    required this.locale,
    required this.info,
    required this.onOpen,
  }) : title = tr(locale, tool.titleKey),
       category = categoryTitle(locale, tool),
       description = tr(
         locale,
         tool.descriptionKey ?? 'tool_info.no_description',
       ),
       example = switch (tool.exampleKey) {
         final key? => tr(locale, key),
         null => null,
       };

  /// Eine Gruppe mit ihren [members].
  ToolDetailPanel.group(
    String group, {
    super.key,
    required this.locale,
    required List<ToolDefinition> members,
    required this.onOpen,
  }) : title = tr(locale, group),
       category = toolCount(locale, members.length),
       description = tr(
         locale,
         groupDescriptionKeys[group] ?? 'tool_info.no_description',
       ),
       example = null,
       info = ToolTileInfo.none;

  final String title;
  final String category;
  final String description;
  final String? example;
  final String locale;
  final ToolTileInfo info;
  final VoidCallback onOpen;

  /// 22 em, bei großer Schrift höchstens zwei Fünftel der Fläche.
  static double widthOf(BuildContext context, double available) => math.min(
    MediaQuery.textScalerOf(context).scale(16) * 22,
    available * 0.4,
  );

  ToolTileAction? _action(String id) =>
      info.actions.where((action) => action.id == id).firstOrNull;

  @override
  Widget build(BuildContext context) {
    final tokens = GcwTokens.of(context);
    final star = _action('favorite');
    final newTab = _action('new_tab');
    return DecoratedBox(
      key: const ValueKey('tool_panel'),
      decoration: BoxDecoration(
        color: tokens.fieldFill,
        border: BorderDirectional(start: BorderSide(color: tokens.hairline)),
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(GcwMetrics.space16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: GcwMetrics.space12,
          children: [
            ToolSummary(
              title: title,
              category: category,
              description: description,
              example: example,
              badgeFirst: true,
              star: star == null
                  ? null
                  : IconButton(
                      key: const ValueKey('tool_panel.favorite'),
                      tooltip: star.label,
                      onPressed: star.onSelected,
                      icon: Icon(star.icon),
                    ),
            ),
            FilledButton(
              key: const ValueKey('tool_panel.open'),
              onPressed: onOpen,
              child: Text(tr(locale, 'tool_panel.open')),
            ),
            if (info.resume case final resume?)
              OutlinedButton.icon(
                key: const ValueKey('tool_panel.resume'),
                onPressed: resume.onResume,
                icon: const Icon(Icons.play_arrow),
                label: Text(resume.label),
              ),
            if (newTab != null)
              OutlinedButton(
                key: const ValueKey('tool_panel.new_tab'),
                onPressed: newTab.onSelected,
                child: Text(newTab.label),
              ),
            Text(
              tr(locale, 'tool_panel.hint'),
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: tokens.textSecondary),
            ),
          ],
        ),
      ),
    );
  }
}
