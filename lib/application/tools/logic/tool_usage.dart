import 'dart:convert';

import 'package:diacritic/diacritic.dart';
import 'package:gc_wizard/application/registry.dart';
import 'package:gc_wizard/application/settings/logic/preferences.dart';
import 'package:gc_wizard/application/tools/widget/gcw_tool.dart';
import 'package:gc_wizard/common_widgets/gcw_selection.dart';
import 'package:gc_wizard/utils/data_type_utils/object_type_utils.dart';
import 'package:gc_wizard/utils/json_utils.dart';
import 'package:material_ui/material_ui.dart';
import 'package:prefs/prefs.dart';

/// Maximum number of different tools in the stored history
const MAX_TOOL_HISTORY_ENTRIES = 100;

/// Maximum number of entries per block on the start page
const MAX_START_ENTRIES = 50;

const _JSON_ID = 'id';
const _JSON_LAST_USED = 'last_used';

/// Entry of the tool history. Each tool occurs once, with the time of its last call.
class ToolHistoryEntry {
  final String toolId;
  final DateTime lastUsed;

  const ToolHistoryEntry({required this.toolId, required this.lastUsed});

  String toJson() => jsonEncode({_JSON_ID: toolId, _JSON_LAST_USED: lastUsed.millisecondsSinceEpoch});

  static ToolHistoryEntry? fromJson(String json) {
    try {
      final map = asJsonMap(jsonDecode(json));
      final id = map[_JSON_ID];
      final lastUsed = toIntOrNull(map[_JSON_LAST_USED]);
      if (id is! String || id.isEmpty || lastUsed == null) return null;

      return ToolHistoryEntry(toolId: id, lastUsed: DateTime.fromMillisecondsSinceEpoch(lastUsed));
    } on FormatException {
      return null;
    }
  }
}

class RecentlyUsedTool {
  final GCWTool tool;
  final DateTime lastUsed;

  const RecentlyUsedTool({required this.tool, required this.lastUsed});
}

class ToolUsageNotifier extends ChangeNotifier {
  /// Tools are recorded while the widget tree is built, so listeners are informed after the frame.
  void toolUsed() {
    WidgetsBinding.instance.addPostFrameCallback((_) => notifyListeners());
  }
}

final toolUsageNotifier = ToolUsageNotifier();

/// Counts the call of a tool and puts the tool on top of the history
void recordToolUsage(GCWTool tool) {
  final toolCounts = readToolCounts();
  toolCounts[tool.longId] = (toolCounts[tool.longId] ?? 0) + 1;
  Prefs.setString(PREFERENCE_TOOL_COUNT, jsonEncode(toolCounts));

  if (_isListedTool(tool) && registeredTools.any((registered) => registered.longId == tool.longId)) {
    final history = updatedToolHistory(readToolHistory(), tool.longId, DateTime.now());
    Prefs.setStringList(PREFERENCE_TOOL_HISTORY, history.map((entry) => entry.toJson()).toList());
  }

  toolUsageNotifier.toolUsed();
}

/// Number of calls per tool id
Map<String, int> readToolCounts() {
  final jsonString = Prefs.getString(PREFERENCE_TOOL_COUNT);
  if (jsonString.isEmpty) return {};

  final decoded = asJsonMap(jsonDecode(jsonString));
  return decoded.map((key, value) => MapEntry<String, int>(key, toIntOrNull(value) ?? 0));
}

/// Most recently used tool first
List<ToolHistoryEntry> readToolHistory() {
  return Prefs.getStringList(PREFERENCE_TOOL_HISTORY)
      .map(ToolHistoryEntry.fromJson)
      .whereType<ToolHistoryEntry>()
      .toList();
}

List<ToolHistoryEntry> updatedToolHistory(List<ToolHistoryEntry> history, String toolId, DateTime lastUsed) {
  return [
    ToolHistoryEntry(toolId: toolId, lastUsed: lastUsed),
    ...history.where((entry) => entry.toolId != toolId),
  ].take(MAX_TOOL_HISTORY_ENTRIES).toList();
}

/// Tool ids ordered by the number of calls, never called tools are left out
List<String> toolIdsByFrequency(Map<String, int> toolCounts, String Function(String toolId) sortName) {
  final ids = toolCounts.keys.where((id) => toolCounts[id]! > 0).toList();
  ids.sort((a, b) {
    final result = toolCounts[b]!.compareTo(toolCounts[a]!);
    return result != 0 ? result : sortName(a).compareTo(sortName(b));
  });

  return ids;
}

List<RecentlyUsedTool> recentlyUsedTools({int limit = MAX_TOOL_HISTORY_ENTRIES}) {
  final tools = _listedTools();

  return readToolHistory()
      .where((entry) => tools.containsKey(entry.toolId))
      .take(limit)
      .map((entry) => RecentlyUsedTool(tool: tools[entry.toolId]!, lastUsed: entry.lastUsed))
      .toList();
}

List<GCWTool> frequentlyUsedTools({required int limit}) {
  final tools = _listedTools();
  final toolCounts = readToolCounts()..removeWhere((id, count) => !tools.containsKey(id));

  return toolIdsByFrequency(toolCounts, (id) => removeDiacritics(tools[id]!.toolName ?? '').toLowerCase())
      .take(limit)
      .map((id) => tools[id]!)
      .toList();
}

Map<String, GCWTool> _listedTools() {
  return {
    for (final tool in registeredTools)
      if (_isListedTool(tool)) tool.longId: tool
  };
}

/// Selections only lead to the tools, settings and main menu pages are no tools
bool _isListedTool(GCWTool tool) {
  return tool.tool is! GCWSelection &&
      !tool.id.startsWith('settings_') &&
      !tool.id.startsWith('mainmenu_') &&
      tool.id != 'licenses';
}
