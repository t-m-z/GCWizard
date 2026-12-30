/// Animierte Bilder: das Tool.
library;

import '../../../domain/animations/animation.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'model.dart';

/// So viele Einzelbilder zeigt die Tabelle, das ZIP-Archiv enthält alle.
const _shownFrames = 500;

final class AnimatedImageTool extends CodecTool<AnimatedImageModel> {
  const AnimatedImageTool();

  @override
  ToolDefinition get definition => animatedImageDefinition;

  @override
  AnimatedImageModel create(FieldValues values) {
    final encode = values.mode == 'encode';
    return (
      files: [
        values.file('file'),
        if (encode) ...[
          ?values.optionalFile('file2'),
          ?values.optionalFile('file3'),
          ?values.optionalFile('file4'),
        ],
      ],
      sequence: encode ? values.text('sequence') : '',
      duration: encode ? values.integer('duration') : 0,
      back: encode && values.flag('back'),
      total: encode ? values.integer('total') : 0,
      loops: encode ? values.integer('loops') : 0,
      scale: encode ? values.integer('scale') : 100,
    );
  }

  @override
  Future<Result<ToolOutput>> encode(
    AnimatedImageModel model,
    RunContext ctx,
  ) async {
    ctx.progressIndeterminate();
    final sources = <ImageSource>[];
    for (final file in model.files) {
      await ctx.checkpoint();
      switch (imagesIn(file)) {
        case Ok(:final value):
          sources.addAll(value);
        case Err(:final error):
          return Err(error);
      }
    }
    final read = readSequence(
      model.sequence,
      field: 'sequence',
      count: sources.length,
      duration: model.duration,
    );
    final List<Shown> frames;
    switch (read) {
      case Ok(:final value):
        frames = [
          ...value,
          if (value.isEmpty)
            for (var i = 0; i < sources.length; i++)
              (image: i, duration: model.duration),
        ];
      case Err(:final error):
        return Err(error);
    }
    // 1 2 3 2: Das erste und das letzte Bild stehen nicht doppelt so lang.
    if (model.back) frames.addAll(frames.reversed.skip(1).toList());
    final each = model.total ~/ frames.length;
    final file = await writeAnimation(
      'animation.gif',
      sources,
      joined([
        for (final frame in frames)
          model.total == 0 ? frame : (image: frame.image, duration: each),
      ]),
      loops: model.loops,
      scale: model.scale,
      ctx: ctx,
    );
    return file.map(
      (file) => BinaryOutput(file.bytes, mime: file.mime!, name: file.name),
    );
  }

  @override
  Future<Result<ToolOutput>> decode(
    AnimatedImageModel model,
    RunContext ctx,
  ) async {
    final Animation animation;
    switch (await readAnimation(model.files.single, ctx)) {
      case Ok(:final value):
        animation = value;
      case Err(:final error):
        return Err(error);
    }
    final (:images, :frames, :loops) = animation;
    final previews = [
      for (final image in images.take(_shownFrames)) previewPng(image),
    ];
    await ctx.checkpoint();
    final first = <int, int>{};
    return Ok(
      SectionsOutput([
        (
          labelKey: 'animated_image.overview',
          output: TableOutput(
            const ['animated_image.entry', 'animated_image.value'],
            [
              ['animated_image.frames', '${frames.length}'],
              ['animated_image.images', '${images.length}'],
              [
                'animated_image.sum',
                '${frames.fold<int>(0, (sum, f) => sum + f.duration)}',
              ],
              ['animated_image.loops', loops == 0 ? '∞' : '$loops'],
            ],
            translatedColumns: const {0},
            sortTranslated: false,
          ),
        ),
        (
          labelKey: 'animated_image.table',
          output: TableOutput(
            const [
              'animated_image.frame',
              'animated_image.time',
              'animated_image.same',
            ],
            [
              for (final (i, frame) in frames.take(_shownFrames).indexed)
                [
                  '${i + 1}',
                  '${frame.duration}',
                  switch (first.putIfAbsent(frame.image, () => i)) {
                    final at when at == i => '',
                    final at => '${at + 1}',
                  },
                ],
            ],
            images: {
              for (final (i, frame) in frames.take(_shownFrames).indexed)
                if (frame.image < previews.length)
                  '${i + 1}': previews[frame.image],
            },
          ),
        ),
        (
          labelKey: 'animated_image.zip',
          output: BinaryOutput(
            imagesZip(images),
            mime: 'application/zip',
            name: 'images.zip',
          ),
        ),
      ]),
    );
  }
}

ToolEntry createEntry() => const ToolEntry(AnimatedImageTool());
