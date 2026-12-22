import 'package:gc_wizard/application/theme/theme.dart';
import 'package:gc_wizard/common_widgets/gcw_textselectioncontrols.dart';
import 'package:material_ui/material_ui.dart';

class GCWText extends StatefulWidget {
  final String text;
  final Alignment align;
  final TextAlign? textAlign;
  final TextStyle? style;
  final bool? suppressTopSpace;
  final bool? suppressBottomSpace;

  const GCWText({
    super.key,
    this.text = '',
    this.align = Alignment.centerLeft,
    this.textAlign,
    this.style,
    this.suppressTopSpace = false,
    this.suppressBottomSpace = false,
  });

  @override
  _GCWTextState createState() => _GCWTextState();
}

class _GCWTextState extends State<GCWText> {
  @override
  Widget build(BuildContext context) {
    return Container(
        margin: EdgeInsets.only(
            top: (widget.suppressTopSpace ?? false
                ? 0.0
                : 2 * DEFAULT_DESCRIPTION_MARGIN),
            bottom: (widget.suppressBottomSpace ?? false
                ? 0.0
                : DEFAULT_DESCRIPTION_MARGIN)),
        child: Align(
            alignment: widget.align,
            child: SelectableText(
              widget.text,
              textAlign: widget.textAlign,
              style: widget.style ?? gcwTextStyle(),
              selectionControls: GCWTextSelectionControls(),
            )
        )
    );
  }
}
