import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:code_text_field/code_text_field.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:gc_wizard/tools/symbol_tables/_common/logic/symbol_table_data.dart';
import 'package:gc_wizard/utils/data_type_utils/object_type_utils.dart';
import 'package:material_ui/material_ui.dart';
import 'package:gc_wizard/application/i18n/logic/app_localizations.dart';
import 'package:gc_wizard/application/theme/theme.dart';
import 'package:gc_wizard/application/theme/theme_colors.dart';
import 'package:gc_wizard/application/tools/widget/gcw_tool.dart';
import 'package:gc_wizard/common_widgets/async_executer/gcw_async_executer.dart';
import 'package:gc_wizard/common_widgets/async_executer/gcw_async_executer_parameters.dart';
import 'package:gc_wizard/common_widgets/buttons/gcw_iconbutton.dart';
import 'package:gc_wizard/common_widgets/clipboard/gcw_clipboard.dart';
import 'package:gc_wizard/common_widgets/dialogs/gcw_dialog.dart';
import 'package:gc_wizard/common_widgets/dialogs/gcw_exported_file_dialog.dart';
import 'package:gc_wizard/common_widgets/dividers/gcw_text_divider.dart';
import 'package:gc_wizard/common_widgets/gcw_expandable.dart';
import 'package:gc_wizard/common_widgets/gcw_openfile.dart';
import 'package:gc_wizard/common_widgets/gcw_snackbar.dart';
import 'package:gc_wizard/common_widgets/image_viewers/gcw_imageview.dart';
import 'package:gc_wizard/common_widgets/outputs/gcw_columned_multiline_output.dart';
import 'package:gc_wizard/common_widgets/outputs/gcw_default_output.dart';
import 'package:gc_wizard/common_widgets/outputs/gcw_output.dart';
import 'package:gc_wizard/common_widgets/outputs/gcw_output_text.dart';
import 'package:gc_wizard/common_widgets/textfields/gcw_code_textfield.dart';
import 'package:gc_wizard/common_widgets/textfields/gcw_textfield.dart';
import 'package:gc_wizard/tools/coords/_common/logic/default_coord_getter.dart';
import 'package:gc_wizard/tools/coords/_common/widget/gcw_coords.dart';
import 'package:gc_wizard/tools/coords/_common/widget/gcw_coords_export_dialog.dart';
import 'package:gc_wizard/tools/coords/map_view/widget/map_geometries.dart';
import 'package:gc_wizard/tools/coords/map_view/widget/gcw_mapview.dart';
import 'package:gc_wizard/tools/general_tools/gcwizardscript/logic/gcwizard_script.dart';
import 'package:gc_wizard/tools/general_tools/gcwizardscript/logic/gcwizard_script_map_export.dart';
import 'package:gc_wizard/tools/general_tools/gcwizardscript/widget/gcwizard_script_beeper.dart';
import 'package:gc_wizard/tools/general_tools/gcwizardscript/widget/gcwizard_script_help.dart';
import 'package:gc_wizard/utils/collection_utils.dart';
import 'package:gc_wizard/utils/file_utils/file_utils.dart';
import 'package:gc_wizard/utils/file_utils/gcw_file.dart';
import 'package:gc_wizard/utils/ui_dependent_utils/file_widget_utils.dart';
import 'package:http/http.dart' as http;

class GCWizardScript extends StatefulWidget {
  const GCWizardScript({super.key});

  @override
  GCWizardScriptState createState() => GCWizardScriptState();
}

class GCWizardScriptState extends State<GCWizardScript> {
  late TextEditingController _programController;
  late TextEditingController _outputController;

  String _currentProgram = '';
  String _currentInput = '';

  GCWizardScriptOutput _currentOutput = GCWizardScriptOutput.empty();
  final GCWizardScriptBeeper _beeper = GCWizardScriptBeeper();

  Uint8List _outGraphicData = Uint8List.fromList([]);
  bool _loadFile = false;

  bool _loadCoords = false;
  var _currentCoords = defaultBaseCoordinate;

  var _isClosingDialogShowing = false;

  // Output text widget: gets the focus (is scrolled into view) when a script starts
  final GlobalKey _outputTextKey = GlobalKey();

  bool _focusOutputPending = false;
  var _canClosePopReady = false;

  final String _ASSET_PATH =
      'lib/tools/general_tools/gcwizardscript/assets/cache_symbols.zip';

  List<Map<String, SymbolData>> _symbols = [];

  Future<ui.Image> _initializeImage(Uint8List bytes) async {
    return decodeImageFromList(bytes);
  }

