/// Teilen-Dialog (Review R6 Punkt 16, ADR-0049 Nr. 6, NAV-032).
///
/// Zeigt den Link und bietet „Link kopieren“, „Ergebnis kopieren“ (nur mit
/// Ergebnis) und **„QR-Code“ nur, wenn der Link in einen QR-Code passt**
/// (`fitsQr`, UTF-8 ≤ `qrMaxBytes`). Passt er nicht, fehlt die Option ganz.
///
/// Prototyp: Es gibt kein System-Teilen-Fenster (kein `share_plus`, Checkliste
/// 5.6) – „teilen“ heißt kopieren. Den QR-Code zeichnet der Prototyp **nicht**
/// (eine Abhängigkeit oder ein eigener Encoder lohnt für die Anschauung nicht);
/// die Option öffnet einen Platzhalter mit Hinweis „Prototyp“.
library;

import 'package:flutter/services.dart';
import 'package:gcw_core/gcw_core.dart';
import 'package:material_ui/material_ui.dart';

import 'l10n.dart';
import 'tokens.dart';

Future<void> showShareDialog(
  BuildContext context, {
  required String link,
  required String locale,
  required ClipboardService clipboard,
  String? resultText,
}) => showDialog<void>(
  context: context,
  builder: (_) => ShareDialog(
    link: link,
    locale: locale,
    clipboard: clipboard,
    resultText: resultText,
  ),
);

class ShareDialog extends StatelessWidget {
  const ShareDialog({
    super.key,
    required this.link,
    required this.locale,
    required this.clipboard,
    this.resultText,
  });

  final String link;
  final String locale;
  final ClipboardService clipboard;

  /// Exakter Kopierwert des Ergebnisses (`copy`), falls es eins gibt.
  final String? resultText;

  Future<void> _copy(BuildContext context, String text, String doneKey) async {
    await Clipboard.setData(ClipboardData(text: text));
    await clipboard.add(text);
    if (!context.mounted) return;
    ScaffoldMessenger.maybeOf(context)
        ?.showSnackBar(SnackBar(content: Text(tr(locale, doneKey))));
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    key: const ValueKey('share.dialog'),
    title: Text(tr(locale, 'share')),
    content: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SelectableText(link, key: const ValueKey('share.link')),
          const SizedBox(height: GcwMetrics.space16),
          // `Wrap`: bei großer Schrift untereinander statt Überlauf.
          Wrap(
            spacing: GcwMetrics.space8,
            runSpacing: GcwMetrics.space8,
            children: [
              FilledButton.icon(
                key: const ValueKey('share.copy_link'),
                onPressed: () => _copy(context, link, 'share_link_copied'),
                icon: const Icon(Icons.link),
                label: Text(tr(locale, 'share_copy_link')),
              ),
              if (resultText != null)
                OutlinedButton.icon(
                  key: const ValueKey('share.copy_text'),
                  onPressed: () => _copy(context, resultText!, 'copied'),
                  icon: const Icon(Icons.copy),
                  label: Text(tr(locale, 'share_copy_text')),
                ),
              // NAV-032: nur anbieten, wenn der Link in einen QR-Code passt.
              if (fitsQr(link))
                OutlinedButton.icon(
                  key: const ValueKey('share.qr'),
                  onPressed: () => showDialog<void>(
                    context: context,
                    builder: (_) => _QrPlaceholder(locale: locale),
                  ),
                  icon: const Icon(Icons.qr_code_2),
                  label: Text(tr(locale, 'share_qr')),
                ),
            ],
          ),
        ],
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.of(context).pop(),
        child: Text(tr(locale, 'close')),
      ),
    ],
  );
}

/// Platzhalter statt QR-Zeichnung (Prototyp).
class _QrPlaceholder extends StatelessWidget {
  const _QrPlaceholder({required this.locale});
  final String locale;

  @override
  Widget build(BuildContext context) => AlertDialog(
    key: const ValueKey('share.qr_placeholder'),
    title: Text(tr(locale, 'share_qr')),
    content: Text(tr(locale, 'share_qr_placeholder')),
    actions: [
      TextButton(
        onPressed: () => Navigator.of(context).pop(),
        child: Text(tr(locale, 'close')),
      ),
    ],
  );
}
