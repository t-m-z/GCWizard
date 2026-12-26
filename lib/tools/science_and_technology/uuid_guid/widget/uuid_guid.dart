import 'package:flutter/services.dart';
import 'package:gc_wizard/application/i18n/logic/app_localizations.dart';
import 'package:gc_wizard/common_widgets/buttons/gcw_submit_button.dart';
import 'package:gc_wizard/common_widgets/dropdowns/gcw_dropdown.dart';
import 'package:gc_wizard/common_widgets/gcw_datetime_picker.dart';
import 'package:gc_wizard/common_widgets/outputs/gcw_columned_multiline_output.dart';
import 'package:gc_wizard/common_widgets/outputs/gcw_default_output.dart';
import 'package:gc_wizard/common_widgets/switches/gcw_twooptions_switch.dart';
import 'package:gc_wizard/common_widgets/textfields/gcw_textfield.dart';
import 'package:gc_wizard/tools/science_and_technology/uuid_guid/logic/uuid_guid.dart';
import 'package:material_ui/material_ui.dart';

const _ENCODE_INTEGER = 0;
const _NAMESPACE_CUSTOM = '';

class UUIDGUID extends StatefulWidget {
  const UUIDGUID({super.key});

  @override
  _UUIDGUIDState createState() => _UUIDGUIDState();
}

class _UUIDGUIDState extends State<UUIDGUID> {
  late TextEditingController _decodeController;
  late TextEditingController _integerController;
  late TextEditingController _clockSequenceController;
  late TextEditingController _nodeController;
  late TextEditingController _localIdController;
  late TextEditingController _namespaceController;
  late TextEditingController _nameController;
  late TextEditingController _customDataController;

  var _currentMode = GCWSwitchPosition.right;

  String _currentDecodeInput = '';

  int _currentVersion = 4;
  String _currentInteger = '';
  late DateTime _initialDateTime;
  late DateTime _currentDateTime;
  String _currentClockSequence = '';
  String _currentNode = '';
  int _currentDomain = 0;
  String _currentLocalId = '';
  String _currentNamespace = UUID_GUID_NAMESPACES.values.first;
  String _currentCustomNamespace = '';
  String _currentName = '';
  String _currentCustomData = '';

  // Kept in state: random parts must only change on submit, not on every rebuild
  Widget _outputEncode = const GCWDefaultOutput();

  @override
  void initState() {
    super.initState();

    _decodeController = TextEditingController(text: _currentDecodeInput);
    _integerController = TextEditingController(text: _currentInteger);
    _clockSequenceController = TextEditingController(text: _currentClockSequence);
    _nodeController = TextEditingController(text: _currentNode);
    _localIdController = TextEditingController(text: _currentLocalId);
    _namespaceController = TextEditingController(text: _currentCustomNamespace);
    _nameController = TextEditingController(text: _currentName);
    _customDataController = TextEditingController(text: _currentCustomData);

    _resetDateTime();
  }

  @override
  void dispose() {
    _decodeController.dispose();
    _integerController.dispose();
    _clockSequenceController.dispose();
    _nodeController.dispose();
    _localIdController.dispose();
    _namespaceController.dispose();
    _nameController.dispose();
    _customDataController.dispose();

    super.dispose();
  }

