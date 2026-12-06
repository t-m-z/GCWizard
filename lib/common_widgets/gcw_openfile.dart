import 'dart:async';
import 'dart:isolate';
import 'dart:math';

import 'package:file_picker/file_picker.dart' as filePicker;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:gc_wizard/application/i18n/logic/app_localizations.dart';
import 'package:gc_wizard/application/theme/theme.dart';
import 'package:gc_wizard/application/theme/theme_colors.dart';
import 'package:gc_wizard/common_widgets/async_executer/gcw_async_executer.dart';
import 'package:gc_wizard/common_widgets/async_executer/gcw_async_executer_parameters.dart';
import 'package:gc_wizard/common_widgets/buttons/gcw_button.dart';
import 'package:gc_wizard/common_widgets/buttons/gcw_iconbutton.dart';
import 'package:gc_wizard/common_widgets/dialogs/gcw_dialog.dart';
import 'package:gc_wizard/common_widgets/gcw_expandable.dart';
import 'package:gc_wizard/common_widgets/gcw_snackbar.dart';
import 'package:gc_wizard/common_widgets/gcw_text.dart';
import 'package:gc_wizard/common_widgets/textfields/gcw_textfield.dart';
import 'package:gc_wizard/utils/complex_return_types.dart';
import 'package:gc_wizard/utils/file_utils/file_utils.dart';
import 'package:gc_wizard/utils/file_utils/gcw_file.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart' as imagePicker;

final SUPPORTED_IMAGE_TYPES = fileTypesByFileClass(FileClass.IMAGE);

enum OpenFileType {FILE, URL, GALLERY, CAMERA}

class GCWOpenFile extends StatefulWidget {
  final void Function(GCWFile?) onLoaded;
  final List<FileType>? supportedFileTypes;
  final bool isDialog;
  final String? title;
  final GCWFile? file;
  final bool suppressHeader;
  final bool suppressGallery;
  final bool multipleFiles;

  const GCWOpenFile(
      {super.key,
        required this.onLoaded,
        this.supportedFileTypes,
        this.title,
        this.isDialog = false,
        this.file,
        this.suppressHeader = false,
        this.suppressGallery = true,
        this.multipleFiles = false}
      );

  @override
  _GCWOpenFileState createState() => _GCWOpenFileState();
}

class _GCWOpenFileState extends State<GCWOpenFile> {
  late TextEditingController _urlController;
  OpenFileType _currentMode = OpenFileType.FILE;
  String? _currentUrl;
  Uri? _currentUri;

  var _currentExpanded = true;

  GCWFile? _loadedFile;

  @override
  void initState() {
    super.initState();

    _urlController = TextEditingController(text: _currentUrl);
  }

  @override
  void dispose() {
    _urlController.dispose();
    super.dispose();
  }

  Future<void> _buildOpenFromDevice() async {
    // todo: open only the filebrowser in android
    if (widget.multipleFiles) {
      final files = await openFilesExplorer(allowedFileTypes: widget.supportedFileTypes);
      if (files != null && files.isNotEmpty) {
        final firstFile = await files.first;
        setState(() {
          _loadedFile = firstFile;
          _currentExpanded = false;
        });
        for (Future<GCWFile?> file in files) {
          widget.onLoaded(await file);
        }
      } else {
        showSnackBar(i18n(context, 'common_loadfile_exception_nofile'), context);
      }
    } else {
      openFileExplorer(allowedFileTypes: widget.supportedFileTypes).then((GCWFile? file) {
        if (file != null) {
          setState(() {
            _loadedFile = file;
            _currentExpanded = false;
          });
          widget.onLoaded(file);
        } else {
          showSnackBar(i18n(context, 'common_loadfile_exception_nofile'), context);
        }
      });
    }
  }

  Future<void> _buildOpenFromGallery() async {
    final imagePicker.ImagePicker picker = imagePicker.ImagePicker();
    final List<imagePicker.XFile> files;
    if (widget.multipleFiles) {
      files = await picker.pickMultiImage();
    } else {
      final imagePicker.XFile? file = await picker.pickImage(source: imagePicker.ImageSource.gallery);
      files = <imagePicker.XFile>[if (file != null) file];
    }
    if (files.isEmpty) {
      showSnackBar(i18n(context, 'common_loadfile_exception_nofile'), context);
      return;
    }
    for (var pickedFile in files) {
      pickedFile.readAsBytes().then((Uint8List bytes) {
        var file = GCWFile(
          name: pickedFile.name,
          path: pickedFile.path,
          bytes: bytes,
        );
        if (pickedFile == files.first) {
          setState(() {
            _loadedFile = file;
            _currentExpanded = false;
          });
        }
        widget.onLoaded(file);
      });
    }
  }

