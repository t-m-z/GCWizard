/// Dateifeld (`FileFieldKind`, ADR-0052, UI-029): zeigt die gewählte Datei,
/// „Datei wählen“ und „Entfernen“.
///
/// Das Widget kennt weder Plattform noch Paket: Die Auswahl kommt über den
/// `FilePickerPort`. Ist er nicht verdrahtet, steht ein Hinweis da
/// und der Knopf ist gesperrt.
///
/// Zustände der Anzeige:
/// - keine Datei: „Keine Datei gewählt“;
/// - Datei da: `name · 123 B`, bei Bildern mit Vorschau (UI-150);
/// - Verweis ohne Datei (Neustart, anderer Tab): „Datei nicht mehr da“ als
///   ruhiger Hinweis im Feld, **kein** Dialog (NAV-037).
library;

import 'package:gcw_core/gcw_core.dart';
import 'package:material_ui/material_ui.dart';

import '../file_picker_port.dart';
import '../file_problem.dart';
import '../l10n.dart';
import '../tokens.dart';
import '../tool_form.dart';
import '../ui_kit/gcw_sound_player.dart';
import '../ui_kit/gcw_zoom.dart';

class GcwFileField extends StatelessWidget {
  const GcwFileField({
    super.key,
    required this.field,
    required this.form,
    required this.locale,
    required this.picker,
    this.errorText,
  });

  final FieldSpec field;
  final ToolForm form;
  final String locale;
  final FilePickerPort picker;
  final String? errorText;

  FileFieldKind get _kind => field.kind as FileFieldKind;

  Future<void> _pick(BuildContext context) async {
    try {
      final file = await picker.pick(
        extensions: _kind.extensions,
        mimeTypes: _kind.mimeTypes,
      );
      if (file != null && context.mounted) form.setFile(field, file);
    } on Object catch (error, stack) {
      if (context.mounted) {
        reportFileProblem(
          context,
          tr(locale, 'file_open_failed'),
          error,
          stack,
        );
      }
    }
  }

  static const double _previewHeight = 160;

  /// Verkleinert entpackt, sonst belegt ein Foto schnell 50 MB. Was die App
  /// nicht zeichnen kann (TIFF), bleibt ohne Vorschau.
  Widget _preview(BuildContext context, FileValue file) => Padding(
    padding: const EdgeInsets.only(top: GcwMetrics.space8),
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxHeight: _previewHeight),
      child: Image.memory(
        file.bytes,
        key: ValueKey('field:${field.id}.preview'),
        cacheHeight: (_previewHeight * MediaQuery.devicePixelRatioOf(context))
            .ceil(),
        gaplessPlayback: true,
        semanticLabel: file.name,
        frameBuilder: (_, child, _, _) => GcwZoomable(
          locale: locale,
          title: file.name,
          full: (_) => Image.memory(
            file.bytes,
            fit: BoxFit.contain,
            filterQuality: FilterQuality.none,
            semanticLabel: file.name,
          ),
          child: child,
        ),
        errorBuilder: (_, _, _) => const SizedBox.shrink(),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ref = form.fileRef(field.id);
    final gone = form.fileGone(field.id);
    final summary = ref == null
        ? tr(locale, 'file_none')
        : gone
        ? '${ref.name} · ${tr(locale, 'file_gone')}'
        : '${ref.name} · ${ref.size} B';
    final file = ref == null ? null : form.files.resolve(ref);
    final problem = errorText;
    return Column(
      key: ValueKey('field:${field.id}'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Volle Breite, sonst schrumpft eine Karte nur mit diesem Feld.
        SizedBox(
          width: double.infinity,
          child: Text(
            tr(locale, field.labelKey),
            style: theme.textTheme.labelLarge,
          ),
        ),
        const SizedBox(height: GcwMetrics.space4),
        Text(
          summary,
          key: ValueKey('field:${field.id}.summary'),
          style: gone
              ? theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.error,
                )
              : theme.textTheme.bodyMedium,
        ),
        if (file != null && isPicture(file)) _preview(context, file),
        const SizedBox(height: GcwMetrics.space8),
        Wrap(
          spacing: GcwMetrics.space8,
          runSpacing: GcwMetrics.space8,
          children: [
            FilledButton.tonalIcon(
              key: ValueKey('field:${field.id}.pick'),
              onPressed: picker.isWired ? () => _pick(context) : null,
              icon: const Icon(Icons.attach_file),
              label: Text(tr(locale, 'file_pick')),
            ),
            if (ref != null)
              TextButton(
                key: ValueKey('field:${field.id}.clear'),
                onPressed: () => form.setFile(field, null),
                child: Text(tr(locale, 'file_clear')),
              ),
          ],
        ),
        if (_kind.sound && file != null) GcwSoundPlayer(file),
        if (!picker.isWired)
          Padding(
            padding: const EdgeInsets.only(top: GcwMetrics.space4),
            child: Text(
              tr(locale, 'file_picker_unwired'),
              key: ValueKey('field:${field.id}.unwired'),
              style: theme.textTheme.bodySmall,
            ),
          ),
        if (problem != null)
          Padding(
            padding: const EdgeInsets.only(top: GcwMetrics.space4),
            child: Text(
              problem,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.error,
              ),
            ),
          ),
      ],
    );
  }
}
