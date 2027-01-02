/// `GcwCodeEditor`: Eingabe von Quelltext mit Zeilennummern und Hervorhebung
/// (UI-Handbuch 41).
///
/// Lange Zeilen bricht der Editor um; die Nummer steht dann an der ersten
/// Zeile. Mit `wrap: false` rollt er stattdessen waagerecht. Die Farben sind Rollen des Themes. Die Sprache ist ein Wert
/// ([GcwCodeLanguage]), damit sie die Wörter eines Tools nennen kann.
library;

import 'dart:math';

import 'package:flutter/services.dart';
import 'package:gcw_core/gcw_core.dart' show ClipboardService, CodeSigns;
import 'package:material_ui/material_ui.dart';

import '../l10n.dart';
import '../tokens.dart';
import 'gcw_text_input.dart';

/// Was der Editor hervorhebt. Alle Wörter stehen in Kleinbuchstaben. Mit
/// `escapes` gehört in Texten das Zeichen nach `\` dazu, auch ein `"`.
final class GcwCodeLanguage {
  GcwCodeLanguage({
    required this.keywords,
    required this.names,
    required String comment,
    bool escapes = false,
  }) : _pattern = RegExp(
         '(?<comment>$comment)'
         '${escapes ? r'|(?<text>"(?:[^"\\\n]|\\.)*"?)' : r'|(?<text>"[^"\n]*"?)'}'
         r'|(?<word>[A-Za-z_][A-Za-z_0-9]*)'
         r'|(?<number>\d+(?:\.\d+)?)',
         caseSensitive: false,
       );

  /// Befehle aus einzelnen Zeichen.
  GcwCodeLanguage.signs(CodeSigns signs)
    : keywords = const {},
      names = const {},
      _pattern = RegExp(
        r'(?<comment>"[^"\n]*")'
        '|(?<keyword>${_any(signs.flow)})'
        '|(?<literal>${_any(signs.compute)})'
        '|(?<strong>${_any(signs.io)})',
      );

  static String _any(String signs) =>
      '(?:${signs.split('').map(RegExp.escape).join('|')})+';

  final Set<String> keywords;

  /// Eingebaute Funktionen und Konstanten.
  final Set<String> names;
  final RegExp _pattern;

  List<TextSpan> _spans(String text, ColorScheme colors) {
    final comment = TextStyle(
      color: colors.onSurfaceVariant,
      fontStyle: FontStyle.italic,
    );
    final keyword = TextStyle(
      color: colors.secondary,
      fontWeight: FontWeight.bold,
    );
    final name = TextStyle(color: colors.secondary);
    final literal = TextStyle(color: colors.tertiary);
    const strong = TextStyle(fontWeight: FontWeight.bold);
    final spans = <TextSpan>[];
    var end = 0;
    for (final match in _pattern.allMatches(text)) {
      final group = match.groupNames.firstWhere(
        (name) => match.namedGroup(name) != null,
      );
      final word = match[0]!.toLowerCase();
      final style = switch (group) {
        'comment' => comment,
        'keyword' => keyword,
        'strong' => strong,
        'word' when keywords.contains(word) => keyword,
        'word' when names.contains(word) => name,
        'word' => null,
        _ => literal,
      };
      if (style == null) continue;
      if (match.start > end) {
        spans.add(TextSpan(text: text.substring(end, match.start)));
      }
      spans.add(TextSpan(text: match[0], style: style));
      end = match.end;
    }
    return spans..add(TextSpan(text: text.substring(end)));
  }
}

/// Färbt den Text; sonst ein gewöhnlicher Controller.
class _CodeController extends TextEditingController {
  _CodeController(this.language, {super.text});

  final GcwCodeLanguage language;
  (String, ColorScheme, List<TextSpan>)? _last;

  @override
  TextSpan buildTextSpan({
    required BuildContext context,
    TextStyle? style,
    required bool withComposing,
  }) {
    final colors = Theme.of(context).colorScheme;
    final last = _last;
    // Auch jede Bewegung des Cursors fragt hier an.
    final List<TextSpan> spans;
    if (last != null && last.$1 == text && last.$2 == colors) {
      spans = last.$3;
    } else {
      spans = language._spans(text, colors);
      _last = (text, colors, spans);
    }
    return TextSpan(style: style, children: spans);
  }
}

class GcwCodeEditor extends StatefulWidget {
  const GcwCodeEditor({
    super.key,
    required this.controller,
    required this.label,
    required this.locale,
    required this.clipboard,
    required this.language,
    this.errorText,
    this.readOnly = false,
    this.wrap = true,
  });