  Widget _buildDownloadButton() {
    return GCWButton(
        text: i18n(context, 'common_loadfile_open'),
        onPressed: () async {
          await showDialog<bool>(
            context: context,
            barrierDismissible: false,
            builder: (context) {
              return Center(
                child: SizedBox(
                  height: GCW_ASYNC_EXECUTER_INDICATOR_HEIGHT,
                  width: GCW_ASYNC_EXECUTER_INDICATOR_WIDTH,
                  child: GCWAsyncExecuter<Uint8ListText?>(
                    isolatedFunction: downloadFileAsync,
                    parameter: _buildJobDataDownload,
                    onReady: (data) => _saveDownload(data),
                    isOverlay: true,
                  ),
                ),
              );
            },
          );
        });
  }

  Future<GCWAsyncExecuterParameters?> _buildJobDataDownload() async {
    _currentExpanded = true;
    _currentUri = null;

    if (_currentUrl == null) {
      showSnackBar(i18n(context, 'common_loadfile_exception_url'), context);
      return null;
    }

    await getAndValidateUri(_currentUrl!.trim()).then((uri) {
      if (uri == null) {
        showSnackBar(i18n(context, 'common_loadfile_exception_url'), context);
        return null;
      }
      _currentUri = uri;
    });
    if (_currentUri == null) return null;

    return GCWAsyncExecuterParameters(_currentUri);
  }

  Widget _buildOpenFromURL() {
    var urlTextField = GCWTextField(
        controller: _urlController,
        filled: widget.isDialog,
        hintText: i18n(context, 'common_loadfile_openfrom_url_address'),
        hintColor: widget.isDialog
            ? const Color.fromRGBO(150, 150, 150, 1.0)
            : themeColors().textFieldHintText(),
        onChanged: (String value) {
          if (value.trim().isEmpty) {
            _currentUrl = null;
            return;
          }
          _currentUrl = value;
        });

    if (widget.isDialog) {
      return Column(
        children: [
          SizedBox(
            width: 220,
            height: 50,
            child: urlTextField,
          ),
          _buildDownloadButton()
        ],
      );
    } else {
      return Row(
        children: [
          Expanded(child: urlTextField),
          Container(
            padding: const EdgeInsets.only(left: DOUBLE_DEFAULT_MARGIN),
            child: _buildDownloadButton(),
          )
        ],
      );
    }
  }

  void _saveDownload(Uint8ListText? data) {
    _loadedFile = null;
    if (data != null && data.value.isNotEmpty && _currentUrl != null) {
      _loadedFile = GCWFile(
          name: Uri.decodeFull(_currentUrl!).split('/').last.split('?').first, path: _currentUrl, bytes: data.value);
    } else if (data != null && data.text.isNotEmpty) {
      showSnackBar(i18n(context, data.text), context);
    }

    if (_loadedFile != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        widget.onLoaded(_loadedFile!);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loadedFile == null && widget.file != null) _loadedFile = widget.file;

    var content = Column(children: [
      Row(mainAxisAlignment: MainAxisAlignment.center, children: [
        (widget.suppressGallery || kIsWeb)
            ? const SizedBox()
            : GCWIconButton(
            icon: Icons.photo_library,
            iconColor: widget.isDialog ? themeColors().dialogText() : themeColors().mainFont(),
            size: IconButtonSize.LARGE,
            onPressed: () {
              setState(() {
                _currentMode = OpenFileType.GALLERY;
              });
              _buildOpenFromGallery();
            }),
        Container(width: widget.suppressGallery ? null : DOUBLE_DEFAULT_MARGIN),
        GCWIconButton(
            icon: Icons.folder,
            iconColor: widget.isDialog ? themeColors().dialogText() : themeColors().mainFont(),
            size: IconButtonSize.LARGE,
            onPressed: () {
              setState(() {
                _currentMode = OpenFileType.FILE;
              });
              _buildOpenFromDevice();
            }),
        Container(width: DOUBLE_DEFAULT_MARGIN),
        GCWIconButton(
          icon: Icons.public,
          iconColor: widget.isDialog ? themeColors().dialogText() : themeColors().mainFont(),
          size: IconButtonSize.LARGE,
          onPressed: () {
            setState(() {
              _currentMode = OpenFileType.URL;
            });
          },
        ),
      ]),
      if (_currentMode == OpenFileType.URL) _buildOpenFromURL(),
    ]);

    return Column(
      children: [
        widget.isDialog || widget.suppressHeader
            ? content
            : GCWExpandableTextDivider(
            text: i18n(context, 'common_loadfile_showopen') +
                (widget.title != null ? ' (' + widget.title! + ')' : ''),
            expanded: _currentExpanded,
            onChanged: (value) {
              setState(() {
                _currentExpanded = value;
              });
            },
            child: content),
        if (_currentExpanded && _loadedFile != null)
          GCWText(
            text: i18n(context, 'common_loadfile_currentlyloaded') +
                ': ' +
                (_loadedFile?.name ?? ''),
            style: gcwTextStyle().copyWith(fontSize: fontSizeSmall()),
          ),
        if (!_currentExpanded && _loadedFile != null)
          GCWText(
            text: i18n(context, 'common_loadfile_loaded') +
                ': ' +
                (_loadedFile?.name ?? ''),
          )
      ],
    );
  }
}

