/// Bausteine der Seiten von `wherigo`: Angabe, Ort, Bild, Medium, Schritte.
library;

import 'package:gcw_core/gcw_core.dart';
import 'package:material_ui/material_ui.dart';

import '../../../src/l10n.dart';
import '../../../src/sounds.dart';
import '../../../src/tokens.dart';
import '../../../src/ui_kit/gcw_result.dart' show copyResultText;
import '../../../src/ui_kit/gcw_sound_player.dart';
import 'reading.dart';

/// Beschriftung und Inhalt, dazu ein Knopf zum Kopieren.
class LabeledText extends StatelessWidget {
  const LabeledText(
    this.reading, {
    super.key,
    required this.label,
    required this.value,
    this.copyable = false,
  });

  final CartridgeReading reading;
  final String label;
  final String value;
  final bool copyable;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).textTheme;
    final locale = reading.locale;
    return Padding(
      padding: const EdgeInsets.only(bottom: GcwMetrics.space8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: theme.labelMedium?.copyWith(
                    color: GcwTokens.of(context).textSecondary,
                  ),
                ),
                SelectableText(value, style: theme.bodyLarge),
              ],
            ),
          ),
          if (copyable)
            IconButton(
              tooltip: tr(locale, 'copy'),
              icon: const Icon(Icons.copy, size: 20),
              onPressed: () => copyResultText(
                context,
                locale,
                reading.controller.clipboard,
                value.replaceAll('\n', ' '),
              ),
            ),
        ],
      ),
    );
  }
}

/// Zum Kopieren sind nur die Angaben, die man anderswo braucht.
const _copied = {'completion_code', 'completion_code_full', 'guid'};

class CartridgeRowView extends StatelessWidget {
  const CartridgeRowView(this.reading, this.row, {super.key});

  final CartridgeReading reading;
  final CartridgeRow row;

  @override
  Widget build(BuildContext context) => LabeledText(
    reading,
    label: reading.text(row.name),
    value: reading.value(row),
    copyable: _copied.contains(row.name),
  );
}

/// Eine Koordinate mit Beschriftung.
class CartridgePlace extends StatelessWidget {
  const CartridgePlace(this.reading, this.label, this.point, {super.key});

  final CartridgeReading reading;

  /// Name der Beschriftung.
  final String label;
  final CartridgePoint point;

  @override
  Widget build(BuildContext context) => LabeledText(
    reading,
    label: reading.text(label),
    value: reading.coordinate(point),
    copyable: true,
  );
}

/// Ein Bild der Cartridge; antippen vergrößert es.
class CartridgePicture extends StatelessWidget {
  const CartridgePicture(
    this.reading,
    this.entry, {
    super.key,
    this.height = 160,
  });

  final CartridgeReading reading;
  final CartridgeEntry entry;
  final double height;

  @override
  Widget build(BuildContext context) {
    final file = reading.file(entry);
    if (file == null || !(file.mime ?? '').startsWith('image/')) {
      return _MediumLine(reading, entry, file);
    }
    final name = entry.name.isEmpty ? file.name : entry.name;
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: InkWell(
        key: ValueKey('wherigo.picture.${entry.lua}'),
        onTap: () => showDialog<void>(
          context: context,
          builder: (_) => Dialog.fullscreen(child: _Large(reading, file, name)),
        ),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minWidth: GcwMetrics.minTap,
            minHeight: GcwMetrics.minTap,
            maxHeight: height,
          ),
          child: Image.memory(
            file.bytes,
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.topStart,
            gaplessPlayback: true,
            semanticLabel: name,
            errorBuilder: (_, _, _) => _MediumLine(reading, entry, file),
          ),
        ),
      ),
    );
  }
}

class _Large extends StatelessWidget {
  const _Large(this.reading, this.file, this.name);

  final CartridgeReading reading;
  final FileValue file;
  final String name;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      leading: _close(context, reading),
      title: Text(name),
      actions: [_SaveButton(reading, file)],
    ),
    body: InteractiveViewer(
      maxScale: 8,
      child: SizedBox.expand(
        child: Image.memory(file.bytes, semanticLabel: name),
      ),
    ),
  );
}

Widget _close(BuildContext context, CartridgeReading reading) => IconButton(
  key: const ValueKey('wherigo.close'),
  tooltip: tr(reading.locale, 'close'),
  icon: const Icon(Icons.close),
  onPressed: () => Navigator.of(context).pop(),
);