  Future<void> _initalizeImages() async {
    // Read the Zip file from disk.
    ByteData bytes;
    try {
      bytes = await DefaultAssetBundle.of(context).load(_ASSET_PATH);
    } catch (e) {
      return; // asset missing: no symbols
    }
    // Decode the Zip file
    final archive = extractZipArchive(bytes.buffer.asUint8List());

    _symbols = [];
    for (var file in archive) {
      var key = file.name.split('.png')[0];

      var imagePath = (file.isFile && SymbolTableConstants.IMAGE_SUFFIXES.hasMatch(file.name)) ? file.name : null;
      if (imagePath == null) continue;

      var data = toUint8ListOrNull(file.content);
      if (data != null) {
        var standardImage = await _initializeImage(data);
        ui.Image? specialEncryptionImage;

        _symbols.add({
          key: SymbolData(
              path: imagePath,
              bytes: data,
              standardImage: standardImage,
              specialEncryptionImage: specialEncryptionImage)
        });
      }
    }

    if (mounted) setState(() {});
  }

  @override
  void initState() {
    super.initState();
    _programController = TextEditingController(text: _currentProgram);
    _outputController = TextEditingController(text: '');

    _programController = CodeController(
      text: _currentProgram,
      language: getLanguage(CodeHighlightingLanguage.BASIC),
      stringMap: _buildHiglightMap(),
    );
    // context lookups (DefaultAssetBundle.of) are not allowed during initState
    WidgetsBinding.instance.addPostFrameCallback((_) => _initalizeImages());
  }

  @override
  void dispose() {
    _programController.dispose();
    _outputController.dispose();
    _beeper.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // https://www.kindacode.com/article/flutter-ask-for-confirmation-when-back-button-pressed/
    // https://stackoverflow.com/questions/77500680/willpopscope-is-deprecated-after-flutter-3-12
    // https://api.flutter.dev/flutter/widgets/PopScope-class.html
    return PopScope(
      canPop: _canClosePopReady,
      onPopInvokedWithResult: (didPop, result) async {
        // show the confirm dialog
        if (didPop) {
          return;
        } else {
          if (_isClosingDialogShowing) return;
          _isClosingDialogShowing = true;

          if (!context.mounted) return;

          final bool? shouldExit = await showDialog<bool>(
              context: context,
              builder: (dialogContext) => AlertDialog(
                title: Text(i18n(context, 'gcwizard_script_exit_title')),
                titleTextStyle: const TextStyle(color: Colors.black, fontSize: 16.0, fontWeight: FontWeight.bold),
                content: Text(i18n(context, 'gcwizard_script_exit_message')),
                contentTextStyle: const TextStyle(color: Colors.black, fontSize: 16.0),
                backgroundColor: themeColors().dialog(),
                actions: [
                  TextButton(
                    onPressed: () {
                      Navigator.pop(dialogContext, true);
                    },
                    child: Text(i18n(context, 'common_yes'))),
                  ElevatedButton(
                    onPressed: () {
                      Navigator.pop(dialogContext, false);
                    },
                    child: Text(i18n(context, 'common_no')))
                ],
              ));

          _isClosingDialogShowing = false;

          if (shouldExit == true) {
            setState(() {
              _canClosePopReady = true;
            });

            Navigator.pop(context);
          }

          return;
        }
      },
      child: Column(
        children: <Widget>[
          GCWCodeTextField(
            lineNumbers: false,
            lineNumberStyle: const GCWCodeTextFieldLineNumberStyle(width: 48),
            controller: _programController,
            language: CodeHighlightingLanguage.BASIC,
            readOnly: false,
            onChanged: (text) {
              setState(() {
                _currentProgram = text;
              });
            },
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: <Widget>[
              GCWIconButton(
                icon: Icons.run_circle_outlined,
                size: IconButtonSize.SMALL,
                onPressed: () {
                  _currentInput = '';
                  _currentOutput.continueState = null;
                  _focusOutputText();
                  _interpretGCWScriptAsync();
                },
              ),
              GCWIconButton(
                icon: Icons.file_open,
                size: IconButtonSize.SMALL,
                onPressed: () {
                  setState(() {
                    _loadFile = !_loadFile;
                  });
                },
              ),
              GCWIconButton(
                icon: Icons.save,
                size: IconButtonSize.SMALL,
                onPressed: () {
                  _exportFile(context, Uint8List.fromList(_currentProgram.codeUnits), GCWizardScriptFileType.PROGRAM);
                },
              ),
              GCWIconButton(
                icon: Icons.clear,
                size: IconButtonSize.SMALL,
                onPressed: () {
                  setState(() {
                    _programController.text = '';
                    _currentProgram = '';
                    _currentOutput = GCWizardScriptOutput.empty();
                  });
                },
              ),
              GCWIconButton(
                icon: Icons.help_outline,
                size: IconButtonSize.SMALL,
                onPressed: () {
                  _openHelpWidget(context);
                },
              ),
              GCWIconButton(
                icon: Icons.location_on,
                size: IconButtonSize.SMALL,
                onPressed: () {
                  setState(() {
                    _loadCoords = !_loadCoords;
                  });
                },
              ),
            ],
          ),
          if (_loadFile)
            GCWOpenFile(
              onLoaded: (GCWFile? value) {
                if (value == null) {
                  showSnackBar(i18n(context, 'common_loadfile_exception_notloaded'), context);
                  _loadFile = !_loadFile;
                  return;
                }

                _currentProgram = String.fromCharCodes(value.bytes);
                _programController.text = _currentProgram;
                _loadFile = !_loadFile;
                setState(() {});
              },
            ),
          if (_loadCoords)
            GCWCoords(
              title: i18n(context, 'gcwizard_script_coords'),
              coordsFormat: _currentCoords.format,
              onChanged: (ret) {
                setState(() {
                  if (ret != null) {
                    _currentCoords = ret;
                  }
                });
              },
            ),
          _buildOutput(context),
        ],
      ),
    );
  }

