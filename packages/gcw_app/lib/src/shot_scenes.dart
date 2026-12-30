/// DOKU-HILFE, kein Produktcode: Szenen für die Handbuch-Bilder.
///
/// Nur aktiv mit `--dart-define=SHOT_SCENES=true` (Standard `false`: der
/// Compiler entfernt den Code aus normalen Builds, Release unverändert).
/// Die Szene kommt aus der Adresse (`?shot=<name>`), z. B.
/// `/tool/numbersequence_range/primes?shot=run_stale`. Sie bedient die App wie
/// ein Mensch (Tippen, Langdruck, Text) und meldet am Ende `SHOT_READY` in
/// der Browser-Konsole; `handbuch/tool/shots.py` nimmt dann das Bild auf.
library;

import 'package:flutter/gestures.dart';
import 'package:flutter/scheduler.dart' show SchedulerBinding;
import 'package:material_ui/material_ui.dart';

import 'app_scope.dart';

/// Schalter zur Build-Zeit; ohne ihn ist [runShotScene] toter Code.
const bool shotScenesEnabled = bool.fromEnvironment('SHOT_SCENES');

/// Startet die Szene aus `Uri.base` nach dem ersten Frame.
void scheduleShotScene() {
  if (!shotScenesEnabled) return;
  final name = Uri.base.queryParameters['shot'];
  if (name == null) return;
  WidgetsBinding.instance.addPostFrameCallback((_) async {
    try {
      await _scenes[name]!.call();
      await _settle();
      debugPrint('SHOT_READY');
    } on Object catch (e) {
      debugPrint('SHOT_FAIL $name: $e');
    }
  });
}

final Map<String, Future<void> Function()> _scenes = {
  'start': () => _waitKey('search'),
  'start_de': () async {
    await _waitKey('search');
    _scope().onLocaleChanged('de');
  },
  'longpress_sheet': () async {
    await _longPress(await _waitKey('tool.rotation_rot13'));
    await _waitKey('tool.menu.new_tab');
  },
  'resume_pill': () async {
    await _newTabCompact('rotation_rot13', {'input': 'Hello World'});
    await _tap(await _waitType<BackButton>());
    await _show(await _waitKey('resume.rotation_rot13'));
  },
  'run_progress': () async {
    await _tap(await _waitKey('run'));
    await _waitKey('run.progress');
  },
  'run_stale': () async {
    await _tap(await _waitKey('run'));
    await _waitKey('result');
    _enter(await _waitKey('field:to'), '60');
    await _waitKey('run.stale');
  },
  'image_action': () async => _show(await _waitKey('open_tool.hex_dump')),
  'image_to_hexdump': () async {
    await _tap(await _waitKey('open_tool.hex_dump'));
    await _waitKey('field:file');
    await _waitGone('view.loading');
  },
  'open_in': () async => _show(await _waitKey('open_tool.rotation_rot13')),
  'child_back': () async {
    await _tap(await _waitKey('open_tool.rotation_rot13'));
    await _waitGone('open_tool.rotation_rot13');
    await _waitType<BackButton>();
  },
  'tabs_sheet': () async {
    await _newTabCompact('rotation_rot13', {'input': 'Hello World'});
    await _tap(await _waitType<BackButton>());
    await _newTabCompact('quadratic_equation', {'a': '1', 'b': '2', 'c': '-8'});
    await _tap(await _waitType<BackButton>());
    await _openTabsCompact();
  },
  'tabs_sheet_rot13': () async {
    await _newTabCompact('rotation_rot13', {'input': 'Hello World'});
    await _tap(await _waitType<BackButton>());
    await _newTabCompact('rotation_rot13', {'input': 'Geocaching'});
    await _tap(await _waitType<BackButton>());
    await _openTabsCompact();
  },
  'tab_copy': () async {
    await _newTabCompact('rotation_rot13', {'input': 'Hello World'});
    await _tap(await _waitKey('copy_tab'));
    await _tap(await _waitType<BackButton>());
    await _openTabsCompact();
  },
  'tabs_depth_wide': () async {
    await _newTabWide('alphabet_values', {'input': 'Hello World'});
    await _tap(await _waitKey('open_tool.rotation_rot13'));
    await _waitGone('open_tool.rotation_rot13');
    await _tap(await _waitKey('nav.tabs'));
    await _waitKey('tabs.sheet');
  },
  'start_wide_two_tabs': () async {
    await _newTabWide('rotation_rot13', {'input': 'Hello World'});
    await _tap(await _waitKey('nav.start'));
    await _newTabWide('quadratic_equation', {'a': '1', 'b': '2', 'c': '-8'});
    await _tap(await _waitKey('nav.start'));
    await _waitKey('search');
  },
  'tool_wide_two_rot13': () async {
    await _newTabWide('rotation_rot13', {'input': 'Hello World'});
    await _tap(await _waitKey('nav.start'));
    await _newTabWide('rotation_rot13', {'input': 'Geocaching'});
  },
  'tools_destination': () async {
    await _waitKey('search');
    await _tap(_all<NavigationDestination>()[1]);
  },
  'share_dialog': () async {
    await _waitKey('field:input');
    await _tap(await _waitKey('share'));
    await _waitKey('share.qr');
  },
};

