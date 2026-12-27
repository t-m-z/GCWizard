import 'package:diacritic/diacritic.dart';
import 'package:flutter/foundation.dart';
import 'package:gc_wizard/application/category_views/all_tools_view.dart';
import 'package:gc_wizard/application/category_views/favorites.dart';
import 'package:gc_wizard/application/category_views/start_view.dart';
import 'package:gc_wizard/application/category_views/tabs.dart';
import 'package:gc_wizard/application/i18n/logic/app_localizations.dart';
import 'package:gc_wizard/application/i18n/logic/supported_locales.dart';
import 'package:gc_wizard/application/navigation/no_animation_material_page_route.dart';
import 'package:gc_wizard/application/settings/logic/preferences.dart';
import 'package:gc_wizard/application/theme/theme.dart';
import 'package:gc_wizard/application/tools/logic/tool_usage.dart';
import 'package:gc_wizard/application/tools/tool_licenses/widget/tool_license_types.dart';
import 'package:gc_wizard/application/tools/tool_licenses/widget/tool_licenses.dart';
import 'package:gc_wizard/common_widgets/clipboard/gcw_clipboard.dart';
import 'package:gc_wizard/common_widgets/gcw_popup_menu.dart';
import 'package:gc_wizard/common_widgets/gcw_selection.dart';
import 'package:gc_wizard/tools/crypto_and_encodings/substitution/logic/substitution.dart';
import 'package:gc_wizard/tools/symbol_tables/_common/widget/gcw_symbol_container.dart';
import 'package:gc_wizard/utils/ui_dependent_utils/common_widget_utils.dart';
import 'package:gc_wizard/utils/ui_dependent_utils/deeplink_utils.dart';
import 'package:material_ui/material_ui.dart';
import 'package:prefs/prefs.dart';
import 'package:provider/provider.dart';

enum ToolCategory {
  CRYPTOGRAPHY,
  COORDINATES,
  FORMULA_SOLVER,
  GAMES,
  GENERAL_CODEBREAKERS,
  IMAGES_AND_FILES,
  SCIENCE_AND_TECHNOLOGY,
  SYMBOL_TABLES,
  MISCELLANEOUS,
}

const Map<ToolCategory, IconData> TOOL_CATEGORY_ICONS = {
  ToolCategory.CRYPTOGRAPHY: Icons.lock_outline,
  ToolCategory.COORDINATES: Icons.location_on_outlined,
  ToolCategory.FORMULA_SOLVER: Icons.calculate_outlined,
  ToolCategory.GAMES: Icons.sports_esports_outlined,
  ToolCategory.GENERAL_CODEBREAKERS: Icons.code,
  ToolCategory.IMAGES_AND_FILES: Icons.image_outlined,
  ToolCategory.SCIENCE_AND_TECHNOLOGY: Icons.science_outlined,
  ToolCategory.SYMBOL_TABLES: Icons.grid_view,
  ToolCategory.MISCELLANEOUS: Icons.more_horiz,
};

final _MANUAL_SEARCH_BLACKLIST = {
  'code',
  'chiffre',
  'cipher',
  'chiffrement',
  'schlüssel',
  'calculator',
  'checker',
  'der',
  'die',
  'das',
  'the',
  'l',
  'le',
  'la',
  'ein',
  'eine',
  'a',
  'an',
  'une',
  'in',
  'und',
  'and',
  'eins',
  'zwei',
  'drei',
  'one',
  'two',
  'three',
  'un',
  'deux',
  'trois',
  'mit',
  'with',
  'avec',
  'of',
  'von',
  'from',
  'de',
  'd',
  'oder',
  //'or', is also gold in french - necessary for Phi
  'ou',
};

final _MANUAL_SEARCH_WHITELIST = {'d ni': "d'ni", 'd or': "d'or", 'mando a': "mando'a", 'kenny s': "kenny's"};

const HELP_BASE_URL = 'https://blog.gcwizard.net/manual/';

class GCWTool extends StatefulWidget {
  final Widget tool;
  final String id;
  final String? id_prefix;
  final List<ToolCategory> categories;
  final bool autoScroll;
  final bool suppressToolMargin;
  final String? iconPath;
  final List<String> searchKeys;
  final List<GCWPopupMenuItem> toolBarItemList;
  final bool suppressHelpButton;
  final bool suppressAppBarButtons;
  final String helpSearchString;
  final bool isBeta;
  final List<String>? deeplinkAlias;
  final List<ToolLicenseEntry>? licenses;
  final bool suppressCopyToTab;

  GCWSymbolContainer? icon;
  var longId = '';

  String? toolName;
  String? defaultLanguageToolName;
  String? description;
  String? example;
  String indexedSearchStrings = '';

