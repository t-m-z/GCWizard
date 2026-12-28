#!/usr/bin/env sh
# Erzeugt die generierten Dateien nach einem frischen Checkout (ADR-0040).
# Der Generator schreibt sie bereits formatiert.
set -e
cd "$(dirname "$0")/.."
flutter pub get --enforce-lockfile
(cd packages/gcw_core && dart run tool/gen.dart)
echo "Setup fertig: Registry erzeugt."
