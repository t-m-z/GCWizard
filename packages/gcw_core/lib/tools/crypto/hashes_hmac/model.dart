/// HMAC: geprüfte Eingabe.
library;

final class HashesHmacModel {
  final String member;
  final String input;
  final String key;
  const HashesHmacModel({
    required this.member,
    required this.input,
    required this.key,
  });
}