  GCWTool(
      {Key? key,
      required this.tool,
      this.toolName,
      this.defaultLanguageToolName,
      required this.id,
      this.id_prefix,
      this.categories = const [],
      this.autoScroll = true,
      this.suppressToolMargin = false,
      this.iconPath,
      this.searchKeys = const [],
      this.helpSearchString = '',
      this.isBeta = false,
      this.suppressHelpButton = false,
      this.suppressAppBarButtons = false,
      this.suppressCopyToTab = false,
      this.deeplinkAlias,
      this.licenses,
      this.toolBarItemList = const []}): super(key: GlobalKey()) {
    longId = className(tool) + '_' + (id);

    if (iconPath != null) {
      icon = GCWSymbolContainer(
        symbol: Image.asset(iconPath!, width: DEFAULT_LISTITEM_SIZE),
      );
    }
  }

  bool get isFavorite {
    return Favorites.isFavorite(longId);
  }

  GCWTool clone() {
    return GCWTool(
      key: GlobalKey(),
      tool: tool,
      toolName: toolName,
      defaultLanguageToolName: defaultLanguageToolName,
      id: id,
      id_prefix: id_prefix,
      categories: categories,
      autoScroll: autoScroll,
      suppressToolMargin: suppressToolMargin,
      iconPath: iconPath,
      searchKeys: searchKeys,
      helpSearchString: helpSearchString,
      isBeta: isBeta,
      suppressHelpButton: suppressHelpButton,
      suppressAppBarButtons: suppressAppBarButtons,
      suppressCopyToTab: suppressCopyToTab,
      deeplinkAlias: deeplinkAlias,
      licenses: licenses,
      toolBarItemList: toolBarItemList
    );
  }

  @override
  _GCWToolState createState() => _GCWToolState();
}

String toolName(BuildContext context, GCWTool tool) {
  return tool.toolName ?? i18n(context, tool.id + '_title');
}

class _GCWToolState extends State<GCWTool> {
  late String _toolName;
  late String _defaultLanguageToolName;
  late FocusNode _focusNode;

  @override
  void initState() {
    recordToolUsage(widget);
    _focusNode = FocusNode();

    super.initState();
  }

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // this is the case when tool is not called by Registry but as subpage of another tool
    _toolName = toolName(context, widget);

    _defaultLanguageToolName =
        widget.defaultLanguageToolName ?? i18n(context, widget.id + '_title', useDefaultLanguage: true);