  /// Hält den Wert. Der Editor führt einen eigenen Controller für die Farben
  /// und gleicht beide ab.
  final TextEditingController controller;
  final String label;
  final String locale;
  final ClipboardService clipboard;
  final GcwCodeLanguage language;
  final String? errorText;
  final bool readOnly;

  /// `false` für Quelltext, in dem der Platz in der Zeile zählt.
  final bool wrap;

  @override
  State<GcwCodeEditor> createState() => _GcwCodeEditorState();
}

class _GcwCodeEditorState extends State<GcwCodeEditor> {
  static const _minLines = 6, _maxLines = 20;

  late final _code = _CodeController(
    widget.language,
    text: widget.controller.text,
  );
  final _focus = FocusNode();
  final _scroll = ScrollController();

  @override
  void initState() {
    super.initState();
    _code.addListener(_store);
    _focus.addListener(_rebuild);
    widget.controller.addListener(_load);
  }

  @override
  void didUpdateWidget(GcwCodeEditor old) {
    super.didUpdateWidget(old);
    if (old.controller == widget.controller) return;
    old.controller.removeListener(_load);
    widget.controller.addListener(_load);
    _load();
  }

  @override
  void dispose() {
    widget.controller.removeListener(_load);
    _code.dispose();
    _focus.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _rebuild() => setState(() {});

  void _store() {
    if (_code.text == widget.controller.text) return;
    widget.controller.text = _code.text;
    _rebuild();
  }

  void _load() {
    if (_code.text != widget.controller.text) {
      _code.text = widget.controller.text;
    }
  }

  Future<void> _paste() async {
    final text = (await Clipboard.getData(Clipboard.kTextPlain))?.text ?? '';
    await widget.clipboard.add(text);
    if (mounted) insertAtCursor(_code, text);
  }

  @override
  Widget build(BuildContext context) {
    final locale = widget.locale;
    final style = monoStyle(context);
    final lineHeight = (TextPainter(
      text: TextSpan(text: '0', style: style),
      textDirection: TextDirection.ltr,
      textScaler: MediaQuery.textScalerOf(context),
      strutStyle: _strut(style),
    )..layout()).height;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (!widget.readOnly)
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              if (_code.text.isNotEmpty)
                IconButton(
                  key: const ValueKey('gcw_clear'),
                  tooltip: tr(locale, 'clear'),
                  icon: const Icon(Icons.clear),
                  onPressed: _code.clear,
                ),
              IconButton(
                key: const ValueKey('gcw_paste'),
                tooltip: tr(locale, 'paste'),
                icon: const Icon(Icons.content_paste),
                onPressed: _paste,
              ),
            ],
          ),
        InputDecorator(
          isFocused: _focus.hasFocus,
          decoration: InputDecoration(
            labelText: widget.label,
            floatingLabelBehavior: FloatingLabelBehavior.always,
            errorText: widget.errorText,
            contentPadding: const EdgeInsets.fromLTRB(
              GcwMetrics.space8,
              GcwMetrics.space16,
              GcwMetrics.space8,
              GcwMetrics.space8,
            ),
          ),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: _minLines * lineHeight,
              maxHeight: _maxLines * lineHeight,
            ),
            child: Scrollbar(
              controller: _scroll,
              child: SingleChildScrollView(
                controller: _scroll,
                child: LayoutBuilder(
                  builder: (context, constraints) => _lines(
                    context,
                    style,
                    minHeight: _minLines * lineHeight,
                    width: constraints.maxWidth,
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _sideways(double width, Widget field) => widget.wrap
      ? field
      : SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: SizedBox(width: width, child: field),
        );

  /// So gibt auch das Textfeld jeder Zeile dieselbe Höhe.
  static StrutStyle _strut(TextStyle style) =>
      StrutStyle.fromTextStyle(style, forceStrutHeight: true);

  Widget _lines(
    BuildContext context,
    TextStyle style, {
    required double minHeight,
    required double width,
  }) {
    final colors = Theme.of(context).colorScheme;
    final scaler = MediaQuery.textScalerOf(context);
    final text = _code.text;
    final starts = [0, for (final match in '\n'.allMatches(text)) match.end];
    final numberStyle = style.copyWith(color: colors.onSurfaceVariant);
    final digits = max(2, '${starts.length}'.length);
    final numberWidth = (TextPainter(
      text: TextSpan(text: '0' * digits, style: numberStyle),
      textDirection: TextDirection.ltr,
      textScaler: scaler,
    )..layout()).width.ceilToDouble();
    const gap = GcwMetrics.space8, line = 1.0, cursorWidth = 2.0;
    // Neben dem Text hält das Textfeld Platz für den Cursor frei.
    final textWidth = width - numberWidth - 2 * gap - line - cursorWidth - 1;
    final painter = TextPainter(
      text: _code.buildTextSpan(
        context: context,
        style: style,
        withComposing: false,
      ),
      textDirection: TextDirection.ltr,
      textScaler: scaler,
      strutStyle: _strut(style),
    )..layout(maxWidth: widget.wrap ? max(0, textWidth) : double.infinity);
    final numbers = [
      for (final start in starts)
        painter.getOffsetForCaret(TextPosition(offset: start), Rect.zero).dy,
    ];
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ExcludeSemantics(
            child: CustomPaint(
              size: Size(numberWidth, 0),
              painter: _LineNumbers(numbers, numberStyle, scaler),
              child: SizedBox(width: numberWidth),
            ),
          ),
          const SizedBox(width: gap),
          SizedBox(
            width: line,
            child: ColoredBox(color: colors.outlineVariant),
          ),
          const SizedBox(width: gap),
          Expanded(
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: minHeight),
              child: Semantics(
                label: widget.label,
                child: _sideways(
                  max(textWidth, painter.width) + cursorWidth + 1,
                  TextField(
                    controller: _code,
                    focusNode: _focus,
                    readOnly: widget.readOnly,
                    autocorrect: false,
                    enableSuggestions: false,
                    smartDashesType: SmartDashesType.disabled,
                    smartQuotesType: SmartQuotesType.disabled,
                    keyboardType: TextInputType.multiline,
                    maxLines: null,
                    style: style,
                    strutStyle: _strut(style),
                    cursorWidth: cursorWidth,
                    // Es scrollt der Rahmen, samt den Nummern.
                    scrollPhysics: const NeverScrollableScrollPhysics(),
                    decoration:
                        InputDecoration.collapsed(
                          hintText: null,
                          filled: false,
                          border: InputBorder.none,
                        ).copyWith(
                          // Den Rahmen zeichnet der `InputDecorator` außen.
                          enabledBorder: InputBorder.none,
                          focusedBorder: InputBorder.none,
                        ),
                    contextMenuBuilder: (context, state) => gcwTextContextMenu(
                      context,
                      state,
                      locale: widget.locale,
                      clipboard: widget.clipboard,
                      inputType: GcwInputType.text,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LineNumbers extends CustomPainter {
  _LineNumbers(this.tops, this.style, this.scaler);

  final List<double> tops;
  final TextStyle style;
  final TextScaler scaler;

  @override
  void paint(Canvas canvas, Size size) {
    final visible = canvas.getLocalClipBounds();
    for (final (i, top) in tops.indexed) {
      if (top > visible.bottom) return;
      if (top < visible.top - 200) continue;
      final number = TextPainter(
        text: TextSpan(text: '${i + 1}', style: style),
        textDirection: TextDirection.ltr,
        textScaler: scaler,
        strutStyle: _GcwCodeEditorState._strut(style),
      )..layout();
      number.paint(canvas, Offset(size.width - number.width, top));
    }
  }

  @override
  bool shouldRepaint(_LineNumbers old) =>
      old.style != style || old.scaler != scaler || !_same(old.tops, tops);

  static bool _same(List<double> a, List<double> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }
}

/// Quelltext nur zum Lesen, auch mit vielen tausend Zeilen: Es entstehen nur
/// die sichtbaren. Füllt seinen Platz und rollt selbst.
class GcwCodeView extends StatelessWidget {
  const GcwCodeView({
    super.key,
    required this.lines,
    required this.lineCount,
    required this.language,
  });

  /// Zeilen mit ihrer Nummer, die bei 1 beginnt.
  final List<(int, String)> lines;

  /// Zeilen des ganzen Texts, für die Breite der Nummern.
  final int lineCount;
  final GcwCodeLanguage language;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final style = monoStyle(context);
    final numberStyle = style.copyWith(color: colors.onSurfaceVariant);
    final numberWidth = (TextPainter(
      text: TextSpan(text: '0' * '$lineCount'.length, style: numberStyle),
      textDirection: TextDirection.ltr,
      textScaler: MediaQuery.textScalerOf(context),
    )..layout()).width.ceilToDouble();
    return SelectionArea(
      child: ListView.builder(
        padding: const EdgeInsets.all(GcwMetrics.space8),
        itemCount: lines.length,
        itemBuilder: (context, i) {
          final (number, text) = lines[i];
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SelectionContainer.disabled(
                child: ExcludeSemantics(
                  child: SizedBox(
                    width: numberWidth,
                    child: Text(
                      '$number',
                      textAlign: TextAlign.end,
                      style: numberStyle,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: GcwMetrics.space12),
              Expanded(
                child: Text.rich(
                  TextSpan(children: language._spans(text, colors)),
                  style: style,
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