/// Schließen und „Technische Angaben“ für die Kopfzeile einer Seite.
AppBar cartridgeAppBar(
  BuildContext context,
  CartridgeReading reading,
  String title, {
  List<Widget> actions = const [],
}) => AppBar(
  leading: _close(context, reading),
  title: Text(title),
  actions: actions,
);

class _SaveButton extends StatelessWidget {
  const _SaveButton(this.reading, this.file);

  final CartridgeReading reading;
  final FileValue file;

  @override
  Widget build(BuildContext context) => reading.controller.saveFile == null
      ? const SizedBox.shrink()
      : IconButton(
          key: ValueKey('wherigo.save.${file.name}'),
          tooltip: tr(reading.locale, 'file_save'),
          icon: const Icon(Icons.save_outlined),
          onPressed: () => reading.save(context, file),
        );
}

/// Ton oder andere Datei: Name, Größe und Speichern.
class _MediumLine extends StatelessWidget {
  const _MediumLine(this.reading, this.entry, this.file);

  final CartridgeReading reading;
  final CartridgeEntry entry;
  final FileValue? file;

  @override
  Widget build(BuildContext context) {
    final file = this.file;
    final sound = (file?.mime ?? '').startsWith('audio/');
    final name = entry.name.isEmpty ? entry.lua : entry.name;
    final line = Row(
      children: [
        Icon(
          sound ? Icons.music_note : Icons.insert_drive_file_outlined,
          color: GcwTokens.of(context).textSecondary,
        ),
        const SizedBox(width: GcwMetrics.space8),
        Expanded(
          child: Text(switch (file) {
            final file? =>
              '${name.isEmpty ? file.name : name} '
                  '(${sizeText(file.size)})',
            // Ohne die Cartridge steht der Grund schon auf der ersten Seite.
            null when reading.bytes == null => name,
            null => '$name: ${reading.text('missing')}',
          }),
        ),
        if (file case final file?) _SaveButton(reading, file),
      ],
    );
    if (file == null || !isPlayable(file)) return line;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [line, GcwSoundPlayer(file)],
    );
  }
}

String sizeText(int bytes) =>
    bytes < 1024 ? '$bytes B' : '${(bytes / 1024).ceil()} KB';

/// Ein Medium nach seinem Namen im Code.
class CartridgeMedium extends StatelessWidget {
  const CartridgeMedium(this.reading, this.lua, {super.key, this.height = 160});

  final CartridgeReading reading;
  final String lua;
  final double height;

  @override
  Widget build(BuildContext context) => switch (reading.mediumOf(lua)) {
    final entry? => CartridgePicture(reading, entry, height: height),
    null => Text(lua),
  };
}

/// Was die Cartridge nacheinander zeigt und tut.
class CartridgeSteps extends StatelessWidget {
  const CartridgeSteps(this.reading, this.steps, {super.key});

  final CartridgeReading reading;
  final List<CartridgeStep> steps;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      for (final step in steps)
        if (step.kind != CartridgeStepKind.command || reading.technical.value)
          Padding(
            padding: EdgeInsetsDirectional.only(
              start: step.depth.clamp(0, 6) * GcwMetrics.space12,
              bottom: GcwMetrics.space8,
            ),
            child: _step(context, step),
          ),
    ],
  );

  Widget _step(BuildContext context, CartridgeStep step) {
    final secondary = GcwTokens.of(context).textSecondary;
    return switch (step.kind) {
      CartridgeStepKind.text => SelectableText(step.text),
      CartridgeStepKind.image ||
      CartridgeStepKind.sound => CartridgeMedium(reading, step.text),
      CartridgeStepKind.button => Text(
        '${reading.text('button')}: ${step.text}',
        style: TextStyle(color: secondary),
      ),
      CartridgeStepKind.condition => Text.rich(
        TextSpan(
          text: '${reading.text('condition')} ',
          style: TextStyle(color: secondary),
          children: [
            TextSpan(
              text: step.text,
              style: monoStyle(context).copyWith(color: secondary),
            ),
          ],
        ),
      ),
      CartridgeStepKind.command => Text(
        step.text,
        style: monoStyle(context).copyWith(color: secondary),
      ),
    };
  }
}
