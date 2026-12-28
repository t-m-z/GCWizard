/// „Seite nicht gefunden“ mit Suche (NAV-005, UI-Spec APP-176).
///
/// Der Text nennt die falsche Adresse nicht (APP-176).
library;

import 'package:gcw_core/gcw_core.dart';
import 'package:material_ui/material_ui.dart';

import 'app_scope.dart';
import 'l10n.dart';
import 'tokens.dart';
import 'tool_search.dart';
import 'tool_tile.dart';

class NotFoundPage extends StatefulWidget {
  const NotFoundPage({
    super.key,
    required this.tools,
    required this.onOpen,
    required this.onStart,
    required this.infoOf,
  });

  final List<ToolDefinition> tools;
  final void Function(ToolDefinition tool) onOpen;
  final VoidCallback onStart;
  final ToolTileInfoOf infoOf;

  @override
  State<NotFoundPage> createState() => _NotFoundPageState();
}

class _NotFoundPageState extends State<NotFoundPage> {
  String _needle = '';

  @override
  Widget build(BuildContext context) {
    final locale = AppScope.of(context).locale;
    final theme = Theme.of(context).textTheme;
    // Ohne Eingabe keine Liste: Dafür gibt es die Startseite.
    final found = _needle.isEmpty
        ? const <ToolDefinition>[]
        : [
            for (final tool in widget.tools)
              if (matchesTool(tool, _needle, locale)) tool,
          ];
    const gap = SizedBox(height: GcwMetrics.space12);
    return ListView(
      key: const ValueKey('not_found'),
      padding: const EdgeInsets.all(GcwMetrics.space16),
      children: [
        Semantics(
          header: true,
          child: Text(tr(locale, 'not_found_title'), style: theme.titleLarge),
        ),
        gap,
        Text(tr(locale, 'not_found_hint')),
        gap,
        TextField(
          key: const ValueKey('search'),
          decoration: InputDecoration(
            hintText: tr(locale, 'search'),
            prefixIcon: const Icon(Icons.search),
            isDense: true,
          ),
          onChanged: (text) =>
              setState(() => _needle = text.trim().toLowerCase()),
        ),
        gap,
        if (_needle.isNotEmpty && found.isEmpty) ...[
          Text(tr(locale, 'no_tools')),
          gap,
        ],
        for (final tool in found) ...[
          ToolTile(
            tool: tool,
            locale: locale,
            onTap: () => widget.onOpen(tool),
            info: widget.infoOf(tool),
          ),
          const SizedBox(height: GcwMetrics.space8),
        ],
        Align(
          alignment: Alignment.centerLeft,
          child: FilledButton(
            key: const ValueKey('not_found.home'),
            onPressed: widget.onStart,
            child: Text(tr(locale, 'not_found_home')),
          ),
        ),
      ],
    );
  }
}
