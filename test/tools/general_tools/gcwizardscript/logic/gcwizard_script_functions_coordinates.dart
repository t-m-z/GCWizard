part of 'gcwizard_scipt_test.dart';

String _convertTo_3 = '''SETLAT(52.345678)
SETLON(13.456789)
PRINT CONVERTTO(3)''';

String _convertTo_11 = '''SETLAT(52.345678)
SETLON(13.456789)
PRINT CONVERTTO(11)''';

String _convertFrom_3 = '''DIM C
LISTADD(C, 33)
LISTADD(C, "U")
LISTADD(C, 394878.89897400007)
LISTADD(C, 5800607.559253929)
CONVERTFROM(3, C)
PRINT GETLAT()
PRINT GETLON()''';

String _convertFrom_11 = '''DIM C
LISTADD(C, "JO62RI42TX51MB52")
CONVERTFROM(11, C)
PRINT GETLAT()
PRINT GETLON()''';

String _wgs84 = '''LAT = 52.47270
LON = 13.13836
K = WGS84(LAT, LON)
PRINT K''';
String _convertFrom_1 = '''DIM C
LISTADD(C, "N")
LISTADD(C, 52)
LISTADD(C, 29.73)
LISTADD(C, "E")
LISTADD(C, 13)
LISTADD(C, 24.957)
CONVERTFROM(1, C)
PRINT ROUND(GETLAT(), 5)
PRINT ROUND(GETLON(), 5)''';

String _convertFrom_1_south_west = '''DIM C
LISTADD(C, "S")
LISTADD(C, 52)
LISTADD(C, 30)
LISTADD(C, "W")
LISTADD(C, 13)
LISTADD(C, 15)
CONVERTFROM(1, C)
PRINT GETLAT()
PRINT GETLON()''';

String _convertFrom_1_wrong_count = '''DIM C
LISTADD(C, "N")
LISTADD(C, 52)
LISTADD(C, 30)
LISTADD(C, "E")
LISTADD(C, 13)
CONVERTFROM(1, C)''';

String _convertFrom_1_wrong_type = '''DIM C
LISTADD(C, 1)
LISTADD(C, 52)
LISTADD(C, 30)
LISTADD(C, "E")
LISTADD(C, 13)
LISTADD(C, 15)
CONVERTFROM(1, C)''';

String _convertFrom_2 = '''DIM C
LISTADD(C, "N")
LISTADD(C, 52)
LISTADD(C, 30)
LISTADD(C, 36)
LISTADD(C, "E")
LISTADD(C, 13)
LISTADD(C, 15)
LISTADD(C, 18.0)
CONVERTFROM(2, C)
PRINT ROUND(GETLAT(), 5)
PRINT ROUND(GETLON(), 5)''';

String _convertTo_1_rounding = '''SETLAT(52.9999999)
SETLON(13.4)
PRINT LISTGET(CONVERTTO(1), 0)''';

String _convertTo_2_rounding = '''SETLAT(52.99999999)
SETLON(13.4)
PRINT LISTGET(CONVERTTO(2), 0)''';

String _convertFrom_3_int = '''DIM C
LISTADD(C, 33)
LISTADD(C, "U")
LISTADD(C, 394879)
LISTADD(C, 5800608)
CONVERTFROM(3, C)
PRINT ROUND(GETLAT(), 5)
PRINT ROUND(GETLON(), 5)''';

String _convertFrom_3_wrong_count = '''DIM C
LISTADD(C, 33)
CONVERTFROM(3, C)''';

String _convertTo_6_7 = '''SETLAT(46.9)
SETLON(7.4)
PRINT CONVERTTO(6)
PRINT CONVERTTO(7)''';

String _convertFrom_6 = '''DIM C
LISTADD(C, 597056)
LISTADD(C, 194322)
CONVERTFROM(6, C)
PRINT ROUND(GETLAT(), 4)
PRINT ROUND(GETLON(), 4)''';

String _convertFrom_7 = '''DIM C
LISTADD(C, 2597056)
LISTADD(C, 1194322)
CONVERTFROM(7, C)
PRINT ROUND(GETLAT(), 4)
PRINT ROUND(GETLON(), 4)''';

String _convertFrom_904_int = '''DIM C
LISTADD(C, 4595000)
LISTADD(C, 5820000)
CONVERTFROM(904, C)
PRINT ROUND(GETLAT(), 4)''';