void showOpenFileDialog(BuildContext context, List<FileType> supportedFileTypes, void Function(GCWFile?) onLoaded) {
  var text_style = gcwDialogTextStyle();
  showGCWDialog(
      context,
      i18n(context, 'common_loadfile_showopen'),
      Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          GCWOpenFile(
            supportedFileTypes: supportedFileTypes,
            isDialog: true,
            onLoaded: (GCWFile? _file) {
              onLoaded(_file);

              Navigator.of(context, rootNavigator: true).pop();
            },
          ),
          GCWText(
              text: i18n(context, 'common_exportfile_supported_formats') +':',
              style: text_style),
          GCWText(
              text: supportedFileTypes.map((element) => element.name).toList().join(', '),
              style: text_style),
        ],
      ),
      []);
}

Future<Uri?> getAndValidateUri(String url) async {
  const _HTTP = 'http://';
  const _HTTPS = 'https://';

  if (url.startsWith(_HTTP) || url.startsWith(_HTTPS)) {
  } else {
    url = _HTTPS + url;
  }
  return Future<Uri?>.value(Uri.parse(url));
}

const _PROXY_SERVER  = 'https://corsproxy.io/?';
Future<Uint8ListText?> downloadFileAsync(GCWAsyncExecuterParameters? jobData) async {
  if (jobData?.parameters is! Uri) return null;

  SendPort? sendAsyncPort = jobData?.sendAsyncPort;
  Uri? uri = jobData!.parameters as Uri;

  var result = await _downloadWithStream(uri, sendAsyncPort);
  if (result.text.isNotEmpty) result = await _downloadWithProxyStream(uri, sendAsyncPort);
  if (result.text.isNotEmpty) result = await _downloadWithGet(uri, sendAsyncPort);
  if (result.text.isNotEmpty) result = await _downloadWithGetProxy(uri, sendAsyncPort);

  sendAsyncPort?.send(result);
  return Future.value(result);
}

Future<Uint8ListText> _downloadWithStream(Uri uri, SendPort? sendAsyncPort) async {
  int _total = 0;
  int _received = 0;
  List<int> _bytes = [];
  var result = Uint8ListText('', Uint8List.fromList(_bytes));
  var request = http.Request("GET", uri);
  var client = http.Client();

  try {
    await client
        .send(request)
        .timeout(const Duration(seconds: 10))
        .then<http.StreamedResponse?>((http.StreamedResponse response) async {
      if (response.statusCode != 200) {
        result = Uint8ListText('common_loadfile_exception_responsestatus', Uint8List(0));
      } else {
        _total = response.contentLength ?? 0;
        int progressStep = max(_total ~/ 100, 1);

        await for (final value in response.stream) {
          _bytes.addAll(value);

          if (_total != 0 &&
              sendAsyncPort != null &&
              (_received % progressStep > (_received + value.length) % progressStep)) {
            sendAsyncPort.send(DoubleText(PROGRESS, (_received + value.length) / _total));
          }
          _received += value.length;
        }
        if (_bytes.isEmpty) {
          result = Uint8ListText('common_loadfile_exception_nofile', Uint8List(0));
        } else {
          result = Uint8ListText('', Uint8List.fromList(_bytes));
        }
      }
      return response;
    });
  } on TimeoutException catch (_) {
    result = Uint8ListText('common_loadfile_exception_responsestatus', Uint8List(0));
  } catch (_) {
    result = Uint8ListText('common_loadfile_exception_nofile', Uint8List(0));
  }
  return result;
}

