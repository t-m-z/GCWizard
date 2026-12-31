/// Plakette, Name, Beschreibung und Beispiel eines Tools oder einer Gruppe.
/// Gemeinsam für das Info-Sheet und das Panel neben der Liste.
library;

import 'package:material_ui/material_ui.dart';

import 'tokens.dart';

class ToolSummary extends StatelessWidget {
  const ToolSummary({
    super.key,
    required this.title,
    required this.category,
    required this.description,
    this.example,
    this.star,
    this.badgeFirst = false,
  });

  final String title;
  final String category;
  final String description;
  final String? example;

  /// Knopf neben der Plakette, zum Beispiel der Stern.
  final Widget? star;

  /// Im Panel steht die Plakette über dem Namen (ui:APP-107), im Sheet
  /// darunter (ui:APP-131).
  final bool badgeFirst;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tokens = GcwTokens.of(context);
    BoxDecoration box(double radius) => BoxDecoration(
      color: tokens.fieldFill,
      border: Border.all(color: tokens.hairline),
      borderRadius: BorderRadius.circular(radius),
    );
    final name = Semantics(
      header: true,
      child: Text(title, style: theme.textTheme.titleLarge),
    );
    final badge = Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Flexible(
          child: Container(
            padding: const EdgeInsets.symmetric(
              horizontal: GcwMetrics.space12,
              vertical: GcwMetrics.space4,
            ),
            decoration: box(16),
            child: Text(category, style: theme.textTheme.bodySmall),
          ),
        ),
        ?star,
      ],
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: GcwMetrics.space12,
      children: [
        if (badgeFirst) ...[badge, name] else ...[name, badge],
        Text(description, style: TextStyle(color: tokens.textSecondary)),
        if (example case final example?)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(GcwMetrics.space12),
            decoration: box(10),
            child: SelectableText(example, style: monoStyle(context)),
          ),
      ],
    );
  }
}
