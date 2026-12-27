import 'dart:math';
import 'dart:ui';

import 'package:gc_wizard/application/category_views/favorites.dart';
import 'package:gc_wizard/application/i18n/logic/app_localizations.dart';
import 'package:gc_wizard/application/searchstrings/logic/search_strings.dart';
import 'package:gc_wizard/application/settings/logic/preferences.dart';
import 'package:gc_wizard/application/theme/theme.dart';
import 'package:gc_wizard/application/theme/theme_colors.dart';
import 'package:gc_wizard/application/tools/logic/tool_usage.dart';
import 'package:gc_wizard/application/tools/widget/gcw_tool.dart';
import 'package:gc_wizard/application/tools/widget/gcw_toolcard.dart';
import 'package:gc_wizard/application/tools/widget/gcw_toolsearchfield.dart';
import 'package:gc_wizard/common_widgets/switches/gcw_segmented_button.dart';
import 'package:material_ui/material_ui.dart';
import 'package:prefs/prefs.dart';
import 'package:scrollable_positioned_list/scrollable_positioned_list.dart';

/// Below this height (e.g. landscape with opened keyboard) only the search field stays above the list
const _MIN_HEIGHT_FOR_OPTIONS = 320.0;

const _NON_LETTER_SECTION = '#';

enum _ToolFilter { all, favorites, recent }

enum _ToolSort { alphabetical, frequency }

/// First letter of the name without accents, or # if the name does not start with a letter
String toolSectionLetter(String? toolName) {
  final name = normalizedToolName(toolName).trim();
  if (name.isEmpty) return _NON_LETTER_SECTION;

  final first = String.fromCharCode(name.runes.first);
  return RegExp(r'\p{L}', unicode: true).hasMatch(first) ? first.toUpperCase() : _NON_LETTER_SECTION;
}

/// Entry of the scrollable list: a letter, a tool or a gap between two blocks
class _ListEntry {
  final String? letter;
  final GCWTool? tool;
  final bool isFirst;
  final bool isLast;

  const _ListEntry.letter(String this.letter)
      : tool = null,
        isFirst = false,
        isLast = false;

  const _ListEntry.gap()
      : letter = null,
        tool = null,
        isFirst = false,
        isLast = false;

  const _ListEntry.tool(GCWTool this.tool, {required this.isFirst, required this.isLast}) : letter = null;
}

/// Tool list with search field, filter, sorting and a bar for direct access to the letters
class GCWFilteredToolList extends StatefulWidget {
  final List<GCWTool> toolList;

  /// Tools of the list which are always displayed in a block of their own at the top
  final List<GCWTool> pinnedTools;

  /// The favorites and the recently used tools also contain tools which are not in the list
  final bool includeUnlistedTools;

  /// Search field, filter and sorting
  final bool showControls;

  /// Initial sorting: by frequency or alphabetical. Default is the order chosen in the settings.
  final bool? sortByFrequency;

  const GCWFilteredToolList({
    super.key,
    required this.toolList,
    this.pinnedTools = const [],
    this.includeUnlistedTools = false,
    this.showControls = true,
    this.sortByFrequency,
  });

  @override
  _GCWFilteredToolListState createState() => _GCWFilteredToolListState();
}

class _GCWFilteredToolListState extends State<GCWFilteredToolList> {
  final _searchController = TextEditingController();
  final _scrollController = ItemScrollController();

  var _filter = _ToolFilter.all;
  late _ToolSort _sort;

  @override
  void initState() {
    super.initState();
    _sort = widget.sortByFrequency ?? Prefs.getBool(PREFERENCE_TOOL_COUNT_SORT)
        ? _ToolSort.frequency
        : _ToolSort.alphabetical;
    toolUsageNotifier.addListener(_onToolUsed);
  }

  @override
  void dispose() {
    toolUsageNotifier.removeListener(_onToolUsed);
    _searchController.dispose();
    super.dispose();
  }

  void _onToolUsed() => setState(() {});

  /// Changes what is displayed and scrolls back to the top
  void _changeList(void Function() change) {
    setState(change);
    if (_scrollController.isAttached) _scrollController.jumpTo(index: 0);
  }