Future<Uint8ListText> _downloadWithGet(Uri uri, SendPort? sendAsyncPort) async {
  var result = Uint8ListText('',  Uint8List(0));
  var client = http.Client();

  try {
    var response = await client.get(uri);
    if (response.statusCode != 200) {
      result = Uint8ListText('common_loadfile_exception_responsestatus', Uint8List(0));
    } else {
      result = Uint8ListText('', response.bodyBytes);
    }
  } on TimeoutException catch (_) {
    result = Uint8ListText('common_loadfile_exception_responsestatus', Uint8List(0));
  } catch (_) {
    result = Uint8ListText('common_loadfile_exception_nofile', Uint8List(0));
  }
  return result;
}

Future<Uint8ListText> _downloadWithGetProxy(Uri uri, SendPort? sendAsyncPort) async {
  var proxyUri = Uri.parse(_PROXY_SERVER + uri.toString());

  return _downloadWithGet(proxyUri, sendAsyncPort);
}

Future<Uint8ListText> _downloadWithProxyStream(Uri uri, SendPort? sendAsyncPort) async {
  var proxyUri = Uri.parse(_PROXY_SERVER + uri.toString());

  return _downloadWithStream(proxyUri, sendAsyncPort);
}

/// Open File Picker dialog
/// Returns null if nothing was selected.
Future<GCWFile?> openFileExplorer({List<FileType>? allowedFileTypes}) async {
  try {
    var fileType = filePicker.FileType.any;
    List<String>? allowedExtensions;

    if (allowedFileTypes != null && allowedFileTypes.isNotEmpty) {
      allowedExtensions = fileExtensions(allowedFileTypes).toList();
      fileType = filePicker.FileType.custom;
    }

    var file = await filePicker.FilePicker.pickFile(type: fileType, allowedExtensions: allowedExtensions);

    if (file == null) return null;
    if (allowedFileTypes != null && allowedFileTypes.isNotEmpty) file = _filterFile(file, allowedFileTypes);

    if (file == null) return null;

    return await _getGCWFile(file);
  } catch (e) {}
  return null;
}

/// Open File Picker dialog
/// Returns null if nothing was selected.
Future<Iterable<Future<GCWFile?>>?> openFilesExplorer({List<FileType>? allowedFileTypes}) async {
  try {
    var fileType = filePicker.FileType.any;
    List<String>? allowedExtensions;

    if (allowedFileTypes != null && allowedFileTypes.isNotEmpty) {
      allowedExtensions = fileExtensions(allowedFileTypes).toList();
      fileType = filePicker.FileType.custom;
    }

    var files = await filePicker.FilePicker.pickFiles(type: fileType, allowedExtensions: allowedExtensions);

    if (allowedFileTypes != null && allowedFileTypes.isNotEmpty) files = _filterFiles(files, allowedFileTypes);

    if (files.isEmpty) return null;

    return files.map((file) => _getGCWFile(file));
  } catch (e) {}
  return null;
}

Future<GCWFile?> _getGCWFile(filePicker.PlatformFile file) async {
  var bytes = await _getFileData(file);
  var path = kIsWeb ? null : file.path;
  if (bytes == null) return null;

  return GCWFile(path: path, name: file.name, bytes: bytes);
}

Future<Uint8List?> _getFileData(filePicker.PlatformFile file) async {
  return kIsWeb
      ? file.readAsBytes()
      : (file.path == null)
      ? null
      : readByteDataFromFile(file.path!);
}

filePicker.PlatformFile? _filterFile(filePicker.PlatformFile file, List<FileType> allowedFileTypes) {
  var allowedExtensions = fileExtensions(allowedFileTypes);

  return allowedExtensions.contains(file.extension.toString().toLowerCase()) ? file : null;
}

List<filePicker.PlatformFile> _filterFiles(List<filePicker.PlatformFile> files, List<FileType> allowedFileTypes) {
  var allowedExtensions = fileExtensions(allowedFileTypes);

  return files.where((element) => allowedExtensions.contains(element.extension.toString().toLowerCase())).toList();
}