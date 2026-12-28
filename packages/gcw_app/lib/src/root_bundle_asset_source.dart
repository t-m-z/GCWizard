/// Asset-Adapter der App: liest aus dem Flutter-Bundle (T6).
library;

import 'package:flutter/services.dart';
import 'package:gcw_core/gcw_core.dart';

final class RootBundleAssetSource implements AssetSource {
  const RootBundleAssetSource();

  @override
  Future<String> loadString(String path) =>
      rootBundle.loadString('packages/gcw_core/$path');
}
