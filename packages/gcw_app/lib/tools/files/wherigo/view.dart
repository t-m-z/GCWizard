/// View des Tools `wherigo` (`CustomBody`, ADR-0047/0051): Kopfdaten und die
/// Listen einer Cartridge. Jede Liste hat eine eigene Seite, weil manche
/// Cartridge mehr als tausend Meldungen hat.
library;

import 'dart:convert';

import 'package:gcw_core/gcw_core.dart';
import 'package:material_ui/material_ui.dart';

import '../../../src/tokens.dart';
import '../../../src/views/tool_view.dart';
import 'code_page.dart';
import 'reading.dart';
import 'section_page.dart';
import 'widgets.dart';

/// Einstieg für den Generator (BODY-012): liefert die View des Tools.
ToolViewBuilder createView() => const WherigoView();

final class WherigoView extends ToolViewBuilder {
  const WherigoView();

  @override
  Widget? buildOutput(
    BuildContext context,
    ToolOutput output,
    ToolViewController c,
  ) => output is CustomOutput && output.kind == 'wherigo'
      ? _Result(
          key: const ValueKey('view.wherigo'),
          output: output,
          controller: c,
        )
      : null;
}

const _icons = {
  CartridgeSection.zones: Icons.location_on_outlined,
  CartridgeSection.characters: Icons.person_outline,
  CartridgeSection.items: Icons.inventory_2_outlined,
  CartridgeSection.tasks: Icons.task_alt,
  CartridgeSection.inputs: Icons.help_outline,
  CartridgeSection.messages: Icons.chat_bubble_outline,
  CartridgeSection.timers: Icons.timer_outlined,
  CartridgeSection.media: Icons.perm_media_outlined,
  CartridgeSection.variables: Icons.data_object,
  CartridgeSection.obfuscation: Icons.lock_outline,
};

class _Result extends StatefulWidget {
  const _Result({super.key, required this.output, required this.controller});

  final CustomOutput output;
  final ToolViewController controller;

  @override
  State<_Result> createState() => _ResultState();
}

class _ResultState extends State<_Result> {
  late CartridgeReading _reading = _read();

  CartridgeReading _read() => CartridgeReading(
    CartridgeContent.fromJson(widget.output.data),
    switch (widget.controller.values['file']) {
      final FileValue file => file,
      _ => null,
    },
    widget.controller,
  );

  @override
  void didUpdateWidget(_Result old) {
    super.didUpdateWidget(old);
    if (identical(old.output, widget.output) &&
        old.controller.locale == widget.controller.locale &&
        old.controller.coordinateFormat == widget.controller.coordinateFormat) {
      return;
    }
    _reading = _read()..technical.value = _reading.technical.value;
  }

  Future<void> _open(Widget page) => showDialog<void>(
    context: context,
    builder: (_) => Dialog.fullscreen(child: page),
  );

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: _reading.technical,
    builder: (context, _) => _build(context),
  );

  Widget _build(BuildContext context) {
    final reading = _reading;
    final content = reading.content;
    final technical = reading.technical.value;
    final map = cartridgeMap(content);
    final splash = _splash();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (content.problem case final problem?)
          Padding(
            padding: const EdgeInsets.only(bottom: GcwMetrics.space12),
            child: Text(
              reading.text(problem.split('.').last),
              key: const ValueKey('wherigo.problem'),
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ),
        if (splash != null) ...[
          CartridgePicture(reading, splash),
          const SizedBox(height: GcwMetrics.space12),
        ],
        for (final row in content.rows) CartridgeRowView(reading, row),
        if (content.start case final start?)
          CartridgePlace(reading, 'start_point', start),
        if (technical)
          for (final row in content.details) CartridgeRowView(reading, row),
        SwitchListTile(
          key: const ValueKey('wherigo.technical'),
          contentPadding: EdgeInsets.zero,
          title: Text(reading.text('technical')),
          value: technical,
          onChanged: (value) => reading.technical.value = value,
        ),
        for (final section in CartridgeSection.values)
          if (reading.entries(section) case final entries
              when entries.isNotEmpty && _shows(section))
            ListTile(
              key: ValueKey('wherigo.${section.name}'),
              contentPadding: EdgeInsets.zero,
              leading: Icon(_icons[section]),
              title: Text(reading.text(section.name)),
              trailing: Text(
                '${entries.length}',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              onTap: () => _open(SectionPage(reading, section)),
            ),
        if (content.lua.isNotEmpty)
          ListTile(
            key: const ValueKey('wherigo.lua'),
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.code),
            title: Text(reading.text('lua')),
            onTap: () => _open(CodePage(reading)),
          ),
        const SizedBox(height: GcwMetrics.space8),
        Wrap(
          spacing: GcwMetrics.space8,
          runSpacing: GcwMetrics.space8,
          children: [
            if (map != null)
              _button(
                'map',
                Icons.map_outlined,
                () => reading.controller.openTool(
                  OpenToolAction('coords_openmap', {'content': map}),
                ),
              ),
            ..._files(context),
          ],
        ),
        if (reading.bytes == null)
          Padding(
            padding: const EdgeInsets.only(top: GcwMetrics.space12),
            child: Text(
              reading.text('file_gone'),
              key: const ValueKey('wherigo.file_gone'),
            ),
          ),
      ],
    );
  }

  /// Die Verschleierung ist nur für Neugierige.
  bool _shows(CartridgeSection section) =>
      section != CartridgeSection.obfuscation || _reading.technical.value;

  /// Titelbild, sonst nichts.
  CartridgeEntry? _splash() {
    final number = _reading.content.details
        .where((row) => row.name == 'splash_screen')
        .firstOrNull;
    if (number == null) return null;
    return _reading
        .entries(CartridgeSection.media)
        .where((entry) => entry.details.contains(_number(number.value)))
        .firstOrNull;
  }

  static CartridgeRow _number(String value) => (name: 'number', value: value);

  List<Widget> _files(BuildContext context) {
    final reading = _reading;
    final bytes = reading.bytes;
    final code = bytes == null
        ? null
        : cartridgeBytecode(bytes, reading.content);
    return [
      if (reading.controller.saveFile != null) ...[
        if (bytes != null &&
            reading
                .entries(CartridgeSection.media)
                .any((entry) => (entry.object?.length ?? 0) > 0))
          _button(
            'all_media',
            Icons.folder_zip_outlined,
            () => reading.save(
              context,
              cartridgeMediaZip(bytes, reading.content),
            ),
          ),
        if (reading.content.lua.isNotEmpty)
          _button(
            'save_lua',
            Icons.save_outlined,
            () => reading.save(
              context,
              FileValue(
                'cartridge.lua',
                utf8.encode(reading.content.readableLua),
                mime: 'text/plain',
              ),
            ),
          ),
        if (reading.technical.value && code != null)
          _button(
            'save_bytecode',
            Icons.save_outlined,
            () => reading.save(context, code),
          ),
      ],
      if (reading.technical.value && code != null)
        _button(
          'open_hex',
          Icons.memory,
          () => reading.controller.openTool(
            OpenToolAction('hex_dump', {'file': code}),
          ),
        ),
    ];
  }

  Widget _button(String name, IconData icon, VoidCallback onPressed) =>
      OutlinedButton.icon(
        key: ValueKey('wherigo.$name'),
        onPressed: onPressed,
        icon: Icon(icon),
        label: Text(_reading.text(name)),
      );
}
