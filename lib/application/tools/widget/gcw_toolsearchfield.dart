import 'package:gc_wizard/application/theme/theme_colors.dart';
import 'package:gc_wizard/common_widgets/textfields/gcw_textfield.dart';
import 'package:material_ui/material_ui.dart';

/// Rounded search field above the tool lists
class GCWToolSearchField extends StatelessWidget {
  final TextEditingController controller;
  final String hintText;
  final void Function(String text) onChanged;

  const GCWToolSearchField({super.key, required this.controller, required this.hintText, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(24),
      borderSide: BorderSide(color: themeColors().startCardBorder()),
    );

    return Theme(
      data: theme.copyWith(
        inputDecorationTheme: theme.inputDecorationTheme.copyWith(enabledBorder: border, focusedBorder: border),
      ),
      child: GCWTextField(
        controller: controller,
        icon: Icon(Icons.search, color: themeColors().mainFont()),
        hintText: hintText,
        onChanged: onChanged,
      ),
    );
  }
}
