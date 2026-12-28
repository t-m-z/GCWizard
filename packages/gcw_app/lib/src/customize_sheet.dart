/// Sheet „Startseite anpassen“ und der Profilwechsel (ui:APP-57–64).
library;

import 'package:flutter/semantics.dart' show CustomSemanticsAction;
import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:material_ui/material_ui.dart';

import 'app_scope.dart';
import 'home_layout.dart';
import 'l10n.dart';
import 'profile.dart';
import 'tokens.dart';

/// Wechselt das Profil. Das setzt die Startseite zurück; war sie angepasst,
/// fragt die App vorher (UIX-SCR-010).
Future<void> changeProfile(
  BuildContext context,
  ProfileStore store,
  Profile value,
) async {
  if (value == store.profile) return;
  if (store.homeCustomized) {
    final locale = AppScope.of(context).locale;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        key: const ValueKey('profile.confirm'),
        title: Text(tr(locale, 'profile.reset_title')),
        content: Text(tr(locale, 'profile.reset_hint')),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialog).pop(false),
            child: Text(tr(locale, 'cancel')),
          ),
          FilledButton(
            key: const ValueKey('profile.confirm.ok'),
            onPressed: () => Navigator.of(dialog).pop(true),
            child: Text(tr(locale, 'profile.reset_ok')),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
  }
  await store.setProfile(value);
}

/// Jede Änderung wirkt und speichert sofort; „Fertig“ schließt nur.
Future<void> showCustomizeSheet(BuildContext context, ProfileStore store) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) => CustomizeSheet(store: store),
    );

class CustomizeSheet extends StatelessWidget {
  const CustomizeSheet({super.key, required this.store});

  final ProfileStore store;

  @override
  Widget build(BuildContext context) {
    final locale = AppScope.of(context).locale;
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final layout = store.home;
        final last = layout.blocks.length - 1;
        void move(int from, int to) {
          if (to >= 0 && to <= last) store.setHome(layout.moved(from, to));
        }

        return SingleChildScrollView(
          key: const ValueKey('customize.sheet'),
          padding: const EdgeInsets.all(GcwMetrics.space16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: GcwMetrics.space12,
            children: [
              Semantics(
                header: true,
                child: Text(
                  tr(locale, 'customize.title'),
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
              Text(tr(locale, 'customize.hint')),
              ReorderableListView(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                buildDefaultDragHandles: false,
                onReorderItem: move,
                children: [
                  for (final (i, block) in layout.blocks.indexed)
                    Padding(
                      key: ValueKey('customize.${block.id.name}'),
                      padding: const EdgeInsets.only(bottom: GcwMetrics.space8),
                      child: _BlockCard(
                        block: block,
                        locale: locale,
                        handle: _Handle(
                          index: i,
                          locale: locale,
                          onUp: i == 0 ? null : () => move(i, i - 1),
                          onDown: i == last ? null : () => move(i, i + 1),
                        ),
                        onMode: (mode) =>
                            store.setHome(layout.withMode(block.id, mode)),
                      ),
                    ),
                ],
              ),
              Text(tr(locale, 'customize.length')),
              SegmentedButton<int>(
                key: const ValueKey('customize.length'),
                showSelectedIcon: false,
                segments: [
                  for (final n in HomeLayout.lengths)
                    ButtonSegment(value: n, label: Text(entryCount(locale, n))),
                ],
                selected: {layout.length},
                onSelectionChanged: (v) =>
                    store.setHome(layout.withLength(v.first)),
              ),
              FilledButton(
                key: const ValueKey('customize.done'),
                onPressed: () => Navigator.of(context).pop(),
                child: Text(tr(locale, 'customize.done')),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _BlockCard extends StatelessWidget {
  const _BlockCard({
    required this.block,
    required this.locale,
    required this.handle,
    required this.onMode,
  });

  final HomeBlock block;
  final String locale;
  final Widget handle;
  final void Function(BlockMode mode) onMode;

  @override
  Widget build(BuildContext context) => Card(
    margin: EdgeInsets.zero,
    child: Padding(
      padding: const EdgeInsets.all(GcwMetrics.space8),
      child: Row(
        children: [
          handle,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: GcwMetrics.space8,
              children: [
                Text(
                  tr(locale, 'block.${block.id.name}'),
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                SegmentedButton<BlockMode>(
                  showSelectedIcon: false,
                  segments: [
                    for (final mode in BlockMode.values)
                      ButtonSegment(
                        value: mode,
                        label: Text(tr(locale, 'block_mode.${mode.name}')),
                      ),
                  ],
                  selected: {block.mode},
                  onSelectionChanged: (v) => onMode(v.first),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

/// Ziehgriff: mit Finger oder Maus ziehen, mit der Tastatur Pfeil hoch/runter,
/// mit dem Screenreader „Nach oben“/„Nach unten“ (ui:APP-61).
class _Handle extends StatelessWidget {
  const _Handle({
    required this.index,
    required this.locale,
    required this.onUp,
    required this.onDown,
  });

  final int index;
  final String locale;

  /// `null` am Rand der Liste.
  final VoidCallback? onUp;
  final VoidCallback? onDown;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    label: tr(locale, 'customize.handle'),
    customSemanticsActions: {
      if (onUp case final up?)
        CustomSemanticsAction(label: tr(locale, 'customize.up')): up,
      if (onDown case final down?)
        CustomSemanticsAction(label: tr(locale, 'customize.down')): down,
    },
    child: CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.arrowUp): () => onUp?.call(),
        const SingleActivator(LogicalKeyboardKey.arrowDown): () =>
            onDown?.call(),
      },
      child: ReorderableDragStartListener(
        index: index,
        child: Focus(
          child: Builder(
            builder: (context) => Container(
              width: GcwMetrics.minTap,
              height: GcwMetrics.minTap,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(GcwMetrics.fieldRadius),
                border: Focus.of(context).hasFocus
                    ? Border.all(
                        color: GcwTokens.of(context).accentText,
                        width: GcwMetrics.focusWidth,
                      )
                    : null,
              ),
              child: const Icon(Icons.drag_handle),
            ),
          ),
        ),
      ),
    ),
  );
}
