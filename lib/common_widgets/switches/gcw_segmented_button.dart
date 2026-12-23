import 'package:gc_wizard/application/theme/theme.dart';
import 'package:gc_wizard/application/theme/theme_colors.dart';
import 'package:gc_wizard/common_widgets/gcw_text.dart';
import 'package:material_ui/material_ui.dart';

/// Single choice between a few options
class GCWSegmentedButton<T> extends StatelessWidget {
  final String title;
  final Map<T, String> segments;
  final T value;
  final void Function(T) onChanged;
  final bool? suppressTopSpace;
  final bool? suppressBottomSpace;

  const GCWSegmentedButton({
    super.key,
    required this.title,
    required this.segments,
    required this.value,
    required this.onChanged,
    this.suppressTopSpace = false,
    this.suppressBottomSpace = false,
  });

  @override
  Widget build(BuildContext context) {
    final colors = themeColors();

    return Padding(
      padding: EdgeInsets.only(
          top: suppressTopSpace ?? false
          ? 0.0
          : 2 * DEFAULT_DESCRIPTION_MARGIN,
          bottom: suppressBottomSpace ?? false
              ? 0.0
              : DEFAULT_DESCRIPTION_MARGIN),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          GCWText(text: title + ':', suppressTopSpace: true, suppressBottomSpace: true),
          const SizedBox(height: 2 * DOUBLE_DEFAULT_MARGIN),
          SegmentedButton<T>(
            segments: segments.entries
                .map((segment) => ButtonSegment<T>(
                    value: segment.key,
                    label: FittedBox(fit: BoxFit.scaleDown, child: Text(segment.value, maxLines: 1))))
                .toList(),
            selected: <T>{value},
            onSelectionChanged: (selection) => onChanged(selection.first),
            showSelectedIcon: false,
            expandedInsets: EdgeInsets.zero,
            style: SegmentedButton.styleFrom(
              backgroundColor: colors.inputBackground(),
              foregroundColor: colors.mainFont(),
              selectedBackgroundColor: colors.checkBoxHoverColor(),
              selectedForegroundColor: Colors.black,
              side: BorderSide(color: colors.checkBoxHoverColor(), width: 1),
              textStyle: gcwTextStyle(),
              padding: const EdgeInsets.symmetric(horizontal: DOUBLE_DEFAULT_MARGIN, vertical: DEFAULT_MARGIN),
              minimumSize: const Size.fromHeight(40),
              shape: const StadiumBorder(),
            ),
          ),
        ],
      ),
    );
  }
}
