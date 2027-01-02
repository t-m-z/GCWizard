/// Mitgliederauswahl einer Familie (TL-39, EXT-033).
///
/// Die Seite entscheidet nur, *ob* eine Familie geöffnet ist; die Liste selbst
/// ist ein eigenes Widget – mit einem Eintrag je Mitglied, ohne Sonderfälle.
library;

import 'package:material_ui/material_ui.dart';
import 'package:gcw_core/gcw_core.dart';

import 'tokens.dart';

import 'l10n.dart';
import 'tool_list_texts.dart';

class GcwMemberList extends StatelessWidget {
  const GcwMemberList({
    super.key,
    required this.locale,
    required this.members,
    required this.onSelect,
    this.texts = const RowTexts(descriptionLines: 2),
  });

  final String locale;
  final List<Choice> members;
  final void Function(String memberId) onSelect;

  /// Beschreibung und Beispiel wie in den Toollisten (ui:APP-97).
  final RowTexts texts;

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      itemCount: members.length,
      separatorBuilder: (_, __) => const SizedBox(height: GcwMetrics.space8),
      itemBuilder: (context, index) {
        final member = members[index];
        final label = tr(locale, member.labelKey);
        final description = texts.descriptionLines > 0
            ? member.descriptionKey
            : null;
        final example = texts.example ? member.exampleKey : null;
        return Card(
          child: ListTile(
            leading: CircleAvatar(child: Text('${index + 1}')),
            title: Text(label == member.labelKey ? member.id : label),
            subtitle: description == null && example == null
                ? null
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (description != null)
                        Text(
                          tr(locale, description),
                          maxLines: texts.descriptionLines,
                          overflow: TextOverflow.ellipsis,
                        ),
                      if (example != null)
                        Text(
                          tr(locale, example),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: monoStyle(context),
                        ),
                    ],
                  ),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => onSelect(member.id),
          ),
        );
      },
    );
  }
}