// --- Bausteine -------------------------------------------------------------

Future<void> _newTabCompact(String id, Map<String, String> values) async {
  await _longPress(await _waitKey('tool.$id'));
  await _tap(await _waitKey('tool.menu.new_tab'));
  await _fill(values);
}

Future<void> _newTabWide(String id, Map<String, String> values) async {
  final row = await _waitKey('tool.menu.$id');
  await _tap(
    _find(
      (e) => e.widget.key == const ValueKey('tool.menu.new_tab'),
      root: row,
    )!,
  );
  await _fill(values);
}

Future<void> _openTabsCompact() async {
  await _waitKey('search');
  await _tap(_all<NavigationDestination>()[3]);
  await _waitKey('tabs.sheet');
}

Future<void> _fill(Map<String, String> values) async {
  for (final MapEntry(:key, :value) in values.entries) {
    _enter(await _waitKey('field:$key'), value);
  }
  await _settle();
}

AppScope _scope() => _find((e) => e.widget is AppScope)!.widget as AppScope;

Element? _find(bool Function(Element) test, {Element? root}) {
  Element? hit;
  void visit(Element e) {
    if (hit != null) return;
    // Verdeckte Tabs (IndexedStack → Offstage) überspringen.
    if (e.widget case Offstage(offstage: true)) return;
    if (test(e)) {
      hit = e;
      return;
    }
    e.visitChildElements(visit);
  }

  (root ?? WidgetsBinding.instance.rootElement)?.visitChildElements(visit);
  return hit;
}

List<Element> _all<T extends Widget>() {
  final out = <Element>[];
  void visit(Element e) {
    if (e.widget case Offstage(offstage: true)) return;
    if (e.widget is T) out.add(e);
    e.visitChildElements(visit);
  }

  WidgetsBinding.instance.rootElement?.visitChildElements(visit);
  return out;
}

/// Wartet per Abfrage (Polling, höchstens 20 s) auf ein Element.
Future<Element> _waitFor(bool Function(Element) test, String what) async {
  for (var i = 0; i < 400; i++) {
    final hit = _find(test);
    if (hit != null && hit.renderObject?.attached == true) return hit;
    await Future<void>.delayed(const Duration(milliseconds: 50));
  }
  throw StateError('nicht gefunden: $what');
}

Future<Element> _waitKey(String key) =>
    _waitFor((e) => e.widget.key == ValueKey(key), key);

Future<Element> _waitType<T extends Widget>() =>
    _waitFor((e) => e.widget is T, '$T');

Future<void> _waitGone(String key) async {
  for (var i = 0; i < 400; i++) {
    if (_find((e) => e.widget.key == ValueKey(key)) == null) return;
    await Future<void>.delayed(const Duration(milliseconds: 50));
  }
}

/// Bis keine Frames mehr anstehen (höchstens 120, z. B. bei Fortschritt).
Future<void> _settle() async {
  for (var i = 0; i < 120; i++) {
    await WidgetsBinding.instance.endOfFrame;
    if (!SchedulerBinding.instance.hasScheduledFrame) return;
  }
}

Future<void> _show(Element e) async {
  await Scrollable.ensureVisible(e, alignment: 0.5);
  await _settle();
}

Future<Offset> _center(Element e) async {
  await _show(e);
  final box = e.renderObject! as RenderBox;
  return box.localToGlobal(box.size.center(Offset.zero));
}

int _pointer = 100;

Future<void> _tap(Element e) async {
  final at = await _center(e);
  final p = _pointer++;
  final binding = GestureBinding.instance;
  binding.handlePointerEvent(
    PointerDownEvent(pointer: p, position: at, kind: PointerDeviceKind.touch),
  );
  binding.handlePointerEvent(
    PointerUpEvent(pointer: p, position: at, kind: PointerDeviceKind.touch),
  );
  await _settle();
}

Future<void> _longPress(Element e) async {
  final at = await _center(e);
  final p = _pointer++;
  final binding = GestureBinding.instance;
  binding.handlePointerEvent(
    PointerDownEvent(pointer: p, position: at, kind: PointerDeviceKind.touch),
  );
  // Technisch nötig: Die Langdruck-Erkennung braucht 500 ms (kLongPressTimeout).
  await Future<void>.delayed(
    kLongPressTimeout + const Duration(milliseconds: 100),
  );
  binding.handlePointerEvent(
    PointerUpEvent(pointer: p, position: at, kind: PointerDeviceKind.touch),
  );
  await _settle();
}

void _enter(Element field, String text) {
  final input =
      _find((e) => e.widget is EditableText, root: field) ??
      (field.widget is EditableText ? field : null);
  (input!.widget as EditableText).controller.text = text;
}