String _convertTo_12 = '''SETLAT(52.5)
SETLON(13.4)
PRINT LISTGET(CONVERTTO(12), 0)''';

String _convertFrom_1414_int = '''DIM C
LISTADD(C, 8800)
LISTADD(C, 5370)
CONVERTFROM(1414, C)
PRINT ROUND(GETLAT(), 4)''';

String _convertFrom_15_number = '''DIM C
LISTADD(C, 123)
CONVERTFROM(15, C)''';

String _convertFrom_15_invalid = '''DIM C
LISTADD(C, "!!")
CONVERTFROM(15, C)''';

String _convertTo_20 = '''SETLAT(52.5)
SETLON(13.4)
Q = CONVERTTO(20)
PRINT LISTGET(Q, 0)
PRINT LISTGET(Q, 1)''';

String _convertFrom_20_list = '''SETLAT(52.5)
SETLON(13.4)
Q = CONVERTTO(20)
DIM C
LISTADD(C, LISTGET(Q, 1))
SETLAT(0.0)
SETLON(0.0)
CONVERTFROM(20, C)
PRINT ROUND(GETLAT(), 4)
PRINT ROUND(GETLON(), 4)''';

String _convertFrom_20_string = '''DIM C
LISTADD(C, "1202102332")
CONVERTFROM(20, C)
PRINT ROUND(GETLAT(), 1)''';

String _convertFrom_20_invalid = '''DIM C
LISTADD(C, "1204")
CONVERTFROM(20, C)''';

String _convertTo_2302 = '''SETLAT(52.345678)
SETLON(13.456789)
PRINT CONVERTTO(2302)''';

String _convertFrom_2302 = '''SETLAT(52.345678)
SETLON(13.456789)
M = CONVERTTO(2302)
DIM C
LISTADD(C, LISTGET(M, 1))
LISTADD(C, LISTGET(M, 2))
LISTADD(C, LISTGET(M, 3))
LISTADD(C, LISTGET(M, 4))
SETLAT(0.0)
SETLON(0.0)
CONVERTFROM(2302, C)
PRINT ROUND(GETLAT(), 4)
PRINT ROUND(GETLON(), 4)''';

String _convertFrom_invalid_source = '''DIM C
CONVERTFROM("x", C)''';

String _convertFrom_unknown_format = '''DIM C
CONVERTFROM(99, C)''';

