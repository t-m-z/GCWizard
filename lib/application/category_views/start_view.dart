import 'dart:ui';

import 'package:gc_wizard/application/app_builder.dart';
import 'package:gc_wizard/application/category_views/all_tools_view.dart';
import 'package:gc_wizard/application/category_views/tabs.dart';
import 'package:gc_wizard/application/i18n/logic/app_localizations.dart';
import 'package:gc_wizard/application/navigation/no_animation_material_page_route.dart';
import 'package:gc_wizard/application/settings/logic/preferences.dart';
import 'package:gc_wizard/application/theme/theme.dart';
import 'package:gc_wizard/application/theme/theme_colors.dart';
import 'package:gc_wizard/application/tools/logic/tool_usage.dart';
import 'package:gc_wizard/application/tools/widget/gcw_tool.dart';
import 'package:gc_wizard/application/tools/widget/gcw_toollist.dart';
import 'package:gc_wizard/common_widgets/gcw_snackbar.dart';
import 'package:gc_wizard/utils/constants.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:prefs/prefs.dart';
import 'package:provider/provider.dart';

const _CARD_RADIUS = 16.0;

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
              : _ToolCard(rows: frequentlyUsed.map((tool) => _ToolRow(tool: tool)).toList()),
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
    return _ToolCard(rows: [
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
    return _ToolCard(
      rows: tools.map((entry) => _ToolRow(tool: entry.tool, lastUsed: entry.lastUsed)).toList(),
    );
  }
}

class _ToolCard extends StatelessWidget {
  final List<Widget> rows;

  const _ToolCard({required this.rows});

  @override
  Widget build(BuildContext context) {
    final borderColor = themeColors().startCardBorder();

    return Material(
      color: themeColors().startCard(),
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        side: BorderSide(color: borderColor),
        borderRadius: BorderRadius.circular(_CARD_RADIUS),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < rows.length; i++) ...[
            if (i > 0) Divider(height: 1, thickness: 1, color: borderColor),
            rows[i],
          ],
        ],
      ),
    );
  }
}

class _ToolRow extends StatelessWidget {
  final GCWTool tool;
  final DateTime? lastUsed;

  const _ToolRow({required this.tool, this.lastUsed});

  @override
  Widget build(BuildContext context) {
    final description = tool.description ?? '';
    final showDescription = description.isNotEmpty && Prefs.getBool(PREFERENCE_TOOLLIST_SHOW_DESCRIPTIONS);

    return InkWell(
      onTap: () => _openTool(context),
      onLongPress: () {
        context.read<TabsModel>().addTab(tool);
        showSnackBar(i18n(context, 'tabs_tab_created', parameters: [tool.toolName]), context);
      },
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 10, 4, 10),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(tool.toolName ?? UNKNOWN_ELEMENT, style: gcwBoldTextStyle()),
                  if (showDescription)
                    Text(
                      description,
                      style: gcwDescriptionTextStyle(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  if (lastUsed != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: _ContinueButton(
                        label: i18n(context, 'start_continue') + ' · ' + formatLastUsed(context, lastUsed!),
                        onTap: () => _continueTool(context),
                      ),
                    ),
                ],
              ),
            ),
            _FavoriteButton(tool: tool),
          ],
        ),
      ),
    );
  }

  void _openTool(BuildContext context) {
    Navigator.push(
      context,
      NoAnimationMaterialPageRoute<Object?>(
        settings: RouteSettings(name: Uri.encodeComponent(tool.toolName ?? '')),
        builder: (context) => tool,
      ),
    );
    refreshToolLists();
    AppBuilder.of(context).rebuild();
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
      _openTool(context);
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

class _FavoriteButton extends StatefulWidget {
  final GCWTool tool;

  const _FavoriteButton({required this.tool});

  @override
  _FavoriteButtonState createState() => _FavoriteButtonState();
}

class _FavoriteButtonState extends State<_FavoriteButton> {
  @override
  Widget build(BuildContext context) {
    return IconButton(
      icon: Icon(widget.tool.isFavorite ? Icons.star : Icons.star_border),
      color: themeColors().secondary(), // .startAccent(),
      onPressed: () => toggleFavorite(context, widget.tool, () {
        setState(() {
          AppBuilder.of(context).rebuild();
        });
      }),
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
