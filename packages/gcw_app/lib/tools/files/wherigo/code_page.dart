/// Der Lua-Code über die ganze Seite. Die Suche zeigt nur die Zeilen mit dem
/// Suchwort.
library;

import 'package:gcw_core/gcw_core.dart' show normalizeSearch;
import 'package:material_ui/material_ui.dart';

import '../../../src/l10n.dart';
import '../../../src/tokens.dart';
import '../../../src/ui_kit/gcw_code_editor.dart';
import '../../../src/ui_kit/gcw_result.dart' show copyResultText;
import 'reading.dart';
import 'widgets.dart';

final _lua = GcwCodeLanguage(
  keywords: const {
    'and',
    'break',
    'do',
    'else',
    'elseif',
    'end',
    'false',
    'for',
    'function',
    'goto',
    'if',
    'in',
    'local',
    'nil',
    'not',
    'or',
    'repeat',
    'return',
    'then',
    'true',
    'until',
    'while',
  },
  names: const {'wherigo', 'player', 'self', 'string', 'table', 'math', 'os'},
  comment: r'--[^\n]*',
  escapes: true,
);

class CodePage extends StatefulWidget {
  const CodePage(this.reading, {super.key});

  final CartridgeReading reading;

  @override
  State<CodePage> createState() => _CodePageState();
}

class _CodePageState extends State<CodePage> {
  var _readable = true;
  var _filter = '';
  late List<String> _lines = _split();

  String get _code => _readable
      ? widget.reading.content.readableLua
      : widget.reading.content.lua;

  List<String> _split() => _code.split('\n');

  @override
  Widget build(BuildContext context) {
    final reading = widget.reading;
    final needle = normalizeSearch(_filter);
    final shown = [
      for (final (i, line) in _lines.indexed)
        if (needle.isEmpty || normalizeSearch(line).contains(needle))
          (i + 1, line),
    ];
    return Scaffold(
      appBar: cartridgeAppBar(
        context,
        reading,
        reading.text('lua'),
        actions: [
          IconButton(
            key: const ValueKey('wherigo.copy_lua'),
            tooltip: tr(reading.locale, 'copy'),
            icon: const Icon(Icons.copy),
            onPressed: () => copyResultText(
              context,
              reading.locale,
              reading.controller.clipboard,
              _code,
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: GcwMetrics.pagePadding,
            ),
            child: Column(
              children: [
                if (reading.content.lua != reading.content.readableLua)
                  SwitchListTile(
                    key: const ValueKey('wherigo.readable'),
                    contentPadding: EdgeInsets.zero,
                    title: Text(reading.text('readable')),
                    value: _readable,
                    onChanged: (value) => setState(() {
                      _readable = value;
                      _lines = _split();
                    }),
                  ),
                TextField(
                  key: const ValueKey('wherigo.code_filter'),
                  decoration: InputDecoration(
                    hintText: tr(reading.locale, 'search_in_list'),
                    prefixIcon: const Icon(Icons.search),
                    isDense: true,
                  ),
                  onChanged: (value) => setState(() => _filter = value),
                ),
              ],
            ),
          ),
          Expanded(
            child: shown.isEmpty
                ? Center(child: Text(reading.text('nothing')))
                : GcwCodeView(
                    lines: shown,
                    lineCount: _lines.length,
                    language: _lua,
                  ),
          ),
        ],
      ),
    );
  }
}
