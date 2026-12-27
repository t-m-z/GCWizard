import 'dart:ui';

import 'package:gc_wizard/application/category_views/all_tools_view.dart';
import 'package:gc_wizard/application/category_views/tabs.dart';
import 'package:gc_wizard/application/i18n/logic/app_localizations.dart';
import 'package:gc_wizard/application/navigation/no_animation_material_page_route.dart';
import 'package:gc_wizard/application/theme/theme.dart';
import 'package:gc_wizard/application/theme/theme_colors.dart';
import 'package:gc_wizard/application/tools/logic/tool_usage.dart';
import 'package:gc_wizard/application/tools/widget/gcw_tool.dart';
import 'package:gc_wizard/application/tools/widget/gcw_toolcard.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

/// Start page: the recently used and the frequently used tools
class StartView extends StatelessWidget {
  final List<RecentlyUsedTool> recentlyUsed;
  final List<GCWTool> frequentlyUsed;

  const StartView({super.key, required this.recentlyUsed, required this.frequentlyUsed});

  @override
  Widget build(BuildContext context) {
    return ScrollConfiguration(
      behavior: ScrollConfiguration.of(context).copyWith(
        dragDevices: {PointerDeviceKind.touch, PointerDeviceKind.mouse},
      ),
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          _buildTitle(
            context,
            i18n(context, 'start_recentlyused'),
            onShowAll: recentlyUsed.isEmpty ? null : () => _openHistory(context),
          ),
          recentlyUsed.isEmpty ? const _EmptyHint() : _RecentlyUsedCard(tools: recentlyUsed),
          const SizedBox(height: 16),
          _buildTitle(context, i18n(context, 'start_frequentlyused')),
          frequentlyUsed.isEmpty
              ? const _EmptyHint()
              : GCWToolCard(rows: frequentlyUsed.map((tool) => GCWToolRow(tool: tool)).toList()),
        ],
      ),
    );
  }

  Widget _buildTitle(BuildContext context, String title, {void Function()? onShowAll}) {
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 48),
      child: Row(
        children: [
          Expanded(
            child: Text(title, style: gcwBoldTextStyle().copyWith(fontSize: defaultFontSize() + 2)),
          ),
          if (onShowAll != null)
            TextButton(
              onPressed: onShowAll,
              child: Text(
                i18n(context, 'start_showall') + ' ›',
                style: gcwBoldTextStyle().copyWith(color: themeColors().startAccent()),
              ),
            ),
        ],
      ),
    );
  }

  void _openHistory(BuildContext context) {
    // created outside of the route builder, otherwise each rebuild would create a new tool state
    final history = GCWTool(
      tool: const ToolHistoryView(),
      toolName: i18n(context, 'start_recentlyused'),
      id: 'toolhistory',
      suppressAppBarButtons: true,
    );
    Navigator.push(context, NoAnimationMaterialPageRoute<Object?>(builder: (context) => history));
  }
}

/// The complete tool history
class ToolHistoryView extends StatelessWidget {
  const ToolHistoryView({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: toolUsageNotifier,
      builder: (context, child) {
        final tools = recentlyUsedTools();
        return tools.isEmpty ? const _EmptyHint() : _RecentlyUsedCard(tools: tools);
      },
    );
  }
}

class _EmptyHint extends StatelessWidget {
  const _EmptyHint();

  @override
  Widget build(BuildContext context) {
    return GCWToolCard(rows: [
      Padding(
        padding: const EdgeInsets.all(16),
        child: Text(i18n(context, 'start_empty'), style: gcwDescriptionTextStyle()),
      ),
    ]);
  }
}

class _RecentlyUsedCard extends StatelessWidget {
  final List<RecentlyUsedTool> tools;

  const _RecentlyUsedCard({required this.tools});

  @override
  Widget build(BuildContext context) {
    return GCWToolCard(
      rows: tools.map((entry) => _RecentlyUsedRow(tool: entry.tool, lastUsed: entry.lastUsed)).toList(),
    );
  }
}

/// Row of a tool with a button to continue it
class _RecentlyUsedRow extends StatelessWidget {
  final GCWTool tool;
  final DateTime lastUsed;

  const _RecentlyUsedRow({required this.tool, required this.lastUsed});

  @override
  Widget build(BuildContext context) {
    return GCWToolRow(
      tool: tool,
      footer: Padding(
        padding: const EdgeInsets.only(top: 8),
        child: _ContinueButton(
          label: i18n(context, 'start_continue') + ' · ' + formatLastUsed(context, lastUsed),
          onTap: () => _continueTool(context),
        ),
      ),
    );
  }

  /// Switches to the tab in which the tool is still opened, including its inputs.
  /// Without such a tab the tool is opened again.
  void _continueTool(BuildContext context) {
    final model = context.read<TabsModel>();
    final tabIndex = model.tabs.indexWhere((tab) {
      final tabTool = tab.tool;
      return tabTool is GCWTool && tabTool.longId == tool.longId;
    });

    if (tabIndex == -1) {
      openTool(context, tool);
      return;
    }

    recordToolUsage(tool);
    refreshToolLists();
    model.switchTab(tabIndex);
  }
}

class _ContinueButton extends StatelessWidget {
  final String label;
  final void Function() onTap;

  const _ContinueButton({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final accent = themeColors().startAccent();

    return Material(
      color: accent.withValues(alpha: 0.12),
      shape: const StadiumBorder(),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.history, size: 18, color: accent),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  label,
                  style: gcwBoldTextStyle().copyWith(color: accent, fontSize: defaultFontSize() - 2),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

String formatLastUsed(BuildContext context, DateTime lastUsed, {DateTime? now}) {
  final currentTime = now ?? DateTime.now();
  final difference = currentTime.difference(lastUsed);
  // UTC dates, because local days with a clock change do not have 24 hours
  final days = DateTime.utc(currentTime.year, currentTime.month, currentTime.day)
      .difference(DateTime.utc(lastUsed.year, lastUsed.month, lastUsed.day))
      .inDays;

  if (difference.inMinutes < 1) return i18n(context, 'start_lastused_now');
  if (difference.inHours < 1) return i18n(context, 'start_lastused_minutes', parameters: [difference.inMinutes]);
  if (days == 0) return i18n(context, 'start_lastused_hours', parameters: [difference.inHours]);
  if (days == 1) return i18n(context, 'start_lastused_yesterday');

  final locale = Localizations.localeOf(context).toString();
  return DateFormat(days < 7 ? 'ccc' : 'yMd', locale).format(lastUsed);
}
