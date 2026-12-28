/// Multitool: Modell (mehrere Decoder gleichzeitig, wie im Bestand).
library;

final class MultiToolModel {
  final List<String> decoders;
  final String input;
  const MultiToolModel({required this.decoders, required this.input});
}
