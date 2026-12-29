/// Startzahl für Zufallswerte (`SeedFieldKind`): Zahlenfeld und Knopf, der eine
/// neue Startzahl einträgt.
library;

import 'dart:math';

import 'package:gcw_core/gcw_core.dart' show maxSeed;
import 'package:material_ui/material_ui.dart';

import '../l10n.dart';
import '../tokens.dart';

/// Liefert eine neue Startzahl. Dienst der App, damit Tests sie festlegen
/// können (ARCH-013).
typedef SeedSource = int Function();

int randomSeed() => Random.secure().nextInt(maxSeed + 1);

/// 128 Bit als 32 Hexadezimalziffern, für `SeedFieldKind(long: true)`.
String longSeed(SeedSource newSeed) =>
    [for (var i = 0; i < 4; i++) newSeed().toRadixString(16).padLeft(8, '0')]
        .join();

class GcwSeedField extends StatelessWidget {
  const GcwSeedField({
    super.key,
    required this.input,
    required this.controller,
    required this.locale,
    required this.newSeed,
  });

  /// Das Zahlenfeld.
  final Widget input;
  final TextEditingController controller;
  final String locale;
  final String Function() newSeed;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      input,
      const SizedBox(height: GcwMetrics.space8),
      FilledButton.icon(
        key: const ValueKey('seed.new'),
        onPressed: () => controller.text = newSeed(),
        icon: const Icon(Icons.casino_outlined),
        label: Text(tr(locale, 'seed.new')),
      ),
    ],
  );
}
