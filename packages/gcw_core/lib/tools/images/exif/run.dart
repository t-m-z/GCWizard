/// Metadaten von Bildern: das Tool.
library;

import 'dart:convert';
import 'dart:typed_data';

import '../../../domain/coordinates/input.dart';
import '../../../domain/files/file_length.dart';
import '../../../domain/image_metadata/exif.dart';
import '../../../domain/image_metadata/image_metadata.dart';
import '../../../domain/image_metadata/xmp.dart';
import '../../../domain/images/image_file.dart';
import '../../../src/coords.dart';
import '../../../src/fields.dart';
import '../../../src/map_scene.dart';
import '../../../src/navigation.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'model.dart';

final class ExifTool extends CalcTool<ExifModel> {
  const ExifTool();

  @override
  ToolDefinition get definition => exifDefinition;

  @override
  ExifModel create(FieldValues values) => (file: values.file('file'));

  @override
  Result<ToolOutput> run(ExifModel model, RunContext ctx) {
    final bytes = model.file.bytes;
    final mime =
        imageTypeOf(bytes)?.mime ?? (_isJpeg(bytes) ? 'image/jpeg' : null);
    if (mime == null) return const Err(AppException('error_file_type'));
    final data = readImageMetadata(bytes);
    final position = _position(data, ctx);
    final (named, plain) = _split(data.comments);
    return Ok(
      SectionsOutput([
        (labelKey: 'exif.section_file', output: _file(model, mime, data)),
        if (position != null) ...[
          (labelKey: 'exif.position', output: CoordinateOutput(position)),
          (
            labelKey: 'result.map',
            output: MapOutput(
              MapScene(
                points: [
                  MapPoint(
                    position,
                    'exif.position',
                    role: MapPointRole.result,
                  ),
                ],
              ),
            ),
          ),
        ],
        for (final text in plain)
          (labelKey: 'exif.comment', output: TextOutput(text)),
        if (named.isNotEmpty)
          (labelKey: 'exif.section_texts', output: _table(named)),
        if (data.exif case final exif?)
          for (final MapEntry(:key, :value) in exif.sections.entries)
            (labelKey: 'exif.section_$key', output: _table(value)),
        if (data.exif?.thumbnail case final thumbnail?)
          (labelKey: 'exif.thumbnail', output: _thumbnail(thumbnail)),
        if (data.xmp.isNotEmpty)
          (labelKey: 'exif.section_xmp', output: _table(data.xmp)),
        if (data.format.isNotEmpty)
          (labelKey: 'exif.section_format', output: _table(data.format)),
      ]),
    );
  }

  /// Ein abgeschnittenes Foto kann noch lesbare Angaben enthalten.
  static bool _isJpeg(Uint8List bytes) =>
      bytes.length > 3 &&
      bytes[0] == 0xFF &&
      bytes[1] == 0xD8 &&
      bytes[2] == 0xFF;

  static TableOutput _file(ExifModel model, String mime, ImageMetadata data) {
    final bytes = model.file.bytes;
    final size = imageSize(bytes);
    final length = fileLength(bytes);
    return TableOutput(
      _columns,
      [
        ['exif.name', model.file.name],
        ['exif.type', mime],
        ['exif.bytes', '${bytes.length}'],
        if (size != null) ...[
          ['exif.width', '${size.width}'],
          ['exif.height', '${size.height}'],
          if (size.frames > 1) ['exif.frames', '${size.frames}'],
        ],
        if (data.profile case final profile?) ['exif.profile', profile],
        // Ein Hinweis auf versteckte Daten.
        if (length != null && length < bytes.length)
          ['exif.appended', '${bytes.length - length}'],
      ],
      translatedColumns: const {0},
      sortTranslated: false,
    );
  }

  static const _columns = ['exif.entry', 'exif.value'];

  static TableOutput _table(List<MetadataEntry> entries) =>
      TableOutput(_columns, [
        for (final (:name, :value) in entries) [name, value],
      ]);

  static BinaryOutput _thumbnail(Uint8List bytes) {
    final type = imageTypeOf(bytes);
    return BinaryOutput(
      bytes,
      mime: type?.mime ?? 'application/octet-stream',
      name: 'thumbnail.${type?.extension ?? 'bin'}',
    );
  }

  /// Texte mit Namen (PNG) und ohne (JPEG, GIF).
  static (List<MetadataEntry>, List<String>) _split(
    List<MetadataEntry> comments,
  ) => (
    [
      for (final c in comments)
        if (c.name.isNotEmpty) c,
    ],
    [
      for (final c in comments)
        if (c.name.isEmpty) const LineSplitter().convert(c.value).join('\n'),
    ],
  );

  /// Aus Exif, sonst aus XMP. Dort kann auch der Ortsname eine Koordinate sein.
  static Coordinate? _position(ImageMetadata data, RunContext ctx) {
    final found = data.exif?.position ?? xmpPosition(data.xmp);
    if (found != null) return Coordinate(found.latitude, found.longitude);
    for (final (:name, :value) in data.xmp) {
      if (!name.endsWith(':Location')) continue;
      final place = readCoordinateText(value, ctx.catalogs.coordinateFormats);
      if (place != null) return place;
    }
    return null;
  }

  /// Die gewählte Datei anders ansehen, wie in der bisherigen App.
  @override
  List<OpenToolAction> openActions(ExifModel model, ToolOutput output) => [
    OpenToolAction('hiddendata', {'mode': 'decode', 'file': model.file}),
  ];
}

ToolEntry createEntry() => const ToolEntry(ExifTool());
