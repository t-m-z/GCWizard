/// Sheet „Lizenzen: <Tool>“ (UIX-SCR-005). Die Tool-Seite bietet es nur an,
/// wenn die Definition Quellen nennt.
library;

import 'package:gcw_core/gcw_core.dart';
import 'package:material_ui/material_ui.dart';

import 'l10n.dart';
import 'services.dart';
import 'tokens.dart';
import 'ui_kit/gcw_license_list.dart';

Future<void> showLicensesSheet(
  BuildContext context, {
  required ToolDefinition definition,
  required String locale,
  required UrlOpener openUrl,
}) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  builder: (_) =>
      _LicensesSheet(definition: definition, locale: locale, openUrl: openUrl),
);

class _LicensesSheet extends StatefulWidget {
  const _LicensesSheet({
    required this.definition,
    required this.locale,
    required this.openUrl,
  });

  final ToolDefinition definition;
  final String locale;
  final UrlOpener openUrl;

  @override
  State<_LicensesSheet> createState() => _LicensesSheetState();
}

class _LicensesSheetState extends State<_LicensesSheet> {
  /// Adresse, die sich nicht öffnen ließ. Der Hinweis steht im Sheet, weil es
  /// eine `SnackBar` verdecken würde.
  String? _failed;

  Future<void> _open(String url) async {
    final opened = await widget.openUrl(Uri.parse(url));
    if (mounted) setState(() => _failed = opened ? null : url);
  }

  @override
  Widget build(BuildContext context) {
    final locale = widget.locale;
    final failed = _failed;
    return ConstrainedBox(
      key: const ValueKey('licenses.sheet'),
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.85,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              GcwMetrics.space16,
              GcwMetrics.space8,
              GcwMetrics.space8,
              GcwMetrics.space8,
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    tr(locale, 'license.page_title').replaceAll(
                      '{tool}',
                      tr(locale, widget.definition.titleKey),
                    ),
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
                IconButton(
                  tooltip: tr(locale, 'close'),
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
          ),
          if (failed != null)
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: GcwMetrics.space16,
              ),
              child: Semantics(
                liveRegion: true,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      tr(locale, 'license.open_failed'),
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                    SelectableText(failed),
                  ],
                ),
              ),
            ),
          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(GcwMetrics.space12),
              child: GcwLicenseList(
                widget.definition.licenses,
                locale: locale,
                onOpenUrl: _open,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
