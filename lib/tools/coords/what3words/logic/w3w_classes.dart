part of 'package:gc_wizard/tools/coords/what3words/logic/w3w.dart';

class LatLngFromW3WJobData {
  final String words;
  final String APIKey;

  LatLngFromW3WJobData(this.words, this.APIKey);
}

class W3WFromLatLngJobData {
  final LatLng coordinates;
  final CoordinateFormatKey language;
  final String APIKey;

  W3WFromLatLngJobData(this.coordinates, this.language, this.APIKey);
}

class W3WSuggestion {
  final String country;
  final String nearestPlace;
  final String words;
  final String distanceToFocusKm;
  final String rank;
  final String language;
  final String locale;

  W3WSuggestion(
      {required this.country,
        required this.nearestPlace,
        required this.words,
        required this.distanceToFocusKm,
        required this.rank,
        required this.language,
        required this.locale});
}

class W3WResults {
  final int statusCode;
  final String errorCode;
  final String errorMessage;
  final String country;
  final String nearestPlace;
  final LatLng square_sw;
  final LatLng square_ne;
  final LatLng coordinates;
  final String words;
  final String map;
  final String locale;
  final String language;
  final List<W3WSuggestion> suggestions;

  W3WResults({
    required this.statusCode,
    required this.errorCode,
    required this.errorMessage,
    required this.country,
    required this.nearestPlace,
    required this.square_sw,
    required this.square_ne,
    required this.words,
    required this.coordinates,
    required this.map,
    required this.locale,
    required this.language,
    required this.suggestions,
  });
}