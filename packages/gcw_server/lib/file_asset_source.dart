/// Asset-Adapter des Servers: liest aus dem Dateisystem (T6).
library;

import 'dart:io';
import 'dart:typed_data';

import 'package:gcw_core/gcw_core.dart';

final class FileAssetSource implements AssetSource {
  final String root;
  const FileAssetSource(this.root);

  @override
  Future<String> loadString(String path) => File('$root/$path').readAsString();

  @override
  Future<Uint8List> loadBytes(String path) => File('$root/$path').readAsBytes();
}
