import 'package:what3words/what3words.dart';
import 'package:latlong2/latlong.dart';

import 'package:gc_wizard/common_widgets/async_executer/gcw_async_executer_parameters.dart';
import 'package:gc_wizard/tools/coords/_common/logic/coordinate_format_constants.dart';

part 'package:gc_wizard/tools/coords/what3words/logic/w3w_classes.dart';
part 'package:gc_wizard/tools/coords/what3words/logic/w3w_const.dart';

String _convertLanguageFromFormatKey(CoordinateFormatKey formatKey) {
  switch (formatKey) {
    case CoordinateFormatKey.WHAT3WORDS_DE:
      return 'de';
    case CoordinateFormatKey.WHAT3WORDS_EN:
      return 'en';
    case CoordinateFormatKey.WHAT3WORDS_FR:
      return 'fr';
    case CoordinateFormatKey.WHAT3WORDS_ZH:
      return 'zh';
    case CoordinateFormatKey.WHAT3WORDS_DK:
      return 'da';
    case CoordinateFormatKey.WHAT3WORDS_NL:
      return 'nl';
    case CoordinateFormatKey.WHAT3WORDS_IT:
      return 'it';
    case CoordinateFormatKey.WHAT3WORDS_JA:
      return 'ja';
    case CoordinateFormatKey.WHAT3WORDS_KO:
      return 'ko';
    case CoordinateFormatKey.WHAT3WORDS_PL:
      return 'pl';
    case CoordinateFormatKey.WHAT3WORDS_RU:
      return 'ru';
    case CoordinateFormatKey.WHAT3WORDS_SP:
      return 'sp';
    case CoordinateFormatKey.WHAT3WORDS_CZ:
      return 'cs';
    default:
      return 'en';
  }
}

W3WResults _decodeData(Map<String, dynamic> decodedData) {

    double sw_lat =
    double.parse(decodedData['square']['southwest']['lat'].toString());
    double sw_lon =
    double.parse(decodedData['square']['southwest']['lng'].toString());
    double ne_lat =
    double.parse(decodedData['square']['northeast']['lat'].toString());
    double ne_lon =
    double.parse(decodedData['square']['northeast']['lng'].toString());
    double ct_lat = double.parse(decodedData['coordinates']['lat'].toString());
    double ct_lon = double.parse(decodedData['coordinates']['lng'].toString());
    return W3WResults(
      statusCode: 200,
      errorCode: '',
      errorMessage: '',
      country: decodedData['country'].toString(),
      nearestPlace: decodedData['nearestPlace'].toString(),
      square_sw: LatLng(sw_lat, sw_lon),
      square_ne: LatLng(ne_lat, ne_lon),
      coordinates: LatLng(ct_lat, ct_lon),
      words: decodedData['words'].toString(),
      map: decodedData['map'].toString(),
      locale: decodedData['locale'].toString(),
      language: decodedData['language'].toString(),
      suggestions: [],
    );

}

Future<W3WResults> convertLatLonFromW3Wasync(
    GCWAsyncExecuterParameters? jobData) async {
  if (jobData?.parameters is! LatLngFromW3WJobData) {
    return Future.value(W3WRESULTS_EMPTY);
  }

  var buildLatLonjob = jobData!.parameters as LatLngFromW3WJobData;

  var api = What3WordsV3(buildLatLonjob.APIKey);

  var coordinates =
      await api.convertToCoordinates(buildLatLonjob.words).execute();

  var output = W3WRESULTS_EMPTY;

  if (coordinates.isSuccessful()) {
    output = _decodeData(coordinates.data()!.toJson());
  } else {
    var error = coordinates.error();

    output =  W3WResults(
      statusCode: 500,
      errorCode: error!.code,
      errorMessage: error.message!,
      country: '',
      nearestPlace: '',
      square_sw: LatLng(0, 0),
      square_ne: LatLng(0, 0),
      coordinates: LatLng(0, 0),
      words: '',
      map: '',
      locale: '',
      language: '',
      suggestions: [],
    );
  }

  jobData.sendAsyncPort?.send(output);

  return output;
}

Future<W3WResults> convertW3WFromLatLngAsync(
    GCWAsyncExecuterParameters? jobData) async {
  if (jobData?.parameters is! W3WFromLatLngJobData) {
    return Future.value(W3WRESULTS_EMPTY);
  }

  var buildW3Wjob = jobData!.parameters as W3WFromLatLngJobData;

  var api = What3WordsV3(buildW3Wjob.APIKey);

  var words = await api
      .convertTo3wa(Coordinates(51.508344, -0.12549900))
      .language(_convertLanguageFromFormatKey(buildW3Wjob.language))
      .execute();

  var output = W3WRESULTS_EMPTY;

  if (words.isSuccessful()) {
    output = _decodeData(words.data()!.toJson());
  } else {
    var error = words.error();

    output =  W3WResults(
      statusCode: 500,
      errorCode: error!.code,
      errorMessage: error.message!,
      country: '',
      nearestPlace: '',
      square_sw: LatLng(0, 0),
      square_ne: LatLng(0, 0),
      coordinates: LatLng(0, 0),
      words: '',
      map: '',
      locale: '',
      language: '',
      suggestions: [],
    );
  }

  jobData.sendAsyncPort?.send(output);

  return output;
}
