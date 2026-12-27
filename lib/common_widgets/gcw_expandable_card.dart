import 'package:gc_wizard/application/theme/theme.dart';
import 'package:gc_wizard/application/theme/theme_colors.dart';
import 'package:gc_wizard/application/tools/widget/gcw_toolcard.dart';
import 'package:material_ui/material_ui.dart';

const _EXPAND_DURATION = Duration(milliseconds: 200);

/// Card with a title, its content is shown or hidden by tapping the title
class GCWExpandableCard extends StatefulWidget {
  final String title;
  final bool expanded;
  final Widget child;

  const GCWExpandableCard({super.key, required this.title, this.expanded = false, required this.child});

  @override
  _GCWExpandableCardState createState() => _GCWExpandableCardState();
}

class _GCWExpandableCardState extends State<GCWExpandableCard> {
  late bool _isExpanded = widget.expanded;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: AnimatedSize(
        duration: _EXPAND_DURATION,
        alignment: Alignment.topCenter,
        child: GCWToolCard(
          rows: [
            _buildTitle(),
            if (_isExpanded)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                child: widget.child,
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildTitle() {
    return Semantics(
      expanded: _isExpanded,
      child: InkWell(
        onTap: () {
          setState(() {
            _isExpanded = !_isExpanded;
          });
        },
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Expanded(child: Text(widget.title, style: gcwBoldTextStyle())),
              AnimatedRotation(
                turns: _isExpanded ? 0.5 : 0,
                duration: _EXPAND_DURATION,
                child: Icon(Icons.expand_more, color: themeColors().listSubtitle()),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
