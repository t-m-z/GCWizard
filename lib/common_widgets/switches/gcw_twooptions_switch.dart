import 'package:material_ui/material_ui.dart';
import 'package:gc_wizard/application/i18n/logic/app_localizations.dart';
import 'package:gc_wizard/application/theme/theme.dart';
import 'package:gc_wizard/application/theme/theme_colors.dart';
import 'package:gc_wizard/common_widgets/gcw_text.dart';
import 'package:gc_wizard/common_widgets/switches/gcw_switch.dart';

enum GCWSwitchPosition { left, right }

enum GCWSwitchstyle { slider, button }

class GCWTwoOptionsSwitch extends StatefulWidget {
  final void Function(GCWSwitchPosition) onChanged;
  final String? title;
  final Object? leftValue;
  final Object? rightValue;
  final GCWSwitchPosition? value;
  final bool alternativeColor;
  final bool notitle;
  final GCWSwitchstyle style;
  final bool? suppressTopSpace;
  final bool? suppressBottomSpace;

  /// Removes the default margins of [GCWText] around the title and the labels of the slider
  final bool suppressTitleSpace;

  const GCWTwoOptionsSwitch({
    super.key,
    this.title,
    this.leftValue,
    this.rightValue,
    required this.value,
    required this.onChanged,
    this.alternativeColor = false,
    this.notitle = false,
    this.style = GCWSwitchstyle.slider,
    this.suppressTopSpace = false,
    this.suppressBottomSpace = false,
    this.suppressTitleSpace = false,
  });

  @override
  _GCWTwoOptionsSwitchState createState() => _GCWTwoOptionsSwitchState();
}

class _GCWTwoOptionsSwitchState extends State<GCWTwoOptionsSwitch> {
  late GCWSwitchPosition _currentValue;

  @override
  void initState() {
    super.initState();
    _currentValue = widget.value ?? GCWSwitchPosition.left;
  }

