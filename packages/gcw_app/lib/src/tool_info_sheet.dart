/// Info zu einem Tool (ui:APP-131 bis 135): Kategorie, Beschreibung, Beispiel,
/// Handbuch und Lizenzen. Öffnet sich über den Titel der Tool-Seite und über
/// „Info und Handbuch“ in den Toollisten.
library;

import 'package:gcw_core/gcw_core.dart';
import 'package:material_ui/material_ui.dart';

import 'l10n.dart';
import 'licenses_sheet.dart';
import 'manual_link.dart';
import 'services.dart';
import 'tokens.dart';

/// Auf dem Handy ein Sheet, ab 600 dp ein Dialog.
Future<void> showToolInfo(
  BuildContext context, {
  required ToolDefinition tool,
  required String locale,
  required UrlOpener openUrl,
  String? memberId,
}) {
  Widget content(BuildContext inner) => _ToolInfo(
    tool: tool,
    memberId: memberId,
    locale: locale,
    openUrl: openUrl,
    onLicenses: tool.licenses.isEmpty
        ? null
        : () {
            Navigator.of(inner).pop();
            showLicensesSheet(
              context,
              definition: tool,
              locale: locale,
              openUrl: openUrl,
            );
          },
  );
  if (MediaQuery.sizeOf(context).width >= 600) {
    return showDialog<void>(
      context: context,
      builder: (inner) => Dialog(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: Padding(
            padding: const EdgeInsets.only(top: GcwMetrics.space24),
            child: content(inner),
          ),
        ),
      ),
    );
  }
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: content,
  );
}

class _ToolInfo extends StatefulWidget {
  const _ToolInfo({
    required this.tool,
    required this.memberId,
    required this.locale,
    required this.openUrl,
    required this.onLicenses,
  });

  final ToolDefinition tool;
  final String? memberId;
  final String locale;
  final UrlOpener openUrl;
  final VoidCallback? onLicenses;

  @override
  State<_ToolInfo> createState() => _ToolInfoState();
}

class _ToolInfoState extends State<_ToolInfo> {
  /// Das Handbuch ließ sich nicht öffnen: Hinweis mit Adresse zum Abschreiben.
  Uri? _failed;

  Future<void> _openManual() async {
    final uri = manualLink(widget.locale, widget.tool);
    final opened = await widget.openUrl(uri);
    if (mounted) setState(() => _failed = opened ? null : uri);
  }

  @override
  Widget build(BuildContext context) {
    final tool = widget.tool;
    final locale = widget.locale;
    final theme = Theme.of(context);
    final tokens = GcwTokens.of(context);
    final secondary = TextStyle(color: tokens.textSecondary);
    BoxDecoration box(double radius) => BoxDecoration(
      color: tokens.fieldFill,
      border: Border.all(color: tokens.hairline),
      borderRadius: BorderRadius.circular(radius),
    );
    return SingleChildScrollView(
      key: const ValueKey('tool_info_sheet'),
      padding: const EdgeInsets.fromLTRB(
        GcwMetrics.space16,
        0,
        GcwMetrics.space16,
        GcwMetrics.space24,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: GcwMetrics.space12,
        children: [
          Semantics(
            header: true,
            child: Text(
              toolTitle(locale, tool, widget.memberId),
              style: theme.textTheme.titleLarge,
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: GcwMetrics.space12,
              vertical: 4,
            ),
            decoration: box(16),
            child: Text(
              categoryTitle(locale, tool),
              style: theme.textTheme.bodySmall,
            ),
          ),
          Text(
            tr(locale, tool.descriptionKey ?? 'tool_info.no_description'),
            style: secondary,
          ),
          if (tool.exampleKey case final example?)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(GcwMetrics.space12),
              decoration: box(10),
              child: SelectableText(
                tr(locale, example),
                style: monoStyle(context),
              ),
            ),
          Card(
            margin: EdgeInsets.zero,
            child: Column(
              children: [
                ListTile(
                  key: const ValueKey('tool_info_manual'),
                  leading: const Icon(Icons.menu_book),
                  title: Text(tr(locale, 'tool_info.manual')),
                  subtitle: Text(tr(locale, 'tool_info.online')),
                  onTap: _openManual,
                ),
                if (widget.onLicenses case final onLicenses?)
                  ListTile(
                    key: const ValueKey('tool_info_licenses'),
                    leading: const Icon(Icons.verified_user_outlined),
                    title: Text(tr(locale, 'license.open')),
                    onTap: onLicenses,
                  ),
              ],
            ),
          ),
          if (_failed case final uri?)
            Semantics(
              liveRegion: true,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    tr(locale, 'license.open_failed'),
                    style: TextStyle(color: theme.colorScheme.error),
                  ),
                  SelectableText('$uri'),
                ],
              ),
            ),
          // Für den eigenen Server: unter welchem Pfad das Tool liegt (UIX-APP-022).
          Text(
            tool.server == ServerExposure.exposed
                ? tr(
                    locale,
                    'tool_info.server',
                  ).replaceAll('{path}', '/tools/${tool.id}')
                : tr(locale, 'tool_info.app_only'),
            style: theme.textTheme.bodySmall?.merge(secondary),
          ),
        ],
      ),
    );
  }
}
