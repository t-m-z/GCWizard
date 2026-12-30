/// Morsecode in animierten Bildern: das Tool.
library;

import 'dart:typed_data';

import '../../../domain/animations/animation.dart';
import '../../../domain/images/image_file.dart';
import '../../../domain/morse/morse.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'logic/blinking.dart';
import 'model.dart';

final class AnimatedImageMorseCodeTool
    extends CodecTool<AnimatedImageMorseCodeModel> {
  const AnimatedImageMorseCodeTool();

  @override
  ToolDefinition get definition => animatedImageMorseCodeDefinition;

  @override
  AnimatedImageMorseCodeModel create(FieldValues values) {
    final encode = values.mode == 'encode';
    return (
      file: encode ? null : values.file('file'),
      signals: encode ? '' : values.text('signals'),
      text: encode ? values.text('text') : '',
      on: encode ? values.optionalFile('on') : null,
      off: encode ? values.optionalFile('off') : null,
      more: encode ? values.optionalFile('more') : null,
      dot: encode ? values.integer('dot') : 0,
      start: encode ? values.text('start') : '',
      end: encode ? values.text('end') : '',
      loops: encode ? values.integer('loops') : 0,
      scale: encode ? values.integer('scale') : 100,
    );
  }

  @override
  Future<Result<ToolOutput>> encode(
    AnimatedImageMorseCodeModel model,
    RunContext ctx,
  ) async {
    final words = morseWords(model.text);
    if (words.isEmpty) {
      return model.text.trim().isEmpty
          ? const Ok(TextOutput(''))
          : const Err(
              AppException(
                'error_animated_image_morse_code_text',
                fields: {'field': 'text'},
              ),
            );
    }
    ctx.progressIndeterminate();
    final sources = <ImageSource>[];
    for (final (i, file) in [model.on, model.off, model.more].indexed) {
      if (file == null) {
        if (i < 2) sources.add(() => _lamp(on: i == 0));
        continue;
      }
      await ctx.checkpoint();
      switch (imagesIn(file)) {
        case Ok(:final value):
          sources.addAll(i < 2 ? value.take(1) : value);
        case Err(:final error):
          return Err(error);
      }
    }
    final before = _sequence(model.start, 'start', sources.length, model.dot);
    if (before case Err(:final error)) return Err(error);
    final after = _sequence(model.end, 'end', sources.length, model.dot);
    if (after case Err(:final error)) return Err(error);
    final end = (after as Ok<List<Shown>>).value;
    final file = await writeAnimation(
      'morse.gif',
      sources,
      joined([
        ...(before as Ok<List<Shown>>).value,
        ..._blink(words, model.dot),
        // Ohne Pause ginge das letzte Zeichen beim nächsten Durchlauf in das
        // erste über.
        if (end.isEmpty) (image: 1, duration: 7 * model.dot),
        ...end,
      ]),
      loops: model.loops,
      scale: model.scale,
      ctx: ctx,
    );
    return file.map(
      (file) => SectionsOutput([
        (
          labelKey: 'animated_image_morse_code.image',
          output: BinaryOutput(file.bytes, mime: file.mime!, name: file.name),
        ),
        (
          labelKey: 'animated_image_morse_code.morse',
          output: TextOutput(words.map((word) => word.join(' ')).join(' | ')),
        ),
      ]),
    );
  }

  static Result<List<Shown>> _sequence(
    String text,
    String field,
    int count,
    int duration,
  ) => readSequence(text, field: field, count: count, duration: duration);

  /// Punkt 1, Strich 3, Pausen 1, 3 und 7 Punkte lang.
  static Iterable<Shown> _blink(List<List<String>> words, int dot) sync* {
    for (final (w, word) in words.indexed) {
      if (w > 0) yield (image: 1, duration: 7 * dot);
      for (final (l, letter) in word.indexed) {
        if (l > 0) yield (image: 1, duration: 3 * dot);
        for (var i = 0; i < letter.length; i++) {
          if (i > 0) yield (image: 1, duration: dot);
          yield (image: 0, duration: letter[i] == '.' ? dot : 3 * dot);
        }
      }
    }
  }

  /// Ohne eigene Bilder: ein Licht vor Schwarz.
  static Picture _lamp({required bool on}) {
    const size = 200;
    final data = Uint8List(size * size * 3);
    if (on) {
      for (var y = 0; y < size; y++) {
        for (var x = 0; x < size; x++) {
          final dx = x * 2 - size + 1, dy = y * 2 - size + 1;
          if (dx * dx + dy * dy > 140 * 140) continue;
          final at = (y * size + x) * 3;
          data[at] = 0xFF;
          data[at + 1] = 0xE0;
          data[at + 2] = 0x40;
        }
      }
    }
    return samplesImage((width: size, height: size, channels: 3, data: data));
  }

  @override
  Future<Result<ToolOutput>> decode(
    AnimatedImageMorseCodeModel model,
    RunContext ctx,
  ) async {
    final Animation animation;
    switch (await readAnimation(model.file!, ctx)) {
      case Ok(:final value):
        animation = value;
      case Err(:final error):
        return Err(error);
    }
    final groups = similarImages(animation.images);
    await ctx.checkpoint();
    // Nummern der Gruppen in der Reihenfolge ihres ersten Auftretens.
    final images = [
      for (final (i, group) in groups.indexed)
        if (groups.indexOf(group) == i) animation.images[i],
    ];
    if (images.length < 2) {
      return const Err(
        AppException(
          'error_animated_image_morse_code_still',
          fields: {'field': 'file'},
        ),
      );
    }
    final frames = [
      for (final (:image, :duration) in animation.frames)
        (
          image: groups[image],
          // Kürzere Bilder zeigen die Browser eine Zehntelsekunde lang.
          duration: duration <= 10 ? 100 : duration,
        ),
    ];
    final counts = [
      for (var i = 0; i < images.length; i++)
        frames.where((frame) => frame.image == i).length,
    ];
    final Set<int> on;
    if (model.signals.trim().isEmpty) {
      on = brightImages(images, counts);
    } else {
      final chosen = readSequence(
        model.signals,
        field: 'signals',
        count: images.length,
        duration: 0,
      );
      switch (chosen) {
        case Ok(:final value):
          on = {for (final entry in value) entry.image};
        case Err(:final error):
          return Err(error);
      }
    }
    final morse = morseOf(signalsOf(frames, on.contains));
    return Ok(
      SectionsOutput([
        (
          labelKey: 'animated_image_morse_code.text',
          output: TextOutput(decodeMorse(morse, MorseCode.itu).text),
        ),
        (
          labelKey: 'animated_image_morse_code.morse',
          output: TextOutput(morse),
        ),
        (
          labelKey: 'animated_image_morse_code.images',
          output: TableOutput(
            const [
              'animated_image_morse_code.number',
              'animated_image_morse_code.meaning',
              'animated_image_morse_code.count',
            ],
            [
              for (var i = 0; i < images.length && i < _shownImages; i++)
                [
                  '${i + 1}',
                  on.contains(i)
                      ? 'animated_image_morse_code.signal'
                      : 'animated_image_morse_code.pause',
                  '${counts[i]}',
                ],
            ],
            translatedColumns: const {1},
            sortTranslated: false,
            images: {
              for (final (i, image) in images.take(_shownImages).indexed)
                '${i + 1}': previewPng(image),
            },
          ),
        ),
      ]),
    );
  }
}

/// So viele verschiedene Bilder zeigt die Tabelle.
const _shownImages = 200;

ToolEntry createEntry() => const ToolEntry(AnimatedImageMorseCodeTool());