  @override
  void didUpdateWidget(covariant GCWTwoOptionsSwitch oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.value != null && widget.value != oldWidget.value) {
      _currentValue = widget.value!;
    }
  }

  void _setValue(GCWSwitchPosition value) {
    setState(() => _currentValue = value);
    widget.onChanged(value);
  }

  String get _titleText => (widget.title ?? i18n(context, 'common_mode')) + ':';

  String _defaultLabel(GCWSwitchPosition position) => i18n(context,
      position == GCWSwitchPosition.left ? 'common_encrypt' : 'common_decrypt');

  Object? _valueFor(GCWSwitchPosition position) =>
      position == GCWSwitchPosition.left ? widget.leftValue : widget.rightValue;

  @override
  Widget build(BuildContext context) {
    final colors = themeColors();

    var textStyle = gcwTextStyle();
    if (widget.alternativeColor) {
      textStyle = textStyle.copyWith(color: colors.dialogText());
    }

    // switch (widget.style) {
    //   case GCWSwitchstyle.slider:
    //     return _buildSlider(colors, textStyle);
    //     break;
    //   case GCWSwitchstyle.button:
    //     return _buildSegmentedButton(colors, textStyle);
    //     break;
    // }

    return Container(
        margin: EdgeInsets.only(
            top: (widget.suppressTopSpace ?? false
                ? 0.0
                : 2 * DEFAULT_DESCRIPTION_MARGIN),
            bottom: (widget.suppressBottomSpace ?? false
                ? 0.0
                : DEFAULT_DESCRIPTION_MARGIN)),
        child: (widget.style == GCWSwitchstyle.slider)
            ? _buildSlider(colors, textStyle)
            : _buildSegmentedButton(colors, textStyle));
  }

  // ---------------------------------------------------------------------------
  // Slider style (unchanged behaviour)
  // ---------------------------------------------------------------------------

  Widget _sliderLabel(GCWSwitchPosition position, TextStyle textStyle) {
    final value = _valueFor(position);
    if (value == null || value is String) {
      return GCWText(
        text: (value as String?) ?? _defaultLabel(position),
        align: Alignment.center,
        style: textStyle,
        suppressTopSpace: widget.suppressTitleSpace,
        suppressBottomSpace: widget.suppressTitleSpace,
      );
    }
    return value as Widget;
  }

  Widget _buildSlider(ThemeColors colors, TextStyle textStyle) {
    final thumb =
        widget.alternativeColor ? colors.switchThumb1() : colors.switchThumb2();
    final track =
        widget.alternativeColor ? colors.switchTrack1() : colors.switchTrack2();

    return Row(
      children: <Widget>[
        if (!widget.notitle)
          Expanded(
            flex: 1,
            child: GCWText(
              text: _titleText,
              style: textStyle,
              suppressTopSpace: widget.suppressTitleSpace,
              suppressBottomSpace: widget.suppressTitleSpace,
            ),
          ),
        Expanded(
          flex: 3,
          child: Row(
            children: <Widget>[
              Expanded(child: _sliderLabel(GCWSwitchPosition.left, textStyle)),
              GCWSwitch(
                value: _currentValue == GCWSwitchPosition.right,
                onChanged: (value) => _setValue(
                    value ? GCWSwitchPosition.right : GCWSwitchPosition.left),
                activeThumbColor: thumb,
                activeTrackColor: track,
                inactiveThumbColor: thumb,
                inactiveTrackColor: track,
              ),
              Expanded(child: _sliderLabel(GCWSwitchPosition.right, textStyle)),
            ],
          ),
        ),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // Button style -> Material 3 SegmentedButton
  // ---------------------------------------------------------------------------

  Widget _segmentLabel(GCWSwitchPosition position) {
    final value = _valueFor(position);
    if (value == null || value is String) {
      return Text(
        (value as String?) ?? _defaultLabel(position),
        overflow: TextOverflow.ellipsis,
        maxLines: 1,
      );
    }
    return value as Widget;
  }

  ButtonStyle _segmentedStyle(ThemeColors colors) {
    final selectedBackground = colors.checkBoxHoverColor();
    final background = colors.inputBackground();

    return SegmentedButton.styleFrom(
      backgroundColor: background,
      foregroundColor: colors.mainFont(),
      selectedBackgroundColor: selectedBackground,
      selectedForegroundColor: Colors.black,
      side: BorderSide(color: selectedBackground, width: 1),
      textStyle: TextStyle(fontSize: defaultFontSize()),
      padding: const EdgeInsets.symmetric(
          horizontal: DOUBLE_DEFAULT_MARGIN, vertical: DEFAULT_MARGIN),
      minimumSize: const Size.fromHeight(40), // M3 standard height
      shape: const StadiumBorder(), // fully rounded outer corners (M3)
    );
  }

  Widget _buildSegmentedButton(ThemeColors colors, TextStyle textStyle) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        if (!widget.notitle)
          GCWText(
            text: _titleText,
            style: textStyle,
            suppressTopSpace: widget.suppressTitleSpace,
            suppressBottomSpace: widget.suppressTitleSpace,
          ),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: DOUBLE_DEFAULT_MARGIN),
          child: SegmentedButton<GCWSwitchPosition>(
            segments: <ButtonSegment<GCWSwitchPosition>>[
              ButtonSegment<GCWSwitchPosition>(
                value: GCWSwitchPosition.left,
                label: _segmentLabel(GCWSwitchPosition.left),
              ),
              ButtonSegment<GCWSwitchPosition>(
                value: GCWSwitchPosition.right,
                label: _segmentLabel(GCWSwitchPosition.right),
              ),
            ],
            selected: <GCWSwitchPosition>{_currentValue},
            onSelectionChanged: (selection) => _setValue(selection.first),
            multiSelectionEnabled: false,
            emptySelectionAllowed: false,
            showSelectedIcon: true,
            selectedIcon: const Icon(Icons.check),
            expandedInsets:
                EdgeInsets.zero, // stretch to full width, equal-size segments
            style: _segmentedStyle(colors),
          ),
        ),
      ],
    );
  }
}