  List<GCWTool> _displayedTools() {
    final Iterable<GCWTool> filteredTools = switch (_filter) {
      _ToolFilter.all => widget.toolList,
      _ToolFilter.favorites => Favorites.favoritedGCWTools(),
      _ToolFilter.recent => recentlyUsedTools().map((entry) => entry.tool),
    };
    final listedIds = widget.toolList.map((tool) => tool.longId).toSet();
    final tools = widget.includeUnlistedTools
        ? filteredTools
        : filteredTools.where((tool) => listedIds.contains(tool.longId));
    final searchText = _searchController.text;

    return sortTools(
      searchText.isEmpty ? tools : searchTools(tools, searchText),
      byFrequency: _sort == _ToolSort.frequency,
    );
  }

  Iterable<_ListEntry> _buildBlock(List<GCWTool> tools) {
    return tools.indexed
        .map((entry) => _ListEntry.tool(entry.$2, isFirst: entry.$1 == 0, isLast: entry.$1 == tools.length - 1));
  }

  /// Alphabetical: one block per letter. By frequency: a single block, since the letters are mixed.
  List<_ListEntry> _buildEntries(List<GCWTool> tools) {
    final isAlphabetical = _sort == _ToolSort.alphabetical;
    final pinnedIds = widget.pinnedTools.map((tool) => tool.longId).toSet();
    final displayedIds = tools.map((tool) => tool.longId).toSet();
    final pinnedTools = widget.pinnedTools.where((tool) => displayedIds.contains(tool.longId)).toList();
    final sections = <String, List<GCWTool>>{};
    for (final tool in tools.where((tool) => !pinnedIds.contains(tool.longId))) {
      sections.putIfAbsent(isAlphabetical ? toolSectionLetter(tool.toolName) : '', () => []).add(tool);
    }

    // numbers and special characters always come first
    final nonLetterTools = sections.remove(_NON_LETTER_SECTION);
    final orderedSections = {
      if (nonLetterTools != null) _NON_LETTER_SECTION: nonLetterTools,
      ...sections,
    };

    return [
      ..._buildBlock(pinnedTools),
      for (final section in orderedSections.entries) ...[
        if (isAlphabetical) _ListEntry.letter(section.key) else if (pinnedTools.isNotEmpty) const _ListEntry.gap(),
        ..._buildBlock(section.value),
      ],
    ];
  }

