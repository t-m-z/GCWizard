/// `GcwSoundPlayer`: ein Ton mit Wiedergabe, Stopp, Schieber und Zeit. Er
/// beginnt nie von selbst; im Browser ginge das auch nicht.
library;

import 'package:flutter/foundation.dart';
import 'package:gcw_core/gcw_core.dart';
import 'package:material_ui/material_ui.dart';

import '../app_scope.dart';
import '../l10n.dart';
import '../sounds.dart';

class GcwSoundPlayer extends StatefulWidget {
  const GcwSoundPlayer(this.file, {super.key});

  final FileValue file;

  @override
  State<GcwSoundPlayer> createState() => _GcwSoundPlayerState();
}

class _GcwSoundPlayerState extends State<GcwSoundPlayer> {
  Sounds? _sounds;

  /// Stelle, solange der Finger auf dem Schieber liegt, in Millisekunden.
  double? _dragged;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sounds = AppScope.maybeOf(context)?.sounds;
  }

  @override
  void didUpdateWidget(GcwSoundPlayer old) {
    super.didUpdateWidget(old);
    final before = old.file.bytes, now = widget.file.bytes;
    if (!identical(before, now) && !listEquals(before, now)) _stopLater();
  }

  @override
  void dispose() {
    _stopLater();
    super.dispose();
  }

  /// Während des Aufbaus darf sich der Spieler nicht melden.
  void _stopLater() => Future.microtask(() => _sounds?.stop(this));

  @override
  Widget build(BuildContext context) {
    final sounds = _sounds;
    if (sounds == null) return const SizedBox.shrink();
    return ListenableBuilder(
      listenable: sounds,
      builder: (context, _) => _controls(context, sounds),
    );
  }

  Widget _controls(BuildContext context, Sounds sounds) {
    final locale = AppScope.of(context).locale;
    final theme = Theme.of(context);
    final phase = sounds.phaseOf(this);
    final playing = phase == SoundPhase.playing;
    final position = sounds.positionOf(this);
    final length = sounds.lengthOf(this);
    final end = (length ?? Duration.zero).inMilliseconds.toDouble();
    final value = (_dragged ?? position.inMilliseconds.toDouble()).clamp(
      0.0,
      end,
    );
    final shown = Duration(milliseconds: value.round());
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            IconButton(
              key: const ValueKey('sound.play'),
              tooltip: tr(locale, playing ? 'sound.pause' : 'sound.play'),
              icon: Icon(playing ? Icons.pause : Icons.play_arrow),
              onPressed: phase == SoundPhase.loading
                  ? null
                  : () => playing
                        ? sounds.pause(this)
                        : sounds.play(this, widget.file),
            ),
            IconButton(
              key: const ValueKey('sound.stop'),
              tooltip: tr(locale, 'sound.stop'),
              icon: const Icon(Icons.stop),
              onPressed: switch (phase) {
                SoundPhase.stopped || SoundPhase.failed => null,
                _ => () => sounds.stop(this),
              },
            ),
            Expanded(
              child: Slider(
                key: const ValueKey('sound.position'),
                value: value,
                max: end > 0 ? end : 1,
                semanticFormatterCallback: (value) =>
                    _time(Duration(milliseconds: value.round())),
                onChanged: end > 0
                    ? (value) => setState(() => _dragged = value)
                    : null,
                onChangeEnd: (value) {
                  setState(() => _dragged = null);
                  sounds.seek(this, Duration(milliseconds: value.round()));
                },
              ),
            ),
            Text(
              '${_time(shown)} / ${length == null ? '–:––' : _time(length)}',
              style: theme.textTheme.bodySmall,
            ),
          ],
        ),
        if (phase == SoundPhase.failed)
          Text(
            tr(locale, 'sound.failed'),
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.error,
            ),
          ),
      ],
    );
  }

  static String _time(Duration time) =>
      '${time.inMinutes}:${'${time.inSeconds % 60}'.padLeft(2, '0')}';
}
