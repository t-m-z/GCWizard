/// Symbole einer Tabelle als Bilder (BODY-009): das Raster zum Antippen, die
/// Folge zu einem Text und zwei Knöpfe zum Bearbeiten des Textes.
library;

import 'dart:typed_data';

import 'package:gcw_core/gcw_core.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n.dart';
import '../tokens.dart';

/// Größe eines Symbolbildes. Der Hintergrund ist immer weiß: Die Bilder sind
/// schwarz gezeichnet und wären im dunklen Design sonst kaum zu sehen.
const _imageSize = 56.0;
const _tileWidth = 72.0;

/// Breite für Tabellen, die oft Wörter statt Zeichen zeigen, wie „Hunde
/// erlaubt“. Drei Spalten passen aufs Handy.
const _wideTileWidth = 96.0;

bool _isWord(SymbolEntry symbol) => symbol.code.length > 8;

/// Raster aller Symbole. Tippen ruft [onTap]; darunter steht der Text, für den
/// das Symbol steht.
class SymbolGrid extends StatelessWidget {
  const SymbolGrid({super.key, required this.table, required this.onTap});

  final SymbolTable table;
  final ValueChanged<SymbolEntry> onTap;

  @override
  Widget build(BuildContext context) {
    final words = table.entries.where(_isWord).length;
    final wide = words * 3 > table.entries.length;
    return Wrap(
      spacing: GcwMetrics.space8,
      runSpacing: GcwMetrics.space8,
      children: [
        for (final symbol in table.entries)
          // Der Dateiname ist eindeutig, der Code nicht: Eine Tabelle darf für
          // ein Zeichen mehrere Bilder haben.
          Semantics(
            key: ValueKey('symbols.tile.${symbol.image}'),
            button: true,
            label: symbol.code,
            excludeSemantics: true,
            onTap: () => onTap(symbol),
            child: InkWell(
              onTap: () => onTap(symbol),
              child: SizedBox(
                width: wide ? _wideTileWidth : _tileWidth,
                child: Column(
                  children: [
                    SymbolImage(table.images[symbol.image]),
                    Text(
                      // Ein Leerzeichen wäre als Beschriftung unsichtbar.
                      symbol.code == ' ' ? '␣' : symbol.code,
                      textAlign: TextAlign.center,
                      style: wide || _isWord(symbol)
                          ? Theme.of(context).textTheme.bodySmall
                          : null,
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// Die Symbole zu [text] in Lesereihenfolge. Ein Zeichen ohne Symbol bleibt
/// als Lücke stehen, wie in der alten App.
class SymbolSequence extends StatelessWidget {
  const SymbolSequence({
    super.key,
    required this.table,
    required this.text,
    this.gaps = true,
  });

  final SymbolTable table;
  final String text;

  /// `false`: Zeichen ohne Symbol fallen weg.
  final bool gaps;

  @override
  Widget build(BuildContext context) => Semantics(
    label: text,
    image: true,
    excludeSemantics: true,
    child: Wrap(
      children: [
        for (final symbol in table.encode(text))
          if (symbol == null) ...[
            if (gaps) const SizedBox.square(dimension: _imageSize),
          ] else
            SymbolImage(table.images[symbol.image]),
      ],
    ),
  );
}

/// Leerzeichen anfügen und letztes Zeichen löschen. Alles löschen kann schon das
/// Textfeld selbst.
class SymbolTextActions extends StatelessWidget {
  const SymbolTextActions({
    super.key,
    required this.controller,
    required this.locale,
  });

  final TextEditingController controller;
  final String locale;

  @override
  Widget build(BuildContext context) {
    final text = controller.text;
    return Row(
      children: [
        IconButton(
          key: const ValueKey('symbols.space'),
          tooltip: tr(locale, 'symbols_space'),
          icon: const Icon(Icons.space_bar),
          onPressed: () => controller.text = '$text ',
        ),
        IconButton(
          key: const ValueKey('symbols.backspace'),
          tooltip: tr(locale, 'symbols_backspace'),
          icon: const Icon(Icons.backspace_outlined),
          onPressed: text.isEmpty
              ? null
              : () => controller.text = text.characters.skipLast(1).string,
        ),
      ],
    );
  }
}

/// Ein Bild auf weißem Grund, in der Größe aller Symbole.
class SymbolImage extends StatelessWidget {
  const SymbolImage(this.bytes, {super.key});

  final Uint8List? bytes;

  @override
  Widget build(BuildContext context) => Container(
    width: _imageSize,
    height: _imageSize,
    color: Colors.white,
    child: switch (bytes) {
      final bytes? => Image.memory(
        bytes,
        fit: BoxFit.contain,
        // Ohne das blinkt die Folge bei jeder Eingabe.
        gaplessPlayback: true,
        errorBuilder: (_, _, _) => const Icon(Icons.broken_image_outlined),
      ),
      null => null,
    },
  );
}
