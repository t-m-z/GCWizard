#!/usr/bin/env sh
# Alle Pflichtprüfungen des Neubaus (CI-006 bis CI-008), lokal und auf GitHub gleich.
set -e
cd "$(dirname "$0")/.."
sh tool/setup.sh
(cd gcw_core && dart run tool/gen.dart --check)
dart format --output none --set-exit-if-changed \
  gcw_core/lib gcw_core/test gcw_core/tool gcw_server/bin gcw_server/lib gcw_server/test gcw_app/lib gcw_app/test
flutter analyze
(cd gcw_core && dart test)
(cd gcw_server && dart test)
(cd gcw_app && flutter test --exclude-tags golden,slow)