    return Scaffold(
      resizeToAvoidBottomInset: widget.autoScroll,
      appBar: AppBar(title: Text(_toolName), actions: [
        widget.suppressAppBarButtons == false ? GCWPopupMenu(
          icon: Icons.more_vert,
          buttonNoBorder: true,
          menuItemBuilder: (context) => _buildToolBarItems(),
        ) : Container(),
        GCWTabMenu(),
      ]),
      body: SafeArea(
        bottom: true,
        top: false,
        child: GestureDetector(
          onTap: () => FocusScope.of(context).requestFocus(_focusNode),
          child: Focus(
            focusNode: _focusNode,
            child: _buildBody(),
          ),
        )
      ),
      bottomNavigationBar: _showNavigationBar(context) ? const MainNavigationBar() : null,
    );
  }

  /// The navigation bar stays visible on the lists of tools, but not on the tools themselves.
  /// Lists in additional tabs are not part of the main view.
  bool _showNavigationBar(BuildContext context) {
    if (widget.tool is! GCWSelection && widget.tool is! ToolHistoryView) return false;

    final homeNavigator = context.read<TabsModel>().tabs.first.navKey.currentState;
    return homeNavigator != null && homeNavigator == Navigator.maybeOf(context);
  }

  String _normalizeManualSearchString(String text) {
    text = text.trim().toLowerCase();
    text = text
        .replaceAll(RegExp(r"['`´]"), ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .replaceAll('**', '')
        .replaceAll('/', ' ')
        .replaceAll('-', ' ')
        .replaceAll(':', '')
        .replaceAll('bit)', '')
        .replaceAll('(', '')
        .replaceAll(')', '');
    //.replaceAll(RegExp(r"\([a-zA-Z0-9\s.]+\)"), ''); //remove e.g. (128 bits) in hashes-toolname
    text = substitution(text, _MANUAL_SEARCH_WHITELIST);
    text = text.split(' ').where((word) => !_MANUAL_SEARCH_BLACKLIST.contains(word)).join(' ');
    return text;
  }

  bool _needsDefaultHelp(Locale appLocale) {
    return !isLocaleSupported(appLocale) || (!SUPPORTED_HELPLOCALES.contains(appLocale.languageCode));
  }

  GCWPopupMenuItem? _buildHelpMenuItem() {
    if (widget.suppressHelpButton) return null;

    // add button with url for searching knowledge base with toolName
    final Locale appLocale = Localizations.localeOf(context);

    String manualSearchString = '';

    if (widget.helpSearchString.isEmpty) {
      if (_needsDefaultHelp(appLocale)) {
        // fallback to en if unsupported locale
        manualSearchString = _defaultLanguageToolName;
      } else {
        manualSearchString = _toolName;
      }
    } else {
      manualSearchString = i18n(context, widget.helpSearchString,
          useDefaultLanguage: _needsDefaultHelp(appLocale), ifTranslationNotExists: widget.helpSearchString);
    }

    manualSearchString = _normalizeManualSearchString(manualSearchString);
    String locale = DEFAULT_LOCALE.languageCode;

    if (!_needsDefaultHelp(appLocale)) locale = Localizations.localeOf(context).languageCode;

    var url = HELP_BASE_URL + locale + '/search/' + manualSearchString;
    url = Uri.encodeFull(url);

    return GCWPopupMenuItem(
        child: iconedGCWPopupMenuItem(context, Icons.help, 'gcwtool_help'),
        action: (index) => setState(() {
              launchUrl(Uri.parse(url));
            }));
  }

  List<GCWPopupMenuItem> _buildToolBarItems() {
    final tabModel = context.read<TabsModel>();
    var menuItems = <GCWPopupMenuItem>[];

    menuItems.addAll(widget.toolBarItemList);

    if (!widget.suppressCopyToTab) {
      menuItems.add(GCWPopupMenuItem(
        child: iconedGCWPopupMenuItem(context, Icons.open_in_new, 'tabs_copytotab'),
        action: (index) {
          setState(() {
            tabModel.addTab(widget.clone());
          });
        }
      ));
    }

    menuItems.add(GCWPopupMenuItem(
        child: iconedGCWPopupMenuItem(context, Icons.link, kIsWeb ? 'gcwtool_weblink' : 'gcwtool_copyweblink'),
        action: (index) => setState(() {
              var url = deepLinkURL(widget);
              if (kIsWeb) {
                launchUrl(Uri.parse(url));
              } else {
                insertIntoGCWClipboard(context, url);
              }
            })));

    var helpItem = _buildHelpMenuItem();
    if (helpItem != null) menuItems.add(helpItem);

    if (widget.licenses != null && widget.licenses!.isNotEmpty) {
      menuItems.add(GCWPopupMenuItem(
          child: iconedGCWPopupMenuItem(context, Icons.text_snippet_outlined, i18n(context, 'toollicenses_title')),
          action: (index) => setState(() {
            Navigator.push(
              context,
              NoAnimationMaterialPageRoute<Object?>(
                builder: (context) =>
                  GCWTool(
                    tool: ToolLicenses(licenses: widget.licenses!),
                    toolName: i18n(context, 'toollicenses_title') + ': ' + _toolName,
                    suppressAppBarButtons: true,
                    id: 'toollicenses',
                  )
              )
            );
          }))
      );
    }

    return menuItems;
  }

  Widget _buildBody() {
    if (widget.tool is GCWSelection) return widget.tool;

    var tool = widget.tool;
    if (!widget.suppressToolMargin) {
      tool = Padding(
        padding: const EdgeInsets.only(top: 5, left: 10, right: 10, bottom: 50),
        child: tool,
      );
    }

    if (widget.autoScroll == false) {
      return tool;
    }

    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      primary: true,
      child: tool,
    );
  }
}

/// Tool name for sorting: lower case without accents
String normalizedToolName(String? toolName) => removeDiacritics(toolName ?? '').toLowerCase();

/// Sorts by frequency (then by name) or only by name. Default is the order chosen in the settings.
List<GCWTool> sortTools(Iterable<GCWTool> tools, {bool? byFrequency}) {
  final toolList = tools.toList();
  if (toolList.isEmpty) return toolList;

  final bool countSort = byFrequency ?? Prefs.getBool(PREFERENCE_TOOL_COUNT_SORT);
  final Map<String, int> toolCounts = countSort ? readToolCounts() : const {};
  final Map<GCWTool, String> normalizedNames = {};

  String getNormalizedName(GCWTool tool) {
    return normalizedNames.putIfAbsent(tool, () => normalizedToolName(tool.toolName));
  }

  toolList.sort((a, b) {
    if (countSort) {
      final countA = toolCounts[a.longId];
      final countB = toolCounts[b.longId];

      if (countA != null || countB != null) {
        if (countA == null) return 1;
        if (countB == null) return -1;
        if (countA != countB) {
          return countB.compareTo(countA);
        }
      }
    }

    // Alphabetical fallback
    final aName = a.toolName;
    final bName = b.toolName;

    if (aName == null && bName == null) return 0;
    if (aName == null) return 1;
    if (bName == null) return -1;

    return getNormalizedName(a).compareTo(getNormalizedName(b));
  });

  return toolList;
}