  Widget _buildOutput(BuildContext context) {
    return Column(
      children: <Widget>[
        _builOutputGraphics(),
        _buildOutputText(),
        _buildOutputWaypoints(),
        _buildOutputErrorText(),
        _buildOutputMemoryDump(),
      ],
    );
  }

  Widget _buildOutputText() {
    if (_outputController.text == '') {
      return Container();
    } else {
      if (_currentOutput.Graphic.GCWizardScriptScreenMode == GCWizardSCript_SCREENMODE.TEXT ||
          _currentOutput.Graphic.GCWizardScriptScreenMode == GCWizardSCript_SCREENMODE.TEXTGRAPHIC) {
        return GCWDefaultOutput(
            key: _outputTextKey,
            trailing: Row(
              children: <Widget>[
                GCWIconButton(
                  icon: Icons.clear,
                  size: IconButtonSize.SMALL,
                  onPressed: () {
                    setState(() {
                      _currentOutput = GCWizardScriptOutput.empty();
                      _outputController.text = '';
                    });
                  },
                ),
                GCWIconButton(
                  icon: Icons.copy,
                  size: IconButtonSize.SMALL,
                  onPressed: () {
                    insertIntoGCWClipboard(context, _outputController.text);
                  },
                ),
                GCWIconButton(
                  icon: Icons.save,
                  size: IconButtonSize.SMALL,
                  onPressed: () {
                    _exportFile(
                        context, Uint8List.fromList(_outputController.text.codeUnits), GCWizardScriptFileType.OUTPUT);
                  },
                ),
              ],
            ),
            child: GCWCodeTextField(
              lineNumbers: false,
              controller: _outputController,
              readOnly: true,
              onChanged: (text) {
                setState(() {});
              },
            ));
      } else {
        return Container();
      }
    }
  }

  // Takes the focus away from the program editor (closes the keyboard) and
  // scrolls the output text into view. As long as there is no output yet,
  // the output widget does not exist; then it is focused as soon as the
  // first (live) output arrives.
  void _focusOutputText() {
    FocusManager.instance.primaryFocus?.unfocus();
    _focusOutputPending = true;
    _ensureOutputTextVisible();
  }

