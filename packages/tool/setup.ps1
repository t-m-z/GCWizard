# Erzeugt die generierten Dateien nach einem frischen Checkout (ADR-0040).
$ErrorActionPreference = "Stop"
Set-Location (Split-Path $PSScriptRoot -Parent)
flutter pub get --enforce-lockfile
Push-Location packages/gcw_core
dart run tool/gen.dart
Pop-Location
Write-Host "Setup fertig: Registry erzeugt."