  void _resetDateTime() {
    _initialDateTime = DateTime.now();
    _currentDateTime = _initialDateTime.toUtc();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        GCWTwoOptionsSwitch(
          value: _currentMode,
          onChanged: (value) {
            setState(() {
              _currentMode = value;
              _resetDateTime(); // the date picker is rebuilt, too
            });
          },
        ),
        _currentMode == GCWSwitchPosition.left ? _buildEncode(context) : _buildDecode(context),
      ],
    );
  }

  Widget _buildDecode(BuildContext context) {
    return Column(
      children: [
        GCWTextField(
          controller: _decodeController,
          hintText: 'xxxxxxxx-xxxx-xxxx-xxxx-xxxxxxxxxxxx',
          onChanged: (text) {
            setState(() {
              _currentDecodeInput = text;
            });
          },
        ),
        _buildDecodeOutput(context),
      ],
    );
  }

  Widget _buildEncode(BuildContext context) {
    return Column(
      children: [
        GCWDropDown<int>(
          title: i18n(context, 'common_version'),
          value: _currentVersion,
          items: [
            for (var version = 1; version <= 8; version++)
              GCWDropDownMenuItem(value: version, child: _versionText(context, version)),
            GCWDropDownMenuItem(value: _ENCODE_INTEGER, child: i18n(context, 'uuid_guid_frominteger')),
          ],
          onChanged: (value) {
            setState(() {
              _currentVersion = value;
              _outputEncode = const GCWDefaultOutput();
              _resetDateTime();
            });
          },
        ),
        ..._buildEncodeFields(context),
        GCWSubmitButton(onPressed: () {
          setState(() {
            _outputEncode = _buildEncodeOutput(context);
          });
        }),
        _outputEncode,
      ],
    );
  }

  List<Widget> _buildEncodeFields(BuildContext context) {
    switch (_currentVersion) {
      case 1:
      case 6:
        return [_buildDateTimePicker(), _buildClockSequence(context), _buildNode(context)];
      case 2:
        return [
          _buildDomain(context),
          _buildLocalId(context),
          _buildDateTimePicker(),
          _buildClockSequence(context),
          _buildNode(context),
        ];
      case 3:
      case 5:
        return _buildNamespaceAndName(context);
      case 7:
        return [_buildDateTimePicker()];
      case 8:
        return [_buildCustomData(context)];
      case _ENCODE_INTEGER:
        return [_buildInteger(context)];
      default:
        return [];
    }
  }

  Widget _buildDateTimePicker() {
    return GCWDateTimePicker(
      key: ValueKey(_initialDateTime),
      config: const {DateTimePickerConfig.DATE, DateTimePickerConfig.TIME, DateTimePickerConfig.TIMEZONES},
      duration: Duration(
        hours: _initialDateTime.hour,
        minutes: _initialDateTime.minute,
        seconds: _initialDateTime.second,
        milliseconds: _initialDateTime.millisecond,
      ),
      onChanged: (value) {
        setState(() {
          _currentDateTime = value.dateTimeUtc;
        });
      },
    );
  }

  Widget _buildClockSequence(BuildContext context) {
    var max = _currentVersion == 2 ? UUID_GUID_MAX_CLOCKSEQUENCE_V2 : UUID_GUID_MAX_CLOCKSEQUENCE;

    return GCWTextField(
      title: i18n(context, 'uuid_guid_clocksequence'),
      controller: _clockSequenceController,
      hintText: '0 - $max (' + i18n(context, 'uuid_guid_emptyrandom') + ')',
      keyboardType: TextInputType.number,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      onChanged: (text) {
        setState(() {
          _currentClockSequence = text;
        });
      },
    );
  }

  Widget _buildNode(BuildContext context) {
    return GCWTextField(
      title: i18n(context, 'uuid_guid_node'),
      controller: _nodeController,
      hintText: '00:00:00:00:00:00 (' + i18n(context, 'uuid_guid_emptyrandom') + ')',
      inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9A-Fa-f:. -]'))],
      onChanged: (text) {
        setState(() {
          _currentNode = text;
        });
      },
    );
  }

  Widget _buildDomain(BuildContext context) {
    return GCWDropDown<int>(
      title: i18n(context, 'uuid_guid_domain'),
      value: _currentDomain,
      items: UUID_GUID_DOMAINS.entries.map((domain) {
        return GCWDropDownMenuItem(value: domain.key, child: i18n(context, domain.value));
      }).toList(),
      onChanged: (value) {
        setState(() {
          _currentDomain = value;
        });
      },
    );
  }

  Widget _buildLocalId(BuildContext context) {
    return GCWTextField(
      title: i18n(context, 'uuid_guid_localid'),
      controller: _localIdController,
      hintText: '0 - 4294967295',
      keyboardType: TextInputType.number,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      onChanged: (text) {
        setState(() {
          _currentLocalId = text;
        });
      },
    );
  }

  List<Widget> _buildNamespaceAndName(BuildContext context) {
    return [
      GCWDropDown<String>(
        title: i18n(context, 'uuid_guid_namespace'),
        value: _currentNamespace,
        items: [
          ...UUID_GUID_NAMESPACES.entries.map((namespace) {
            return GCWDropDownMenuItem(value: namespace.value, child: namespace.key);
          }),
          GCWDropDownMenuItem(value: _NAMESPACE_CUSTOM, child: i18n(context, 'common_custom')),
        ],
        onChanged: (value) {
          setState(() {
            _currentNamespace = value;
          });
        },
      ),
      if (_currentNamespace == _NAMESPACE_CUSTOM)
        GCWTextField(
          title: 'UUID',
          controller: _namespaceController,
          hintText: 'xxxxxxxx-xxxx-xxxx-xxxx-xxxxxxxxxxxx',
          onChanged: (text) {
            setState(() {
              _currentCustomNamespace = text;
            });
          },
        ),
      GCWTextField(
        title: i18n(context, 'common_name'),
        controller: _nameController,
        onChanged: (text) {
          setState(() {
            _currentName = text;
          });
        },
      ),
    ];
  }

  Widget _buildCustomData(BuildContext context) {
    return GCWTextField(
      title: i18n(context, 'uuid_guid_customdata'),
      controller: _customDataController,
      hintText: 'Hex (' + i18n(context, 'uuid_guid_emptyrandom') + ')',
      inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9A-Fa-f -]'))],
      onChanged: (text) {
        setState(() {
          _currentCustomData = text;
        });
      },
    );
  }

  Widget _buildInteger(BuildContext context) {
    return GCWTextField(
      title: i18n(context, 'uuid_guid_integer'),
      controller: _integerController,
      keyboardType: TextInputType.number,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      onChanged: (text) {
        setState(() {
          _currentInteger = text;
        });
      },
    );
  }

  /// null, if the text is empty; -1 (always out of range), if the number is too large
  int? _parseNumber(String text) {
    if (text.isEmpty) return null;
    return int.tryParse(text) ?? -1;
  }

  UUIDGUIDData _encode() {
    var clockSequence = _parseNumber(_currentClockSequence);
    var namespace = _currentNamespace == _NAMESPACE_CUSTOM ? _currentCustomNamespace : _currentNamespace;

    switch (_currentVersion) {
      case 1:
        return uuidGuidCreateV1(_currentDateTime, clockSequence: clockSequence, node: _currentNode);
      case 2:
        return uuidGuidCreateV2(_currentDateTime, _currentDomain, _parseNumber(_currentLocalId) ?? -1,
            clockSequence: clockSequence, node: _currentNode);
      case 3:
        return uuidGuidCreateV3(namespace, _currentName);
      case 5:
        return uuidGuidCreateV5(namespace, _currentName);
      case 6:
        return uuidGuidCreateV6(_currentDateTime, clockSequence: clockSequence, node: _currentNode);
      case 7:
        return uuidGuidCreateV7(_currentDateTime);
      case 8:
        return uuidGuidCreateV8(customData: _currentCustomData);
      case _ENCODE_INTEGER:
        return uuidGuidEncode(BigInt.tryParse(_currentInteger) ?? BigInt.from(-1));
      default:
        return uuidGuidCreateV4();
    }
  }

  Widget _buildEncodeOutput(BuildContext context) {
    UUIDGUIDData data;
    try {
      data = _encode();
    } on FormatException catch (e) {
      return GCWDefaultOutput(child: i18n(context, e.message));
    }

    return GCWDefaultOutput(
      child: GCWColumnedMultilineOutput(
        flexValues: const [1, 3],
        data: [
          ['UUID', data.uuid],
          ['GUID', data.guid],
          [i18n(context, 'uuid_guid_integer'), data.integer],
        ],
      ),
    );
  }

  Widget _buildDecodeOutput(BuildContext context) {
    if (_currentDecodeInput.trim().isEmpty) return const GCWDefaultOutput();

    var data = uuidGuidDecode(_currentDecodeInput);
    if (data == null) return GCWDefaultOutput(child: i18n(context, 'uuid_guid_error_invalid'));

    return GCWDefaultOutput(
      child: GCWColumnedMultilineOutput(
        flexValues: const [2, 3],
        data: [
          [i18n(context, 'uuid_guid_integer'), data.integer],
          ['UUID', data.uuid],
          ['GUID', data.guid],
          ['URN', data.urn],
          [i18n(context, 'uuid_guid_guidbytes'), data.guidBytes],
          [i18n(context, 'uuid_guid_variant'), _variantText(context, data)],
          if (data.version != null) [i18n(context, 'common_version'), _versionText(context, data.version!)],
          ..._versionFields(context, data),
        ],
      ),
    );
  }

  List<List<Object?>> _versionFields(BuildContext context, UUIDGUIDData data) {
    switch (data.version) {
      case 1:
      case 2:
      case 6:
        return [
          if (data.version == 2) ...[
            [i18n(context, 'uuid_guid_domain'), _domainText(context, data.localDomain!)],
            [i18n(context, 'uuid_guid_localid'), data.localId],
          ],
          [i18n(context, 'uuid_guid_timestamp'), data.gregorianTimestamp],
          [i18n(context, 'uuid_guid_datetime'), (data.version == 2 ? '≈ ' : '') + data.formattedDateTime!],
          [i18n(context, 'uuid_guid_clocksequence'), data.clockSequence],
          [i18n(context, 'uuid_guid_node'), data.node],
          [
            i18n(context, 'uuid_guid_nodetype'),
            i18n(context, data.isRandomNode ? 'uuid_guid_nodetype_random' : 'uuid_guid_nodetype_mac')
          ],
        ];
      case 3:
      case 5:
        return _dataBlocks(data, data.version == 3 ? 'md5' : 'sha1', const ['high', 'mid', 'low']);
      case 4:
        return _dataBlocks(data, 'random', const ['a', 'b', 'c']);
      case 7:
        return [
          [i18n(context, 'uuid_guid_timestamp'), data.unixTimestamp],
          [i18n(context, 'uuid_guid_datetime'), data.formattedDateTime],
          ['rand_a', data.dataB],
          ['rand_b', data.dataC],
        ];
      case 8:
        return _dataBlocks(data, 'custom', const ['a', 'b', 'c']);
      default:
        return [];
    }
  }

  // Field names according to RFC 9562
  List<List<Object?>> _dataBlocks(UUIDGUIDData data, String prefix, List<String> suffixes) {
    return [
      [prefix + '_' + suffixes[0], data.dataA],
      [prefix + '_' + suffixes[1], data.dataB],
      [prefix + '_' + suffixes[2], data.dataC],
    ];
  }

  String _versionText(BuildContext context, int version) {
    if (version < 1 || version > 8) return '$version (' + i18n(context, 'common_unknown') + ')';
    return '$version - ' + i18n(context, 'uuid_guid_version_$version');
  }

  String _domainText(BuildContext context, int domain) {
    var name = UUID_GUID_DOMAINS[domain];
    return name == null ? domain.toString() : '$domain - ' + i18n(context, name);
  }

  String _variantText(BuildContext context, UUIDGUIDData data) {
    if (data.isNil) return 'Nil UUID';
    if (data.isMax) return 'Max UUID';

    return switch (data.variant) {
      UUIDGUIDVariant.NCS => 'Apollo NCS',
      UUIDGUIDVariant.RFC9562 => 'RFC 9562 / RFC 4122',
      UUIDGUIDVariant.MICROSOFT => 'Microsoft COM',
      UUIDGUIDVariant.RESERVED => i18n(context, 'uuid_guid_variant_reserved'),
    };
  }
}