  void _ensureOutputTextVisible() {
    if (!_focusOutputPending) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_focusOutputPending) return;
      var outputContext = _outputTextKey.currentContext;
      if (outputContext == null) return; // no output yet
      _focusOutputPending = false;
      Scrollable.ensureVisible(outputContext,
          duration: const Duration(milliseconds: 300), alignmentPolicy: ScrollPositionAlignmentPolicy.explicit);
    });
  }

  Widget _builOutputGraphics() {
    if (_currentOutput.Graphic.GCWizardScriptScreenMode == GCWizardSCript_SCREENMODE.GRAPHIC ||
        _currentOutput.Graphic.GCWizardScriptScreenMode == GCWizardSCript_SCREENMODE.TEXTGRAPHIC) {
      return Column(children: <Widget>[
        GCWTextDivider(
          suppressTopSpace: false,
          text: i18n(context, 'gcwizard_script_help_graphics'),
          trailing: _currentOutput.Graphic.mapElements.isNotEmpty
              ? GCWIconButton(
                  icon: Icons.save,
                  size: IconButtonSize.SMALL,
                  onPressed: () {
                    _showMapExportDialog(context, _currentOutput.Graphic.mapElements);
                  },
                )
              : null,
        ),
        GCWDefaultOutput(
          child: (_outGraphicData.isNotEmpty)
              ? GCWImageView(
                  imageData: GCWImageViewData(GCWFile(bytes: _outGraphicData)),
                  suppressOpenInTool: const {
                    GCWImageViewOpenInTools.METADATA,
                    GCWImageViewOpenInTools.HIDDENDATA,
                    GCWImageViewOpenInTools.HEXVIEW
                  },
                )
              : Container(),
        )
      ]);
    } else {
      return Container();
    }
  }

  Widget _buildOutputWaypoints() {
    if (_currentOutput.Points.isNotEmpty) {
      return Column(children: <Widget>[
        GCWTextDivider(
          suppressTopSpace: false,
          trailing: Row(
            children: <Widget>[
              GCWIconButton(
                icon: Icons.my_location,
                size: IconButtonSize.SMALL,
                onPressed: () {
                  _openInMap(_currentOutput.Points);
                },
              ),
              GCWIconButton(
                icon: Icons.save,
                size: IconButtonSize.SMALL,
                onPressed: () {
                  _exportCoordinates(context, _currentOutput.Points);
                },
              ),
            ],
          ),
          text: i18n(context, 'gcwizard_script_waypoints'),
        ),
        GCWOutput(
          child: GCWOutputText(
            style: gcwMonotypeTextStyle(),
            text: _buildWayPointList(_currentOutput.Points),
            isMonotype: true,
          ),
        ),
      ]);
    } else {
      return Container();
    }
  }

  Widget _buildOutputMemoryDump() {
    if (_currentOutput.VariableDump.isNotEmpty) {
      List<List<String>> memoryDump = [
        [i18n(context, 'gcwizard_script_dump_variable'), i18n(context, 'gcwizard_script_dump_value')]
      ];
      memoryDump.addAll(_currentOutput.VariableDump);
      return GCWExpandableTextDivider(
        suppressTopSpace: false,
        expanded: false,
        text: i18n(context, 'gcwizard_script_dump'),
        child: GCWColumnedMultilineOutput(
          data: memoryDump,
          hasHeader: true,
        ),
      );
    } else {
      return Container();
    }
  }

  Widget _buildOutputErrorText() {
    if (_currentOutput.ErrorMessage.isEmpty) {
      return Container();
    } else {
      return Column(
        children: <Widget>[
          GCWTextDivider(
            suppressTopSpace: false,
            text: i18n(context, 'common_programming_error_aborted_program'),
          ),
          GCWOutputText(
            style: gcwMonotypeTextStyle(),
            text: _errorMessage(),
            isMonotype: true,
          ),
        ],
      );
    }
  }

  String _errorMessage(){
    String errorPosition = i18n(context, 'gcwizard_script_error_position');
    String errorLine = i18n(context, 'gcwizard_script_error_line');

    if (errorLine.length > errorPosition.length) {
      errorPosition = errorPosition.padRight(errorLine.length, ' ');
    } else {
      errorLine = errorLine.padRight(errorPosition.length, ' ');
    }

    String errorHint = '=>'.padLeft(errorPosition.length, ' ');

    return i18n(context, _currentOutput.ErrorMessage) + '\n' +
        errorPosition + ': ' + _currentOutput.ErrorPosition.toString() + '\n' +
        errorLine + ': ' + _printFaultyLine(_currentProgram, _currentOutput.ErrorPosition) + '\n' +
        errorHint + '  ' + _printFaultyProgram(_currentProgram, _currentOutput.ErrorPosition, errorHint.length - 1);
  }

  Future<GCWAsyncExecuterParameters?> _buildInterpreterJobData() async {
    return GCWAsyncExecuterParameters(InterpreterJobData(
        jobDataScript: _currentProgram,
        jobDataInput: _currentInput,
        jobDataCoords: _currentCoords.toLatLng()!,
        continueState: _currentOutput.continueState));
  }

  void _showInterpreterOutput(GCWizardScriptOutput output) {
    _currentOutput = output;
    if (output.Beeps.any((beep) => !beep.isPause)) {
      for (var beep in output.Beeps) {
        _beeper.enqueue(beep);
      }
    }
    _outputController.text = _currentOutput.STDOUT;
    _ensureOutputTextVisible();

    if (output.continueState != null) {
      switch (output.BreakType) {
        case GCWizardScriptBreakType.INPUT:
          _outputController.text = _currentOutput.STDOUT;
          break;
        case GCWizardScriptBreakType.PRINT:
          _outputController.text = _currentOutput.STDOUT;
          break;
        case GCWizardScriptBreakType.OPENFILE:
          break;
        case GCWizardScriptBreakType.SAVEFILE:
          break;
        case GCWizardScriptBreakType.NULL:
          break;
      }
    } else {
      _outputController.text = _currentOutput.STDOUT;
      if (_currentOutput.Graphic.GCWizardScriptScreenMode == GCWizardSCript_SCREENMODE.GRAPHIC ||
          _currentOutput.Graphic.GCWizardScriptScreenMode == GCWizardSCript_SCREENMODE.TEXTGRAPHIC) {
        _createImage(_currentOutput.Graphic).then((value) {
          setState(() {
            _outGraphicData = value;
          });
        });
      }
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      setState(() {
        switch (output.BreakType) {
          case GCWizardScriptBreakType.INPUT:
            _showDialogBoxInput(context, output.continueState?.quotestr ?? '');
            break;
          case GCWizardScriptBreakType.PRINT:
            if (_currentOutput.continueState != null) {
              _interpretGCWScriptAsync();
            }
            break;
          case GCWizardScriptBreakType.OPENFILE:
            _openFile();
            break;
          case GCWizardScriptBreakType.SAVEFILE:
            _currentOutput.continueState!.fileSaved = true;
            _exportFile(context, Uint8List.fromList(_currentOutput.FILE), GCWizardScriptFileType.FILE);
            _interpretGCWScriptAsync();
            break;
          case GCWizardScriptBreakType.NULL:
            break;
        }
      });
    });
  }

  void _interpretGCWScriptAsync() async {
    await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return Center(
          child: SizedBox(
            height: GCW_ASYNC_EXECUTER_INDICATOR_HEIGHT,
            width: GCW_ASYNC_EXECUTER_INDICATOR_WIDTH,
            child: GCWAsyncExecuter<GCWizardScriptOutput>(
              isolatedFunction: GCWizardScriptInterpretScriptAsync,
              parameter: _buildInterpreterJobData,
              onReady: (data) => _showInterpreterOutput(data),
              onEvent: (event) {
                if (event is GCWizardScriptBeep) {
                  _beeper.enqueue(event);
                } else if (event is GCWizardScriptLiveOutput && mounted) {
                  setState(() {
                    _outputController.text = event.STDOUT;
                  });
                  _ensureOutputTextVisible();
                }
              },
              isOverlay: true,
            ),
          ),
        );
      },
    );
  }

  String _printFaultyLine(String program, int position) {
    String line = '';
    int pc = position >= program.length ? program.length - 1 : position;
    if (program.isNotEmpty) {
      while (pc > 0 && program[pc] != '\n') {
        pc--;
      }
      pc--;
      while (pc > 0 && program[pc] != '\n') {
        line = program[pc] + line;
        pc--;
      }
    }
    return line;
  }

  String _printFaultyProgram(String program, int position, int padding) {
    String result = '';

    if (program.isNotEmpty) {
      if (position > 0) {
        result = (position < program.length) ? program[position - 1] : program[program.length - 1];
      }
      for (int i = position; (i < program.length && i < position + 6); i++) {
        result += program[i];
      }
    }
    return result.replaceAll('\n', '↩') + '\n' + '   ^'.padLeft(4 + padding, ' ');
  }

  void _showDialogBoxInput(BuildContext context, String text) {
    showGCWDialog(
        context,
        text,
        SizedBox(
          width: 300,
          height: 100,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              GCWTextField(
                autofocus: true,
                filled: true,
                onChanged: (text) {
                  _currentInput = text;
                },
              ),
            ],
          ),
        ),
        [
          GCWDialogButton(
            text: i18n(context, 'common_ok'),
            onPressed: () {
              if (_currentOutput.continueState != null) {
                _currentOutput.continueState!.addInput(_currentInput);
                _interpretGCWScriptAsync();
              }
            },
          )
        ],
        cancelButton: false);
  }

  void _exportFile(BuildContext context, Uint8List data, GCWizardScriptFileType fileType) async {
    bool value = false;
    String filename = '';

    switch (fileType) {
      case GCWizardScriptFileType.IMAGE:
        filename = buildFileNameWithDate('img_', FileType.PNG);
        break;
      case GCWizardScriptFileType.PROGRAM:
        filename = buildFileNameWithDate('prg_', null) + '.script';
        break;
      case GCWizardScriptFileType.OUTPUT:
        filename = buildFileNameWithDate('out_', null) + '.out';
        break;
      case GCWizardScriptFileType.WAYPOINT:
        filename = buildFileNameWithDate('out_', null) + '.wpt';
        break;
      case GCWizardScriptFileType.FILE:
        filename = buildFileNameWithDate('out_', null) + '.dat';
        break;
    }
    value = await saveByteDataToFile(context, data, filename);
    if (value) showExportedFileDialog(context);
  }

  void _openFile() async {
    openFileExplorer(allowedFileTypes: []).then((GCWFile? file) {
      if (file != null) {
        if (_currentOutput.continueState != null) {
          _currentOutput.continueState!.addFile(file.bytes);
          _interpretGCWScriptAsync();
        }
      } else {
        showSnackBar(i18n(context, 'common_loadfile_exception_nofile'), context);
      }
    });
  }

  void _showMapExportDialog(BuildContext context, List<GCWizardScriptMapElement> elements) {
    const formatNames = {
      GCWizardScriptMapExportFormat.JSON: 'JSON',
      GCWizardScriptMapExportFormat.GEOJSON: 'GeoJSON',
      GCWizardScriptMapExportFormat.KML: 'KML',
      GCWizardScriptMapExportFormat.GPX: 'GPX',
    };

    showGCWDialog(
        context,
        i18n(context, 'common_savefile'),
        Text(i18n(context, 'coords_export_fileformat')),
        formatNames.entries
            .map((format) => GCWDialogButton(
                  text: format.value,
                  onPressed: () {
                    _exportMap(context, elements, format.key);
                  },
                ))
            .toList());
  }

  void _exportMap(BuildContext context, List<GCWizardScriptMapElement> elements,
      GCWizardScriptMapExportFormat format) async {
    var data = exportGCWizardScriptMap(elements, format);
    var filename = buildFileNameWithDate('map_', null) + '.' + GCWizardScriptMapExportFileExtension[format]!;
    var value = await saveStringToFile(context, data, filename);
    if (value) showExportedFileDialog(context);
  }

  Future<bool> _exportCoordinates(BuildContext context, List<GCWMapPoint> points) async {
    if (points.isNotEmpty) {
      showCoordinatesExportDialog(context, points, []);
    }
    return false;
  }

  void _openHelpWidget(
    BuildContext context,
  ) {
    Navigator.push(
        context,
        MaterialPageRoute<GCWTool>(
            builder: (context) => GCWTool(
                tool: const GCWizardScriptHelp(),
                toolName: i18n(context, 'gcwizard_script_title') + ' ' + i18n(context, 'gcwizard_script_help'),
                id: '')));
  }

  void _openInMap(
    List<GCWMapPoint> points,
  ) {
    Navigator.push(
        context,
        MaterialPageRoute<GCWTool>(
            builder: (context) => GCWTool(
                tool: GCWMapView(
                  points: List<GCWMapPoint>.from(points),
                  isEditable: false, // false: open in Map
                  // true:  open in FreeMap
                ),
                id: 'coords_openmap',
                autoScroll: false,
                suppressToolMargin: true)));
  }

  String _buildWayPointList(List<GCWMapPoint> points) {
    List<String> result = [];
    for (GCWMapPoint point in points) {
      result.add(
          point.point.latitude.toStringAsFixed(6).padLeft(10) + point.point.longitude.toStringAsFixed(6).padLeft(12));
    }
    return result.join('\n');
  }

  Future<Uint8List> _createImage(GraphicState graphic) async {
    double imageWidth = graphic.GCWizardSCriptScreenWidth.toDouble();
    double imageHeight = graphic.GCWizardSCriptScreenHeight.toDouble();
    double pointsize = 1.0;
    List<String> graphicCommand = [];

    final canvasRecorder = ui.PictureRecorder();
    final canvas = ui.Canvas(canvasRecorder, ui.Rect.fromLTWH(0, 0, imageWidth, imageHeight));

    Paint paint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill
      ..strokeWidth = pointsize.toDouble();

    canvas.drawRect(Rect.fromLTWH(0, 0, imageWidth, imageHeight), paint);

    // load all OSM tiles needed by MAPDRAW before drawing (in parallel)
    Map<String, ui.Image?> mapTiles = await _loadMapTiles(graphic.graphics);

    for (String command in graphic.graphics) {
      graphicCommand = command.split(' ');
      switch (graphicCommand[0]) {
        case 'TEXT': // TEXT(T,X,Y,S)
          final textStyle = ui.TextStyle(
            color: paint.color,
            fontSize: double.parse(graphicCommand[4]),
          );
          final paragraphStyle = ui.ParagraphStyle(
            textDirection: ui.TextDirection.ltr,
          );
          final paragraphBuilder = ui.ParagraphBuilder(paragraphStyle)
            ..pushStyle(textStyle)
            ..addText(graphicCommand[1].replaceAll('⟳', ' '));
          const constraints = ui.ParagraphConstraints(width: 300);
          final paragraph = paragraphBuilder.build();
          paragraph.layout(constraints);
          canvas.drawParagraph(paragraph, Offset(double.parse(graphicCommand[2]), double.parse(graphicCommand[3])));
          break;
        case 'BOX':
          canvas.drawRect(
              Rect.fromLTRB(double.parse(graphicCommand[1]), double.parse(graphicCommand[2]),
                  double.parse(graphicCommand[3]), double.parse(graphicCommand[4])),
              paint);
          break;
        case 'OVAL':
          canvas.drawOval(
              Rect.fromLTRB(double.parse(graphicCommand[1]), double.parse(graphicCommand[2]),
                  double.parse(graphicCommand[3]), double.parse(graphicCommand[4])),
              paint);
          break;
        case 'CIRCLE':
          canvas.drawCircle(Offset(double.parse(graphicCommand[1]), double.parse(graphicCommand[2])),
              double.parse(graphicCommand[3]), paint);
          break;
        case 'LINE':
          canvas.drawLine(Offset(double.parse(graphicCommand[1]), double.parse(graphicCommand[2])),
              Offset(double.parse(graphicCommand[3]), double.parse(graphicCommand[4])), paint);
          break;
        case 'POINT':
          Paint _paint = Paint()
            ..color = paint.color
            ..isAntiAlias = paint.isAntiAlias
            ..style = PaintingStyle.stroke
            ..strokeWidth = paint.strokeWidth;
            canvas.drawPoints(ui.PointMode.points, [Offset(double.parse(graphicCommand[1]), double.parse(graphicCommand[2]))], _paint);
          break;
        case 'COLOR':
          paint.color = Color.fromARGB(
            255,
            int.parse(graphicCommand[1]),
            int.parse(graphicCommand[2]),
            int.parse(graphicCommand[3]),
          );
          break;
        case 'ARC':
          canvas.drawArc(
              Rect.fromLTRB(
                  double.parse(graphicCommand[1]) - double.parse(graphicCommand[3]),
                  double.parse(graphicCommand[2]) - double.parse(graphicCommand[3]),
                  double.parse(graphicCommand[1]) + double.parse(graphicCommand[3]),
                  double.parse(graphicCommand[2]) + double.parse(graphicCommand[3])),
              double.parse(graphicCommand[4]),
              double.parse(graphicCommand[5]),
              false,
              paint);
          break;
        case 'PIE':
          canvas.drawArc(
              Rect.fromLTRB(
                  double.parse(graphicCommand[1]) - double.parse(graphicCommand[3]),
                  double.parse(graphicCommand[2]) - double.parse(graphicCommand[3]),
                  double.parse(graphicCommand[1]) + double.parse(graphicCommand[3]),
                  double.parse(graphicCommand[2]) + double.parse(graphicCommand[3])),
              double.parse(graphicCommand[4]),
              double.parse(graphicCommand[5]),
              true,
              paint);
          break;
        case 'ANTIALIAS':
          if (graphicCommand[1] == '0') {
            paint.isAntiAlias = false;
          } else {
            paint.isAntiAlias = true;
          }
          break;
        case 'FILL':
          if (graphicCommand[1] == '0') {
            paint.style = PaintingStyle.stroke;
          } else {
            paint.style = PaintingStyle.fill;
          }
          break;
        case 'STROKE':
          paint.strokeWidth = double.parse(graphicCommand[1]);
          break;
        case 'MAPTILE': // MAPTILE Z X Y CANVASX CANVASY
          var tileOffset = Offset(double.parse(graphicCommand[4]), double.parse(graphicCommand[5]));
          var tile = mapTiles[_mapTileKey(graphicCommand)];
          if (tile != null) {
            canvas.drawImage(tile, tileOffset, Paint()..filterQuality = FilterQuality.medium);
          } else {
            canvas.drawRect(tileOffset & const Size(256, 256), Paint()..color = const Color(0xFFE0E0E0));
          }
          break;
        case 'POLYGON': // POLYGON X1 Y1 X2 Y2 ...
          var polygonPoints = <Offset>[];
          for (int i = 1; i + 1 < graphicCommand.length; i += 2) {
            polygonPoints.add(Offset(double.parse(graphicCommand[i]), double.parse(graphicCommand[i + 1])));
          }
          canvas.drawPath(Path()..addPolygon(polygonPoints, true), paint);
          break;
        case 'MAPIMAGE': // MAPIMAGE I X Y S: image I of the symbol list scaled to height S, centered at X, Y
          var imageIndex = int.tryParse(graphicCommand[1]) ?? -1;
          if (imageIndex >= 0 && imageIndex < _symbols.length && _symbols[imageIndex].isNotEmpty) {
            var symbolImage = _symbols[imageIndex].values.first.standardImage;
            if (symbolImage != null && symbolImage.height > 0) {
              var imageHeight = graphicCommand.length > 4
                  ? double.tryParse(graphicCommand[4]) ?? symbolImage.height.toDouble()
                  : symbolImage.height.toDouble();
              var imageWidth = symbolImage.width * imageHeight / symbolImage.height;
              canvas.drawImageRect(
                  symbolImage,
                  Rect.fromLTWH(0, 0, symbolImage.width.toDouble(), symbolImage.height.toDouble()),
                  Rect.fromCenter(
                      center: Offset(double.parse(graphicCommand[2]), double.parse(graphicCommand[3])),
                      width: imageWidth,
                      height: imageHeight),
                  Paint()..filterQuality = FilterQuality.medium);
            }
          }
          break;
        case 'MAPSYMBOL': // MAPSYMBOL T X Y S: symbol (emoji) centered at X, Y
          final symbolBuilder = ui.ParagraphBuilder(ui.ParagraphStyle(textDirection: ui.TextDirection.ltr))
            ..pushStyle(ui.TextStyle(color: paint.color, fontSize: double.parse(graphicCommand[4])))
            ..addText(graphicCommand[1].replaceAll('⟳', ' '));
          final symbolParagraph = symbolBuilder.build();
          symbolParagraph.layout(const ui.ParagraphConstraints(width: 300));
          canvas.drawParagraph(
              symbolParagraph,
              Offset(double.parse(graphicCommand[2]) - symbolParagraph.maxIntrinsicWidth / 2,
                  double.parse(graphicCommand[3]) - symbolParagraph.height / 2));
          break;
        case 'MAPATTRIBUTION':
          _drawMapAttribution(canvas, imageWidth, imageHeight);
          break;
      }
    }

    final img = await canvasRecorder.endRecording().toImage(imageWidth.floor(), imageHeight.floor());
    final data = await img.toByteData(format: ui.ImageByteFormat.png);
    if (data == null) {
      throw Exception('Image data not created.');
    }
    return trimNullBytes(data.buffer.asUint8List());
  }

  // OSM tiles are kept for the lifetime of the app to avoid loading them again on every script run
  static final Map<String, ui.Image> _mapTileCache = {};
  static const int _MAP_TILE_CACHE_SIZE = 256;

  String _mapTileKey(List<String> graphicCommand) {
    return graphicCommand[1] + '/' + graphicCommand[2] + '/' + graphicCommand[3];
  }

  Future<Map<String, ui.Image?>> _loadMapTiles(List<String> graphics) async {
    var keys = <String>{};
    for (String command in graphics) {
      if (command.startsWith('MAPTILE ')) keys.add(_mapTileKey(command.split(' ')));
    }

    var tiles = <String, ui.Image?>{};
    await Future.wait(keys.map((key) async {
      tiles[key] = _mapTileCache[key] ?? await _loadMapTile(key);
    }));
    return tiles;
  }

  Future<ui.Image?> _loadMapTile(String key) async {
    try {
      var uri = Uri.parse('https://tile.openstreetmap.org/' + key + '.png');
      // OSM tile usage policy requires an identifying user agent (browsers set their own one)
      var response = await http.get(uri, headers: kIsWeb ? null : {'User-Agent': 'GC Wizard'});
      if (response.statusCode != 200) return null;

      var codec = await ui.instantiateImageCodec(response.bodyBytes);
      var frame = await codec.getNextFrame();

      if (_mapTileCache.length >= _MAP_TILE_CACHE_SIZE) _mapTileCache.remove(_mapTileCache.keys.first);
      _mapTileCache[key] = frame.image;
      return frame.image;
    } catch (e) {
      return null;
    }
  }

  void _drawMapAttribution(Canvas canvas, double imageWidth, double imageHeight) {
    final paragraphBuilder = ui.ParagraphBuilder(ui.ParagraphStyle(textDirection: ui.TextDirection.ltr))
      ..pushStyle(ui.TextStyle(color: Colors.black, fontSize: 12))
      ..addText('© OpenStreetMap contributors');
    final paragraph = paragraphBuilder.build();
    paragraph.layout(const ui.ParagraphConstraints(width: 300));

    var width = paragraph.maxIntrinsicWidth + 8;
    var height = paragraph.height + 4;
    canvas.drawRect(Rect.fromLTWH(imageWidth - width, imageHeight - height, width, height),
        Paint()..color = const Color(0xB3FFFFFF));
    canvas.drawParagraph(paragraph, Offset(imageWidth - width + 4, imageHeight - height + 2));
  }

  Map<String, TextStyle> _buildHiglightMap() {
    var highlightMap = <String, TextStyle>{};

    // The keys of the stringMap are used as regular expressions by the CodeController
    // (wrapped in \b...\b). To highlight keywords in any letter case (e.g. PRINT, print, Print, pRiNt)
    // every key is built as a case insensitive pattern: PRINT -> [pP][rR][iI][nN][tT]
    for (var entry in GCWizardScriptFunctions()) {
      highlightMap[_caseInsensitivePattern(entry)] = const TextStyle(color: Colors.purple);
    }
    for (var entry in GCWizardScriptConsts()) {
      highlightMap[_caseInsensitivePattern(entry)] = const TextStyle(color: Colors.purpleAccent);
    }
    for (var entry in GCWizardScriptCommands()) {
      highlightMap[_caseInsensitivePattern(entry)] = const TextStyle(color: Colors.blue);
    }
    for (var entry in GCWizardScriptControls()) {
      highlightMap[_caseInsensitivePattern(entry)] = const TextStyle(color: Colors.red);
    }
    for (var entry in GCWizardScriptParantheses) {
      highlightMap.addAll({entry: const TextStyle(color: Colors.orange)});
    }
    return highlightMap;
  }

  String _caseInsensitivePattern(String keyword) {
    var pattern = StringBuffer();
    for (var char in keyword.split('')) {
      var lower = char.toLowerCase();
      var upper = char.toUpperCase();
      if (lower != upper) {
        pattern.write('[$lower$upper]');
      } else {
        pattern.write(RegExp.escape(char));
      }
    }
    return pattern.toString();
  }
}