// ignore: unused_element
List<Map<String, Object?>> _inputsCoordinatesToExpected = [

  {'code' : 'print BEARING(x, 13.678, 52.123, 11.534)', 'expectedOutput' : '358.3236011961208'},
  {'code' : 'print BEARING(54.123, 52.123, 11.534)', 'expectedOutput' : '', 'error': 'gcwizard_script_syntax_error_invalid_number_of_parameters'},
  {'code' : 'print BEARING(54.123, 13.678, 52.123, 11.534, 34.45)', 'expectedOutput' : '', 'error': 'gcwizard_script_unbalanced_parentheses'},
  {'code' : 'print BEARING(54.123, 13.678, 52.123, 11.534)', 'expectedOutput' : '213.67867248109647'},

  {'code' : 'print DISTANCE(x, 13.678, 52.123, 11.534)', 'expectedOutput' : '5780521.806478069'},
  {'code' : 'print DISTANCE(54.123, 52.123, 11.534)', 'expectedOutput' : '', 'error': 'gcwizard_script_syntax_error_invalid_number_of_parameters'},
  {'code' : 'print DISTANCE(54.123, 13.678, 52.123, 11.534, 34.45)', 'expectedOutput' : '', 'error': 'gcwizard_script_unbalanced_parentheses'},
  {'code' : 'print DISTANCE(54.123, 13.678, 52.123, 11.534)', 'expectedOutput' : '264815.84563546535'},

  {'code' : 'PROJECTION(x, 13.678, 52.123)', 'expectedOutput' : '', 'error': 'gcwizard_script_syntax_error_invalid_number_of_parameters'},
  {'code' : 'PROJECTION(54.123, 52.123, 11.534)', 'expectedOutput' : '', 'error': 'gcwizard_script_syntax_error_invalid_number_of_parameters'},
  {'code' : 'PROJECTION(54.123, 13.678, 52.123, 11.534, 34.45)', 'expectedOutput' : '', 'error': 'gcwizard_script_unbalanced_parentheses'},
  {'code' : 'PROJECTION(54.123, 13.678, 52.123, 11.534)', 'expectedOutput' : ''},
  {'code' : 'PROJECTION(54.123, 13.678, "A",11.534)', 'expectedOutput' : '', 'error': 'gcwizard_script_casting_error'},

  {'code' : 'print DECTODMM()', 'expectedOutput' : '', 'error': 'gcwizard_script_syntax_error'},
  {'code' : 'print DECTODMM(x)', 'expectedOutput' : '0° 0.000\''},
  {'code' : 'print DECTODMM(0)', 'expectedOutput' : '0° 0.000\''},
  {'code' : 'print DECTODMM(54.123)', 'expectedOutput' : '54° 7.380\''},
  {'code' : 'print DECTODMM(54.123, 1)', 'expectedOutput' : '54° 7.380\'', 'error' : 'gcwizard_script_unbalanced_parentheses'},

  {'code' : 'print DECTODMS()', 'expectedOutput' : '', 'error': 'gcwizard_script_syntax_error'},
  {'code' : 'print DECTODMS(x)', 'expectedOutput' : '0° 0\' 0.000"'},
  {'code' : 'print DECTODMS(0)', 'expectedOutput' : '0° 0\' 0.000"'},
  {'code' : 'print DECTODMS(54.123)', 'expectedOutput' : '54° 7\' 22.800"'},
  {'code' : 'print DECTODMS(54.123, 1)', 'expectedOutput' : '54° 7\' 22.800"', 'error' : 'gcwizard_script_unbalanced_parentheses'},

  {'code' : 'print DMMTODEC()', 'expectedOutput' : '', 'error': 'gcwizard_script_syntax_error'},
  {'code' : 'print DMMTODEC(x)', 'expectedOutput' : '', 'error': 'gcwizard_script_syntax_error_invalid_number_of_parameters'},
  {'code' : 'print DMMTODEC(0)', 'expectedOutput' : '', 'error': 'gcwizard_script_syntax_error_invalid_number_of_parameters'},
  {'code' : 'print DMMTODEC(54.123)', 'expectedOutput' : '', 'error': 'gcwizard_script_syntax_error_invalid_number_of_parameters'},
  {'code' : 'print DMMTODEC(54.123, 12)', 'expectedOutput' : '0.0', 'error': 'gcwizard_script_casting_error'},
  {'code' : 'print DMMTODEC(54.123, 12.456)', 'expectedOutput' : '0.0', 'error': 'gcwizard_script_casting_error'},
  {'code' : 'print DMMTODEC(54, 12)', 'expectedOutput' : '54.2'},
  {'code' : 'print DMMTODEC(54, 12.456)', 'expectedOutput' : '54.2076'},

  {'code' : 'print DMSTODEC()', 'expectedOutput' : '', 'error': 'gcwizard_script_syntax_error'},
  {'code' : 'print DMSTODEC(x)', 'expectedOutput' : '', 'error': 'gcwizard_script_syntax_error_invalid_number_of_parameters'},
  {'code' : 'print DMSTODEC(0)', 'expectedOutput' : '', 'error': 'gcwizard_script_syntax_error_invalid_number_of_parameters'},
  {'code' : 'print DMSTODEC(54.123)', 'expectedOutput' : '', 'error': 'gcwizard_script_syntax_error_invalid_number_of_parameters'},
  {'code' : 'print DMSTODEC(54.123, 1, 3)', 'expectedOutput' : '0.0', 'error': 'gcwizard_script_casting_error'},
  {'code' : 'print DMSTODEC(54, 1, 3)', 'expectedOutput' : '54.0175'},
  {'code' : 'print DMSTODEC(54, 1, 3.0)', 'expectedOutput' : '54.0175'},

  {'code' : _convertTo_3, 'expectedOutput' : '[33U 394878.89897400007 5800607.559253929, 33, U, 394878.89897400007, 5800607.559253929]'},
  {'code' : _convertTo_11, 'expectedOutput' : '[JO62RI42TX51MB52]'},

  {'code' : _convertFrom_3, 'expectedOutput' : '52.34567800325836\n13.456788999833897'},
  {'code' : _convertFrom_11, 'expectedOutput' : '52.34567795138889\n13.456788917824042'},

  {'code' : _wgs84, 'expectedOutput' : 'N 52° 28.362\'\n'
      'E 013° 08.3016\''},
  {'code' : _convertFrom_1, 'expectedOutput' : '52.4955\n13.41595'},
  {'code' : _convertFrom_1_south_west, 'expectedOutput' : '-52.5\n-13.25'},
  {'code' : _convertFrom_1_wrong_count, 'expectedOutput' : '', 'error': 'gcwizard_script_syntax_error_invalid_number_of_parameters'},
  {'code' : _convertFrom_1_wrong_type, 'expectedOutput' : '', 'error': 'gcwizard_script_casting_error'},
  {'code' : _convertFrom_2, 'expectedOutput' : '52.51\n13.255'},
  {'code' : _convertTo_1_rounding, 'expectedOutput' : 'N 53° 0.000\' E 13° 24.000\''},
  {'code' : _convertTo_2_rounding, 'expectedOutput' : 'N 53° 0\' 0.000" E 13° 24\' 0.000"'},
  {'code' : _convertFrom_3_int, 'expectedOutput' : '52.34568\n13.45679'},
  {'code' : _convertFrom_3_wrong_count, 'expectedOutput' : '', 'error': 'gcwizard_script_syntax_error_invalid_number_of_parameters'},
  {'code' : _convertTo_6_7, 'expectedOutput' : '[597056.2028125188 194321.876475976, 597056.2028125188, 194321.876475976]\n[2597056.202812519 1194321.876475976, 2597056.202812519, 1194321.876475976]'},
  {'code' : _convertFrom_6, 'expectedOutput' : '46.9\n7.4'},
  {'code' : _convertFrom_7, 'expectedOutput' : '46.9\n7.4'},
  {'code' : _convertFrom_904_int, 'expectedOutput' : '52.5049'},
  {'code' : _convertTo_12, 'expectedOutput' : '6891041.723891588 1491681.1766298658'},
  {'code' : _convertFrom_1414_int, 'expectedOutput' : '52.563'},
  {'code' : _convertFrom_15_number, 'expectedOutput' : '', 'error': 'gcwizard_script_casting_error'},
  {'code' : _convertFrom_15_invalid, 'expectedOutput' : '', 'error': 'gcwizard_script_syntax_error_invalid_coordinate_format'},
  {'code' : _convertTo_20, 'expectedOutput' : '1 2 0 2 1 0 2 3 3 2 2 2 2 1 3 1 2 3 1 2 2 1 2 1 0 1 0 0 0 0 3 1 0 0 1 0 2 0 2 0\n[1, 2, 0, 2, 1, 0, 2, 3, 3, 2, 2, 2, 2, 1, 3, 1, 2, 3, 1, 2, 2, 1, 2, 1, 0, 1, 0, 0, 0, 0, 3, 1, 0, 0, 1, 0, 2, 0, 2, 0]'},
  {'code' : _convertFrom_20_list, 'expectedOutput' : '52.5\n13.4'},
  {'code' : _convertFrom_20_string, 'expectedOutput' : '52.7'},
  {'code' : _convertFrom_20_invalid, 'expectedOutput' : '', 'error': 'gcwizard_script_casting_error'},
  {'code' : _convertTo_2302, 'expectedOutput' : '[VJMN4.69FN AAA VJMN4.69FN 532, VJMN4.69FN, AAA, VJMN4.69FN, 532]'},
  {'code' : _convertFrom_2302, 'expectedOutput' : '52.3457\n13.4568'},
  {'code' : _convertFrom_invalid_source, 'expectedOutput' : '', 'error': 'gcwizard_script_casting_error'},
  {'code' : _convertFrom_unknown_format, 'expectedOutput' : '', 'error': 'gcwizard_script_syntax_error_invalid_coordinate_format'},

  {'code' : 'SETLAT(52)\nPRINT GETLAT()', 'expectedOutput' : '52.0'},
  {'code' : 'SETLON(13)\nPRINT GETLON()', 'expectedOutput' : '13.0'},
  {'code' : 'SETLON(200.0)\nPRINT GETLON()', 'expectedOutput' : '', 'error': 'gcwizard_script_invalid_lon'},
  {'code' : 'PRINT WGS84(52, 13)', 'expectedOutput' : 'N 52° 00.000\'\nE 013° 00.000\''},
  {'code' : 'PRINT ROUND(DISTANCE(54, 13, 52, 11), 3)', 'expectedOutput' : '259914.307'},
  {'code' : 'PRINT ROUND(BEARING(54, 13, 52, 11), 6)', 'expectedOutput' : '211.904512'},
  {'code' : 'PRINT DECTODMM(54)', 'expectedOutput' : '54° 0.000\''},
  {'code' : 'PRINT DMMTODMS(54, 12)', 'expectedOutput' : '54° 12\' 0.000"'},
  {'code' : 'PRINT DMSTODMM(54, 7, 22)', 'expectedOutput' : '54° 7.367\''},
  {'code' : 'CENTERTWOPOINTS(52, 13, 54, 13)\nPRINT ROUND(GETLAT(), 4)', 'expectedOutput' : '53.0001'},
  {'code' : 'PRINT DECTODMM(-52.5)', 'expectedOutput' : '-52° 30.000\''},
  {'code' : 'PRINT DECTODMS(-52.5)', 'expectedOutput' : '-52° 30\' 0.000"'},
  {'code' : 'PRINT DECTODMM(54.9999999)', 'expectedOutput' : '55° 0.000\''},
  {'code' : 'PRINT DECTODMS(54.0166666666)', 'expectedOutput' : '54° 1\' 0.000"'},
  {'code' : 'PRINT DECTODMS(54.99999999)', 'expectedOutput' : '55° 0\' 0.000"'},
  {'code' : 'PRINT DMMTODEC(-52, 30)', 'expectedOutput' : '-52.5'},
  {'code' : 'PRINT DMSTODEC(-52, 30, 0)', 'expectedOutput' : '-52.5'},
  {'code' : 'PRINT DMSTODEC(0, -30, 0)', 'expectedOutput' : '-0.5'},
  {'code' : 'PRINT DMMTODEC(52, 75)', 'expectedOutput' : '0.0', 'error': 'gcwizard_script_range_error'},
  {'code' : 'PRINT DMSTODEC(52, 30, 60)', 'expectedOutput' : '0.0', 'error': 'gcwizard_script_range_error'},
  {'code' : 'PRINT DMMTODMS(-52, 30)', 'expectedOutput' : '-52° 30\' 0.000"'},
  {'code' : 'PRINT DMSTODMM(-52, 30, 30)', 'expectedOutput' : '-52° 30.500\''},
  {'code' : 'PRINT DMMTODMS(52, 75)', 'expectedOutput' : '', 'error': 'gcwizard_script_range_error'},

  {'code' : 'PRINT WGS84(95.0, 13.0)', 'expectedOutput' : '', 'error': 'gcwizard_script_invalid_lat'},
  {'code' : 'PRINT WGS84(52.0, 190.0)', 'expectedOutput' : '', 'error': 'gcwizard_script_invalid_lon'},
  {'code' : 'PRINT DISTANCE(95.0, 13.0, 52.0, 13.0)', 'expectedOutput' : '0.0', 'error': 'gcwizard_script_invalid_lat'},
  {'code' : 'PRINT BEARING(52.0, 13.0, 52.0, 200.0)', 'expectedOutput' : '0.0', 'error': 'gcwizard_script_invalid_lon'},
  {'code' : 'PROJECTION(95.0, 13.0, 1000, 90)', 'expectedOutput' : '', 'error': 'gcwizard_script_invalid_lat'},
  {'code' : 'CENTERTWOPOINTS(52.0, 13.0, 95.0, 13.0)', 'expectedOutput' : '', 'error': 'gcwizard_script_invalid_lat'},

  {'code' : 'CENTERTHREEPOINTS(52.0, 13.0, 53.0, 13.0, 52.0, 14.0)\nPRINT ROUND(GETLAT(), 5)\nPRINT ROUND(GETLON(), 5)', 'expectedOutput' : '52.49896\n13.5'},
  {'code' : 'CENTERTHREEPOINTS(52.0, 13.0, 52.1, 13.2, 52.2, 13.0)\nPRINT ROUND(GETLAT(), 5)\nPRINT ROUND(GETLON(), 5)', 'expectedOutput' : '52.1\n13.03408'},
  {'code' : 'CENTERTHREEPOINTS(52.0, 13.0, 52.0, 13.0, 52.0, 13.0)\nPRINT GETLAT()\nPRINT GETLON()', 'expectedOutput' : '52.0\n13.0'},
  {'code' : 'CENTERTHREEPOINTS(52.0, 13.0, 52.0, 13.0, 54.0, 13.0)\nPRINT ROUND(GETLAT(), 3)\nPRINT ROUND(GETLON(), 3)', 'expectedOutput' : '53.0\n13.0'},
  {'code' : 'CENTERTHREEPOINTS(52.0, 13.0, 53.0, 13.0, 95.0, 14.0)', 'expectedOutput' : '', 'error': 'gcwizard_script_invalid_lat'},
];