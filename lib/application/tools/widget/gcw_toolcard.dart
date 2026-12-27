import 'package:gc_wizard/application/app_builder.dart';
import 'package:gc_wizard/application/category_views/all_tools_view.dart';
import 'package:gc_wizard/application/category_views/tabs.dart';
import 'package:gc_wizard/application/i18n/logic/app_localizations.dart';
import 'package:gc_wizard/application/navigation/no_animation_material_page_route.dart';
import 'package:gc_wizard/application/settings/logic/preferences.dart';
import 'package:gc_wizard/application/theme/theme.dart';
import 'package:gc_wizard/application/theme/theme_colors.dart';
import 'package:gc_wizard/application/tools/widget/gcw_tool.dart';
import 'package:gc_wizard/application/tools/widget/gcw_toollist.dart';
import 'package:gc_wizard/common_widgets/gcw_snackbar.dart';
import 'package:gc_wizard/utils/constants.dart';
import 'package:material_ui/material_ui.dart';
import 'package:prefs/prefs.dart';
import 'package:provider/provider.dart';

const _CARD_RADIUS = 16.0;

/// Card with rounded corners, the rows are separated by thin lines
class GCWToolCard extends StatelessWidget {
  final List<Widget> rows;

  /// Background, default is the color of the cards on the start page
  final Color? color;

  /// Space on both sides of the lines between the rows
  final double dividerIndent;

  const GCWToolCard({super.key, required this.rows, this.color, this.dividerIndent = 0});

  @override
  Widget build(BuildContext context) {
    final borderColor = themeColors().startCardBorder();

    return Material(
      color: color ?? themeColors().startCard(),
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        side: BorderSide(color: borderColor),
        borderRadius: BorderRadius.circular(_CARD_RADIUS),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < rows.length; i++) ...[
            if (i > 0)
              Divider(height: 1, thickness: 1, indent: dividerIndent, endIndent: dividerIndent, color: borderColor),
            rows[i],
          ],
        ],
      ),
    );
  }
}

/// Single row of a card with the look of [GCWToolCard], for long lists which build their rows on demand
class GCWToolCardSlice extends StatelessWidget {
  final Widget child;
  final bool isFirst;
  final bool isLast;

  const GCWToolCardSlice({super.key, required this.child, required this.isFirst, required this.isLast});

  BorderRadius _borderRadius(double radius) {
    return BorderRadius.vertical(
      top: isFirst ? Radius.circular(radius) : Radius.zero,
      bottom: isLast ? Radius.circular(radius) : Radius.zero,
    );
  }

  @override
  Widget build(BuildContext context) {
    // The border is the visible part of the background, its upper edge separates the rows
    return DecoratedBox(
      decoration: BoxDecoration(color: themeColors().startCardBorder(), borderRadius: _borderRadius(_CARD_RADIUS)),
      child: Padding(
        padding: EdgeInsets.fromLTRB(1, 1, 1, isLast ? 1 : 0),
        child: Material(
          color: themeColors().startCard(),
          clipBehavior: Clip.antiAlias,
          borderRadius: _borderRadius(_CARD_RADIUS - 1),
          child: child,
        ),
      ),
    );
  }
}

/// Row of a tool: name, description (depending on the settings) and the favorite button
class GCWToolRow extends StatelessWidget {
  final GCWTool tool;

  /// Displayed below the description
  final Widget? footer;

  /// Also shows the icon, the beta label, the example (depending on the settings) and the complete description
  final bool showDetails;
  final void Function()? onFavoriteChanged;

  const GCWToolRow({
    super.key,
    required this.tool,
    this.footer,
    this.showDetails = false,
    this.onFavoriteChanged,
  });

  @override
  Widget build(BuildContext context) {
    final description = tool.description ?? '';
    final showDescription = description.isNotEmpty && Prefs.getBool(PREFERENCE_TOOLLIST_SHOW_DESCRIPTIONS);
    final example = tool.example ?? '';
    final showExample = showDetails && example.isNotEmpty && Prefs.getBool(PREFERENCE_TOOLLIST_SHOW_EXAMPLES);

    return InkWell(
      onTap: () => openTool(context, tool),
      onLongPress: () {
        context.read<TabsModel>().addTab(tool);
        showSnackBar(i18n(context, 'tabs_tab_created', parameters: [tool.toolName]), context);
      },
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 10, 4, 10),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (showDetails && tool.icon != null)
              Padding(padding: const EdgeInsets.only(right: 12), child: tool.icon),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (showDetails && tool.isBeta)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: DEFAULT_MARGIN),
                      color: themeColors().secondary(),
                      child: Text('BETA', style: gcwBetaStyle()),
                    ),
                  Text(tool.toolName ?? UNKNOWN_ELEMENT, style: gcwBoldTextStyle()),
                  if (showDescription)
                    Text(
                      description,
                      style: gcwDescriptionTextStyle(),
                      maxLines: showDetails ? null : 1,
                      overflow: showDetails ? null : TextOverflow.ellipsis,
                    ),
                  if (showExample)
                    Text(
                      example,
                      style: gcwDescriptionTextStyle().copyWith(fontFamily: gcwMonotypeTextStyle().fontFamily),
                    ),
                  if (footer != null) footer!,
                ],
              ),
            ),
            _FavoriteButton(tool: tool, onChanged: onFavoriteChanged),
          ],
        ),
      ),
    );
  }
}

class _FavoriteButton extends StatefulWidget {
  final GCWTool tool;
  final void Function()? onChanged;

  const _FavoriteButton({required this.tool, this.onChanged});

  @override
  _FavoriteButtonState createState() => _FavoriteButtonState();
}

class _FavoriteButtonState extends State<_FavoriteButton> {
  @override
  Widget build(BuildContext context) {
    return IconButton(
      icon: Icon(widget.tool.isFavorite ? Icons.star : Icons.star_border),
      color: favoriteColor(widget.tool),
      onPressed: () => toggleFavorite(context, widget.tool, () {
        setState(() {
          AppBuilder.of(context).rebuild();
        });
        widget.onChanged?.call();
      }),
    );
  }
}

void openTool(BuildContext context, GCWTool tool) {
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
