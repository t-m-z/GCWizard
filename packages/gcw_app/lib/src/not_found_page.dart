/// „Seite nicht gefunden“ mit Suche (NAV-005, UI-Spec APP-176).
///
/// Der Text nennt die falsche Adresse nicht (APP-176).
library;

import 'package:gcw_core/gcw_core.dart';
import 'package:material_ui/material_ui.dart';

import 'app_scope.dart';
import 'l10n.dart';
import 'tokens.dart';
import 'search_page.dart';
import 'tool_tile.dart';

class NotFoundPage extends StatefulWidget {
  const NotFoundPage({
    super.key,
    required this.search,
    required this.onOpen,
    required this.onStart,
    required this.infoOf,
  });

  final ToolSearch search;
  final OpenTarget onOpen;
  final VoidCallback onStart;
  final ToolTileInfoOf infoOf;

  @override
  State<NotFoundPage> createState() => _NotFoundPageState();
}

class _NotFoundPageState extends State<NotFoundPage> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final locale = AppScope.of(context).locale;
    final theme = Theme.of(context).textTheme;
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
          onChanged: (text) => setState(() => _query = text),
        ),
        gap,
        // Ohne Eingabe keine Liste: Dafür gibt es die Startseite.
        if (_query.trim().isNotEmpty) ...[
          ...searchHitRows(
            locale,
            search: widget.search,
            query: _query,
            onOpen: widget.onOpen,
            infoOf: widget.infoOf,
          ),
          gap,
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