  @override
  Widget build(BuildContext context) {
    final tools = _displayedTools();
    final entries = _buildEntries(tools);
    final list = entries.isEmpty ? _buildEmptyHint(context) : _buildList(context, entries);

    if (!widget.showControls) return list;

    return LayoutBuilder(
      builder: (context, constraints) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                GCWToolSearchField(
                  controller: _searchController,
                  hintText: i18n(context, 'toolsview_search'),
                  onChanged: (text) => _changeList(() {}),
                ),
                if (constraints.maxHeight >= _MIN_HEIGHT_FOR_OPTIONS) ...[
                  _buildFilterButton(context),
                  _buildSortButton(context),
                  Text(
                    tools.length == 1
                        ? i18n(context, 'toolsview_entrycount_one')
                        : i18n(context, 'toolsview_entrycount', parameters: [tools.length]),
                    style: gcwDescriptionTextStyle(),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 4),
          Expanded(child: list),
        ],
      ),
    );
  }

  Widget _buildFilterButton(BuildContext context) {
    return GCWSegmentedButton<_ToolFilter>(
      accentColor: themeColors().secondary(),
      suppressTopSpace: false,
      segments: {
        _ToolFilter.all: i18n(context, 'common_tabs_all'),
        _ToolFilter.favorites: i18n(context, 'common_tabs_favorites'),
        _ToolFilter.recent: i18n(context, 'toolsview_recent'),
      },
      icons: const {
        _ToolFilter.favorites: Icons.star,
        _ToolFilter.recent: Icons.history,
      },
      value: _filter,
      onChanged: (value) => _changeList(() => _filter = value),
    );
  }

  Widget _buildSortButton(BuildContext context) {
    return GCWSegmentedButton<_ToolSort>(
      accentColor: themeColors().secondary(),
      suppressTopSpace: true,
      segments: {
        _ToolSort.alphabetical: 'A–Z',
        _ToolSort.frequency: i18n(context, 'toolsview_frequent'),
      },
      value: _sort,
      onChanged: (value) => _changeList(() => _sort = value),
    );
  }

  Widget _buildEmptyHint(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Text(i18n(context, 'common_nothingfound'), style: gcwDescriptionTextStyle()),
    );
  }

  Widget _buildList(BuildContext context, List<_ListEntry> entries) {
    // letter and its position in the list
    final letters = {
      for (final (index, entry) in entries.indexed)
        if (entry.letter != null) entry.letter!: index
    };

    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: ScrollConfiguration(
            behavior: ScrollConfiguration.of(context).copyWith(
              dragDevices: {PointerDeviceKind.touch, PointerDeviceKind.mouse},
            ),
            child: ScrollablePositionedList.builder(
              itemScrollController: _scrollController,
              physics: const AlwaysScrollableScrollPhysics(),
              padding: EdgeInsets.fromLTRB(16, 4, letters.isEmpty ? 16 : 4, 24),
              itemCount: entries.length,
              itemBuilder: (context, index) => _buildEntry(entries[index]),
            ),
          ),
        ),
        if (letters.isNotEmpty)
          _LetterBar(
            letters: letters.keys.toList(),
            onSelected: (letter) => _scrollController.jumpTo(index: letters[letter]!),
          ),
      ],
    );
  }

  Widget _buildEntry(_ListEntry entry) {
    final tool = entry.tool;
    if (tool == null) {
      if (entry.letter == null) return const SizedBox(height: 16);

      return Padding(
        padding: const EdgeInsets.fromLTRB(4, 12, 4, 8),
        child: Text(entry.letter!, style: gcwBoldTextStyle().copyWith(color: themeColors().secondary())),
      );
    }

    return GCWToolCardSlice(
      isFirst: entry.isFirst,
      isLast: entry.isLast,
      child: GCWToolRow(
        tool: tool,
        showDetails: true,
        onFavoriteChanged: () {
          if (mounted) setState(() {});
        },
      ),
    );
  }
}

/// Letters at the edge of the list. Tapping or dragging along them jumps to the block of the letter.
class _LetterBar extends StatefulWidget {
  final List<String> letters;
  final void Function(String letter) onSelected;

  const _LetterBar({required this.letters, required this.onSelected});

  @override
  _LetterBarState createState() => _LetterBarState();
}

class _LetterBarState extends State<_LetterBar> {
  static const _WIDTH = 32.0;
  static const _MIN_LETTER_HEIGHT = 12.0;
  static const _MAX_LETTER_HEIGHT = 24.0;

  String? _selected;

  void _select(double position, double height) {
    final count = widget.letters.length;
    final letter = widget.letters[(position / height * count).floor().clamp(0, count - 1)];
    if (letter == _selected) return;

    _selected = letter;
    widget.onSelected(letter);
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: _WIDTH,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final count = widget.letters.length;
          if (constraints.maxHeight < 2 * _MIN_LETTER_HEIGHT) return const SizedBox.shrink();

          final letterHeight = min(_MAX_LETTER_HEIGHT, constraints.maxHeight / count);
          final height = letterHeight * count;
          // If there is not enough space, only every n-th letter is displayed. The others can still be reached.
          final step = max(1, (_MIN_LETTER_HEIGHT / letterHeight).ceil());

          return Align(
            alignment: Alignment.topCenter,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTapDown: (details) {
                _selected = null;
                _select(details.localPosition.dy, height);
              },
              onVerticalDragStart: (details) => _select(details.localPosition.dy, height),
              onVerticalDragUpdate: (details) => _select(details.localPosition.dy, height),
              child: SizedBox(
                width: _WIDTH,
                height: height,
                child: Column(
                  children: [
                    for (var i = 0; i < count; i += step)
                      Expanded(
                        flex: min(step, count - i),
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(widget.letters[i], style: gcwDescriptionTextStyle()),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
