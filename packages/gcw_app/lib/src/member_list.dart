/// Mitgliederauswahl einer Familie (TL-39, EXT-033).
///
/// Die Seite entscheidet nur, *ob* eine Familie geöffnet ist; die Liste selbst
/// ist ein eigenes Widget – mit einem Eintrag je Mitglied, ohne Sonderfälle.
library;

import 'package:material_ui/material_ui.dart';
import 'package:gcw_core/gcw_core.dart';

import 'tokens.dart';

import 'l10n.dart';

class GcwMemberList extends StatelessWidget {
  const GcwMemberList({
    super.key,
    required this.locale,
    required this.members,
    required this.onSelect,
  });

  final String locale;
  final List<Choice> members;
  final void Function(String memberId) onSelect;

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      itemCount: members.length,
      separatorBuilder: (_, __) => const SizedBox(height: GcwMetrics.space8),
      itemBuilder: (context, index) {
        final member = members[index];
        final label = tr(locale, member.labelKey);
        return Card(
          child: ListTile(
            leading: CircleAvatar(child: Text('${index + 1}')),
            title: Text(label == member.labelKey ? member.id : label),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => onSelect(member.id),
          ),
        );
      },
    );
  }
}