/*
import 'package:material_ui/material_ui.dart';
import 'package:gc_wizard/application/i18n/logic/app_localizations.dart';
import 'package:gc_wizard/application/theme/theme.dart';
import 'package:gc_wizard/application/theme/theme_colors.dart';
import 'package:gc_wizard/common_widgets/gcw_text.dart';
import 'package:gc_wizard/common_widgets/switches/gcw_switch.dart';

enum GCWSwitchPosition { left, right }
enum GCWSwitchstyle { slider, button }

class GCWTwoOptionsSwitch extends StatefulWidget {
  final void Function(GCWSwitchPosition) onChanged;
  final String? title;
  final Object? leftValue;
  final Object? rightValue;
  final GCWSwitchPosition? value;
  final bool alternativeColor;
  final bool notitle;
  final GCWSwitchstyle style;

  const GCWTwoOptionsSwitch(
      {super.key,
      this.title,
      this.leftValue,
      this.rightValue,
      required this.value,
      required this.onChanged,
      this.alternativeColor = false,
      this.notitle = false,
      this.style = GCWSwitchstyle.slider});

  @override
  _GCWTwoOptionsSwitchState createState() => _GCWTwoOptionsSwitchState();
}

class _GCWTwoOptionsSwitchState extends State<GCWTwoOptionsSwitch> {

  ButtonStyle _inActiveStyle() {
    return ElevatedButton.styleFrom(
      foregroundColor: Colors.white,
      backgroundColor: themeColors().inputBackground(),
      side: BorderSide(width: 2, color: themeColors().inputBackground()),
      textStyle: TextStyle(
        fontSize: defaultFontSize(),
      ),
    );
  }

  ButtonStyle _activeStyle() {
    return ElevatedButton.styleFrom(
      foregroundColor: Colors.black,
      backgroundColor: themeColors().checkBoxHoverColor(),
      side: BorderSide(width: 2, color: themeColors().checkBoxHoverColor()),
      shadowColor: Colors.blueAccent,
      elevation: DEFAULT_MARGIN,
      textStyle: TextStyle(
        fontSize: defaultFontSize(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    var _currentValue = widget.value ?? GCWSwitchPosition.left;
    ThemeColors colors = themeColors();

    var textStyle = gcwTextStyle();
    if (widget.alternativeColor) textStyle = textStyle.copyWith(color: colors.dialogText());

    switch (widget.style) {
      case GCWSwitchstyle.slider:
        return Row(
          children: <Widget>[
            widget.notitle
                ? Container()
                : Expanded(
                flex: 1,
                child: GCWText(
                  text: (widget.title ?? i18n(context, 'common_mode')) + ':',
                  style: textStyle,
                )),
            Expanded(
                flex: 3,
                child: Row(
                  children: <Widget>[
                    Expanded(
                        flex: 1,
                        child: (widget.leftValue == null || widget.leftValue is String)
                            ? GCWText(
                          text: widget.leftValue == null
                              ? i18n(context, 'common_encrypt')
                              : (widget.leftValue as String),
                          align: Alignment.center,
                          style: textStyle,
                        )
                            : widget.leftValue as Widget),
                    GCWSwitch(
                      value: _currentValue == GCWSwitchPosition.right,
                      onChanged: (value) {
                        setState(() {
                          _currentValue = value ? GCWSwitchPosition.right : GCWSwitchPosition.left;
                          widget.onChanged(_currentValue);
                        });
                      },
                      activeThumbColor: widget.alternativeColor ? colors.switchThumb1() : colors.switchThumb2(),
                      activeTrackColor: widget.alternativeColor ? colors.switchTrack1() : colors.switchTrack2(),
                      inactiveThumbColor: widget.alternativeColor ? colors.switchThumb1() : colors.switchThumb2(),
                      inactiveTrackColor: widget.alternativeColor ? colors.switchTrack1() : colors.switchTrack2(),
                    ),
                    Expanded(
                        flex: 1,
                        child: (widget.rightValue == null || widget.rightValue is String)
                            ? GCWText(
                          text: widget.rightValue == null
                              ? i18n(context, 'common_decrypt')
                              : (widget.rightValue as String),
                          align: Alignment.center,
                          style: textStyle,
                        )
                            : widget.rightValue as Widget),
                  ],
                ))
          ],
        );
      case GCWSwitchstyle.button:
        return Column(children: <Widget>[
          widget.notitle
              ? Container()
              : GCWText(
            text: (widget.title ?? i18n(context, 'common_mode')) + ':',
            style: textStyle,
          ),
          Container(
            padding: const EdgeInsets.symmetric(vertical: DOUBLE_DEFAULT_MARGIN),
            child: Row(
              children: <Widget>[
                Expanded(
                    flex: 3,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: <Widget>[
                        Expanded(
                            flex: 1,
                            child: (widget.leftValue == null || widget.leftValue is String)
                                ? ElevatedButton.icon(
                              label: widget.leftValue == null
                                  ? Text(i18n(context, 'common_encrypt'))
                                  : Text((widget.leftValue as String)),
                              icon: _currentValue == GCWSwitchPosition.left ? const Icon(Icons.check_circle_outline) : null,
                              style: _currentValue == GCWSwitchPosition.left ? _activeStyle() : _inActiveStyle(),
                              onPressed: () {
                                setState(() {
                                  _currentValue = GCWSwitchPosition.left;
                                  widget.onChanged(_currentValue);
                                });
                              },
                            )
                                : widget.leftValue as Widget),
                        Expanded(
                            flex: 1,
                            child: (widget.rightValue == null || widget.rightValue is String)
                                ? ElevatedButton.icon(
                              label: widget.rightValue == null
                                  ? Text(i18n(context, 'common_decrypt'))
                                  : Text(
                                (widget.rightValue as String),
                              ),
                              icon:
                              _currentValue == GCWSwitchPosition.right ? const Icon(Icons.check_circle_outline) : null,
                              style: _currentValue == GCWSwitchPosition.right ? _activeStyle() : _inActiveStyle(),
                              onPressed: () {
                                setState(() {
                                  _currentValue = GCWSwitchPosition.right;
                                  widget.onChanged(_currentValue);
                                });
                              },
                            )
                                : widget.rightValue as Widget),
                      ],
                    ))
              ],
            ),
          )
        ]);
    }

    return Row(
      children: <Widget>[
        widget.notitle
            ? Container()
            : Expanded(
                flex: 1,
                child: GCWText(
                  text: (widget.title ?? i18n(context, 'common_mode')) + ':',
                  style: textStyle,
                )),
        Expanded(
            flex: 3,
            child: Row(
              children: <Widget>[
                Expanded(
                    flex: 1,
                    child: (widget.leftValue == null || widget.leftValue is String)
                        ? GCWText(
                            text: widget.leftValue == null
                                ? i18n(context, 'common_encrypt')
                                : (widget.leftValue as String),
                            align: Alignment.center,
                            style: textStyle,
                          )
                        : widget.leftValue as Widget),
                GCWSwitch(
                  value: _currentValue == GCWSwitchPosition.right,
                  onChanged: (value) {
                    setState(() {
                      _currentValue = value ? GCWSwitchPosition.right : GCWSwitchPosition.left;
                      widget.onChanged(_currentValue);
                    });
                  },
                  activeThumbColor: widget.alternativeColor ? colors.switchThumb1() : colors.switchThumb2(),
                  activeTrackColor: widget.alternativeColor ? colors.switchTrack1() : colors.switchTrack2(),
                  inactiveThumbColor: widget.alternativeColor ? colors.switchThumb1() : colors.switchThumb2(),
                  inactiveTrackColor: widget.alternativeColor ? colors.switchTrack1() : colors.switchTrack2(),
                ),
                Expanded(
                    flex: 1,
                    child: (widget.rightValue == null || widget.rightValue is String)
                        ? GCWText(
                            text: widget.rightValue == null
                                ? i18n(context, 'common_decrypt')
                                : (widget.rightValue as String),
                            align: Alignment.center,
                            style: textStyle,
                          )
                        : widget.rightValue as Widget),
              ],
            ))
      ],
    );
  }
}
*/
