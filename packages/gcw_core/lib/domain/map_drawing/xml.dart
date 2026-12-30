/// Kleiner XML-Leser für GPX und KML: Elemente, Attribute und Text. Namen
/// ohne Vorsatz, `gpx:wpt` ist `wpt`. Prüft kein Schema.
library;

final class XmlNode {
  XmlNode(this.name, this.attributes);

  final String name;
  final Map<String, String> attributes;
  final children = <XmlNode>[];
  final _text = StringBuffer();

  /// Der Text direkt in diesem Element.
  String get text => _text.toString().trim();

  XmlNode? child(String name) {
    for (final node in children) {
      if (node.name == name) return node;
    }
    return null;
  }

  /// Alle Nachkommen mit einem dieser Namen, in der Reihenfolge der Datei.
  Iterable<XmlNode> all(Set<String> names) sync* {
    final stack = [this];
    while (stack.isNotEmpty) {
      final node = stack.removeLast();
      if (!identical(node, this) && names.contains(node.name)) yield node;
      stack.addAll(node.children.reversed);
    }
  }
}

final _attribute = RegExp(r'''([^\s=]+)\s*=\s*(?:"([^"]*)"|'([^']*)')''');
final _entity = RegExp(r'&(#x[0-9a-fA-F]{1,6}|#[0-9]{1,7}|[a-z]+);');

String _local(String name) => name.substring(name.indexOf(':') + 1);

String _decode(String text) => !text.contains('&')
    ? text
    : text.replaceAllMapped(_entity, (match) {
        final name = match[1]!;
        final code = name.startsWith('#x')
            ? int.parse(name.substring(2), radix: 16)
            : name.startsWith('#')
            ? int.parse(name.substring(1))
            : null;
        if (code != null) {
          return code <= 0x10FFFF ? String.fromCharCode(code) : match[0]!;
        }
        return switch (name) {
          'lt' => '<',
          'gt' => '>',
          'amp' => '&',
          'quot' => '"',
          'apos' => "'",
          _ => match[0]!,
        };
      });

/// Das oberste Element oder `null`, wenn [source] kein vollständiges XML ist.
XmlNode? parseXml(String source) {
  XmlNode? root;
  final open = <XmlNode>[];
  var at = 0;
  while (true) {
    final start = source.indexOf('<', at);
    if (start < 0) return open.isEmpty ? root : null;
    if (open.isNotEmpty) {
      open.last._text.write(_decode(source.substring(at, start)));
    }

    /// Springt hinter [end]; `false`, wenn es fehlt.
    bool skip(String end) {
      final found = source.indexOf(end, start);
      at = found + end.length;
      return found >= 0;
    }

    if (source.startsWith('<!--', start)) {
      if (!skip('-->')) return null;
    } else if (source.startsWith('<![CDATA[', start)) {
      if (!skip(']]>')) return null;
      if (open.isNotEmpty) {
        open.last._text.write(source.substring(start + 9, at - 3));
      }
    } else if (source.startsWith('<?', start)) {
      if (!skip('?>')) return null;
    } else if (source.startsWith('<!', start)) {
      // DOCTYPE; eigene Regeln stehen in eckigen Klammern.
      final end = source.indexOf('>', start);
      final bracket = source.indexOf('[', start);
      if (!skip(bracket >= 0 && bracket < end ? ']>' : '>')) return null;
    } else if (source.startsWith('</', start)) {
      if (!skip('>') || open.isEmpty) return null;
      final name = source.substring(start + 2, at - 1).trim();
      if (open.removeLast().name != _local(name)) return null;
    } else {
      var end = start + 1;
      String? quote;
      for (; end < source.length; end++) {
        final char = source[end];
        if (quote != null) {
          if (char == quote) quote = null;
        } else if (char == '"' || char == "'") {
          quote = char;
        } else if (char == '>') {
          break;
        }
      }
      if (end >= source.length) return null;
      at = end + 1;
      final closed = source[end - 1] == '/';
      final tag = source.substring(start + 1, closed ? end - 1 : end);
      final space = tag.indexOf(RegExp(r'\s'));
      final name = space < 0 ? tag : tag.substring(0, space);
      if (name.isEmpty) return null;
      final node = XmlNode(_local(name), {
        if (space >= 0)
          for (final match in _attribute.allMatches(tag, space))
            _local(match[1]!): _decode(match[2] ?? match[3]!),
      });
      if (open.isNotEmpty) {
        open.last.children.add(node);
      } else if (root == null) {
        root = node;
      } else {
        return null;
      }
      if (!closed) open.add(node);
    }
  }
}

/// Text für ein Element oder Attribut. Steuerzeichen sind in XML verboten.
String xmlEscape(String text) => text
    .replaceAll(RegExp(r'[\x00-\x08\x0B\x0C\x0E-\x1F]'), '')
    .replaceAll('&', '&amp;')
    .replaceAll('<', '&lt;')
    .replaceAll('>', '&gt;')
    .replaceAll('"', '&quot;');
