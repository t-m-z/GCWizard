import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:gc_wizard/application/_common/gcw_package_info.dart';
import 'package:gc_wizard/application/category_views/favorites.dart';
import 'package:gc_wizard/application/category_views/gcc/gcc_view.dart';
import 'package:gc_wizard/application/category_views/links/link_view.dart';
import 'package:gc_wizard/application/category_views/mopsos/mopsos_view.dart';
import 'package:gc_wizard/application/category_views/selector_lists/babylon_numbers_selection.dart';
import 'package:gc_wizard/application/category_views/selector_lists/base_selection.dart';
import 'package:gc_wizard/application/category_views/selector_lists/bcd_selection.dart';
import 'package:gc_wizard/application/category_views/selector_lists/beaufort_selection.dart';
import 'package:gc_wizard/application/category_views/selector_lists/braille_selection.dart';
import 'package:gc_wizard/application/category_views/selector_lists/checkdigits/checkdigits_selection.dart';
import 'package:gc_wizard/application/category_views/selector_lists/cistercian_numbers_selection.dart';
import 'package:gc_wizard/application/category_views/selector_lists/coords_selection.dart';
import 'package:gc_wizard/application/category_views/selector_lists/cryptography_selection.dart';
import 'package:gc_wizard/application/category_views/selector_lists/e_selection.dart';
import 'package:gc_wizard/application/category_views/selector_lists/easter_selection.dart';
import 'package:gc_wizard/application/category_views/selector_lists/games_selection.dart';
import 'package:gc_wizard/application/category_views/selector_lists/general_codebreakers_selection.dart';
import 'package:gc_wizard/application/category_views/selector_lists/hash_selection.dart';
import 'package:gc_wizard/application/category_views/selector_lists/icecodes_selection.dart';
import 'package:gc_wizard/application/category_views/selector_lists/imagesandfiles_selection.dart';
import 'package:gc_wizard/application/category_views/selector_lists/keyboard_selection.dart';
import 'package:gc_wizard/application/category_views/selector_lists/maya_calendar_selection.dart';
import 'package:gc_wizard/application/category_views/selector_lists/maya_numbers_selection.dart';
import 'package:gc_wizard/application/category_views/selector_lists/miscellaneous_selection.dart';
import 'package:gc_wizard/application/category_views/selector_lists/morse_selection.dart';
import 'package:gc_wizard/application/category_views/selector_lists/number_sequences/numbersequence_selection.dart';
import 'package:gc_wizard/application/category_views/selector_lists/numeral_words_selection.dart';
import 'package:gc_wizard/application/category_views/selector_lists/phi_selection.dart';
import 'package:gc_wizard/application/category_views/selector_lists/pi_selection.dart';
import 'package:gc_wizard/application/category_views/selector_lists/predator_selection.dart';
import 'package:gc_wizard/application/category_views/selector_lists/primes_selection.dart';
import 'package:gc_wizard/application/category_views/selector_lists/resistor_selection.dart';
import 'package:gc_wizard/application/category_views/selector_lists/rsa_selection.dart';
import 'package:gc_wizard/application/category_views/selector_lists/scienceandtechnology_selection.dart';
import 'package:gc_wizard/application/category_views/selector_lists/scrabble_selection.dart';
import 'package:gc_wizard/application/category_views/selector_lists/shadoks_selection.dart';
import 'package:gc_wizard/application/category_views/selector_lists/silverratio_selection.dart';
import 'package:gc_wizard/application/category_views/selector_lists/sqrt2_selection.dart';
import 'package:gc_wizard/application/category_views/selector_lists/sqrt3_selection.dart';
import 'package:gc_wizard/application/category_views/selector_lists/sqrt5_selection.dart';
import 'package:gc_wizard/application/category_views/selector_lists/symbol_table_selection.dart';
import 'package:gc_wizard/application/category_views/selector_lists/teletypewriter_selection.dart';
import 'package:gc_wizard/application/category_views/selector_lists/tomtom_selection.dart';
import 'package:gc_wizard/application/category_views/selector_lists/uic_wagoncode_selection.dart';
import 'package:gc_wizard/application/category_views/selector_lists/vanity_selection.dart';
import 'package:gc_wizard/application/category_views/selector_lists/wherigo_urwigo_selection.dart';
import 'package:gc_wizard/application/category_views/start_view.dart';
import 'package:gc_wizard/application/category_views/tabs.dart';
import 'package:gc_wizard/application/category_views/tools_view.dart';
import 'package:gc_wizard/application/i18n/logic/app_localizations.dart';
import 'package:gc_wizard/application/main_menu/changelog.dart';
import 'package:gc_wizard/application/main_menu/main_menu.dart';
import 'package:gc_wizard/application/navigation/no_animation_material_page_route.dart';
import 'package:gc_wizard/application/registry.dart';
import 'package:gc_wizard/application/searchstrings/logic/search_strings.dart';
import 'package:gc_wizard/application/settings/logic/preferences.dart';
import 'package:gc_wizard/application/theme/theme.dart';
import 'package:gc_wizard/application/theme/theme_colors.dart';
import 'package:gc_wizard/application/tools/logic/tool_usage.dart';
import 'package:gc_wizard/application/tools/widget/gcw_tool.dart';
import 'package:gc_wizard/application/tools/widget/gcw_toolcardlist.dart';
import 'package:gc_wizard/application/tools/widget/gcw_toollist.dart';
import 'package:gc_wizard/application/tools/widget/gcw_toolsearchfield.dart';
import 'package:gc_wizard/application/webapi/deeplinks/deeplinks.dart';
import 'package:gc_wizard/common_widgets/dialogs/gcw_dialog.dart';
import 'package:gc_wizard/common_widgets/gcw_web_statefulwidget.dart';
import 'package:gc_wizard/tools/coords/antipodes/widget/antipodes.dart';
import 'package:gc_wizard/tools/coords/centerpoint/center_three_points/widget/center_three_points.dart';
import 'package:gc_wizard/tools/coords/centerpoint/center_two_points/widget/center_two_points.dart';
import 'package:gc_wizard/tools/coords/centroid/centroid_arithmetic_mean/widget/centroid_arithmetic_mean.dart';
import 'package:gc_wizard/tools/coords/centroid/centroid_center_of_gravity/widget/centroid_center_of_gravity.dart';
import 'package:gc_wizard/tools/coords/coordinate_averaging/widget/coordinate_averaging.dart';
import 'package:gc_wizard/tools/coords/cross_bearing/widget/cross_bearing.dart';
import 'package:gc_wizard/tools/coords/distance_and_bearing/widget/distancebearing_geodetic.dart';
import 'package:gc_wizard/tools/coords/ellipsoid_transform/widget/ellipsoid_transform.dart';
import 'package:gc_wizard/tools/coords/equilateral_triangle/widget/equilateral_triangle.dart';
import 'package:gc_wizard/tools/coords/format_converter/widget/format_converter.dart';
import 'package:gc_wizard/tools/coords/geohashing/widget/geohashing.dart';
import 'package:gc_wizard/tools/coords/intersect_bearing_and_circle/widget/intersect_bearing_and_circle.dart';
import 'package:gc_wizard/tools/coords/intersect_lines/intersect_bearings/widget/intersect_bearings.dart';
import 'package:gc_wizard/tools/coords/intersect_lines/intersect_four_points/widget/intersect_four_points.dart';
import 'package:gc_wizard/tools/coords/intersect_three_circles/widget/intersect_three_circles.dart';
import 'package:gc_wizard/tools/coords/intersect_two_circles/widget/intersect_two_circles.dart';
import 'package:gc_wizard/tools/coords/intersection/widget/intersection.dart';
import 'package:gc_wizard/tools/coords/map_view/widget/map_view.dart';
import 'package:gc_wizard/tools/coords/orthogonal_projection/widget/orthogonal_projection_bearing.dart';
import 'package:gc_wizard/tools/coords/orthogonal_projection/widget/orthogonal_projection_twopoints.dart';
import 'package:gc_wizard/tools/coords/resection/widget/resection.dart';
import 'package:gc_wizard/tools/coords/rhumb_line/widget/rhumbline_distancebearing.dart';
import 'package:gc_wizard/tools/coords/rhumb_line/widget/rhumbline_waypoint_projection.dart';
import 'package:gc_wizard/tools/coords/triangles/area/widget/ellipsoidtriangle_area.dart';
import 'package:gc_wizard/tools/coords/triangles/circles/circumcircle/widget/circumcircle.dart';
import 'package:gc_wizard/tools/coords/triangles/circles/excircles/widget/ellipsoidtriangle_excircles.dart';
import 'package:gc_wizard/tools/coords/triangles/circles/incircle/widget/ellipsoidtriangle_incircle.dart';
import 'package:gc_wizard/tools/coords/triangles/medians/widget/ellipsoidtriangle_medians.dart';
import 'package:gc_wizard/tools/coords/triangles/special_points/centerofgravity/widget/ellipsoidtriangle_centerofgravity.dart';
import 'package:gc_wizard/tools/coords/triangles/special_points/gergonne/widget/ellipsoidtriangle_gergonne.dart';
import 'package:gc_wizard/tools/coords/triangles/special_points/napoleon/widget/ellipsoidtriangle_napoleon.dart';
import 'package:gc_wizard/tools/coords/triangles/special_points/orthocenter/widget/ellipsoidtriangle_orthocenter.dart';
import 'package:gc_wizard/tools/coords/variable_coordinate/widget/variable_coordinate_formulas.dart';
import 'package:gc_wizard/tools/coords/waypoint_projection/widget/waypoint_projection_geodetic.dart';
import 'package:gc_wizard/tools/crypto_and_encodings/abaddon/widget/abaddon.dart';
import 'package:gc_wizard/tools/crypto_and_encodings/adfgvx/widget/adfgvx.dart';
import 'package:gc_wizard/tools/crypto_and_encodings/affine/widget/affine.dart';
import 'package:gc_wizard/tools/crypto_and_encodings/alphabet_values/widget/alphabet_values.dart';
import 'package:gc_wizard/tools/crypto_and_encodings/amsco/widget/amsco.dart';
import 'package:gc_wizard/tools/crypto_and_encodings/atbash/widget/atbash.dart';
import 'package:gc_wizard/tools/crypto_and_encodings/autokey/widget/autokey.dart';
import 'package:gc_wizard/tools/crypto_and_encodings/avemaria/widget/avemaria.dart';
import 'package:gc_wizard/tools/crypto_and_encodings/bacon/widget/bacon.dart';
import 'package:gc_wizard/tools/crypto_and_encodings/bacon/widget/bacon_analyze.dart';
import 'package:gc_wizard/tools/crypto_and_encodings/battleship/widget/battleship.dart';
import 'package:gc_wizard/tools/crypto_and_encodings/beghilos/widget/beghilos.dart';
import 'package:gc_wizard/tools/crypto_and_encodings/bifid/widget/bifid.dart';
import 'package:gc_wizard/tools/crypto_and_encodings/book_cipher/widget/book_cipher.dart';
import 'package:gc_wizard/tools/crypto_and_encodings/bundeswehr_talkingboard/bundeswehr_auth/widget/bundeswehr_auth.dart';
import 'package:gc_wizard/tools/crypto_and_encodings/bundeswehr_talkingboard/bundeswehr_code/widget/bundeswehr_code.dart';
import 'package:gc_wizard/tools/crypto_and_encodings/burrows_wheeler/widget/burrows_wheeler.dart';
import 'package:gc_wizard/tools/crypto_and_encodings/caesar/widget/caesar.dart';
import 'package:gc_wizard/tools/crypto_and_encodings/chao/widget/chao.dart';
import 'package:gc_wizard/tools/crypto_and_encodings/charsets/ascii_values/widget/ascii_values.dart';
import 'package:gc_wizard/tools/crypto_and_encodings/cipher_wheel/widget/cipher_wheel.dart';
import 'package:gc_wizard/tools/crypto_and_encodings/crypto_postcards/widget/crypto_postcards.dart';
import 'package:gc_wizard/tools/crypto_and_encodings/echo/widget/echo.dart';
import 'package:gc_wizard/tools/crypto_and_encodings/enclosed_areas/widget/enclosed_areas.dart';
import 'package:gc_wizard/tools/crypto_and_encodings/enigma/widget/enigma.dart';
import 'package:gc_wizard/tools/crypto_and_encodings/esoteric_programming_languages/beatnik_language/widget/beatnik_language.dart';
import 'package:gc_wizard/tools/crypto_and_encodings/esoteric_programming_languages/befunge/widget/befunge.dart';
import 'package:gc_wizard/tools/crypto_and_encodings/esoteric_programming_languages/brainfk/widget/brainfk.dart';
import 'package:gc_wizard/tools/crypto_and_encodings/esoteric_programming_languages/chef_language/widget/chef_language.dart';
import 'package:gc_wizard/tools/crypto_and_encodings/esoteric_programming_languages/cow/widget/cow.dart';
import 'package:gc_wizard/tools/crypto_and_encodings/esoteric_programming_languages/deadfish/widget/deadfish.dart';
import 'package:gc_wizard/tools/crypto_and_encodings/esoteric_programming_languages/hohoho/widget/hohoho.dart';
import 'package:gc_wizard/tools/crypto_and_encodings/esoteric_programming_languages/karol_robot/widget/karol_robot.dart';
import 'package:gc_wizard/tools/crypto_and_encodings/esoteric_programming_languages/malbolge/widget/malbolge.dart';
import 'package:gc_wizard/tools/crypto_and_encodings/esoteric_programming_languages/ook/widget/ook.dart';
import 'package:gc_wizard/tools/crypto_and_encodings/esoteric_programming_languages/piet/widget/piet.dart';
import 'package:gc_wizard/tools/crypto_and_encodings/esoteric_programming_languages/whitespace_language/widget/whitespace_language.dart';
import 'package:gc_wizard/tools/crypto_and_encodings/fleissner/widget/fleissner.dart';
import 'package:gc_wizard/tools/crypto_and_encodings/fox/widget/fox.dart';
import 'package:gc_wizard/tools/crypto_and_encodings/gade/widget/gade.dart';
import 'package:gc_wizard/tools/crypto_and_encodings/gc_code/widget/gc_code.dart';
import 'package:gc_wizard/tools/crypto_and_encodings/general_codebreakers/multi_decoder/widget/multi_decoder.dart';
import 'package:gc_wizard/tools/crypto_and_encodings/general_codebreakers/substitution_breaker/widget/substitution_breaker.dart';
import 'package:gc_wizard/tools/crypto_and_encodings/general_codebreakers/vigenere_breaker/widget/vigenere_breaker.dart';
import 'package:gc_wizard/tools/crypto_and_encodings/gray/widget/gray.dart';
import 'package:gc_wizard/tools/crypto_and_encodings/gronsfeld/widget/gronsfeld.dart';
import 'package:gc_wizard/tools/crypto_and_encodings/hashes/hash_breaker/widget/hash_breaker.dart';
import 'package:gc_wizard/tools/crypto_and_encodings/hill/widget/hill.dart';
import 'package:gc_wizard/tools/crypto_and_encodings/homophone/widget/homophone.dart';
import 'package:gc_wizard/tools/crypto_and_encodings/houdini/widget/houdini.dart';
import 'package:gc_wizard/tools/crypto_and_encodings/kamasutra/widget/kamasutra.dart';
import 'package:gc_wizard/tools/crypto_and_encodings/kenny/widget/kenny.dart';
import 'package:gc_wizard/tools/crypto_and_encodings/language_games/chicken_language/widget/chicken_language.dart';
import 'package:gc_wizard/tools/crypto_and_encodings/language_games/duck_speak/widget/duck_speak.dart';
import 'package:gc_wizard/tools/crypto_and_encodings/language_games/judoon/widget/judoon.dart';
import 'package:gc_wizard/tools/crypto_and_encodings/language_games/pig_latin/widget/pig_latin.dart';
import 'package:gc_wizard/tools/crypto_and_encodings/language_games/robber_language/widget/robber_language.dart';
import 'package:gc_wizard/tools/crypto_and_encodings/language_games/spoon_language/widget/spoon_language.dart';
import 'package:gc_wizard/tools/crypto_and_encodings/larrabee/widget/larrabee.dart';
import 'package:gc_wizard/tools/crypto_and_encodings/major_system/widget/major_system.dart';
import 'package:gc_wizard/tools/crypto_and_encodings/mexican_army_cipher_wheel/widget/mexican_army_cipher_wheel.dart';
import 'package:gc_wizard/tools/crypto_and_encodings/morbit/widget/morbit.dart';
import 'package:gc_wizard/tools/crypto_and_encodings/navajo/widget/navajo.dart';
import 'package:gc_wizard/tools/crypto_and_encodings/navajo/widget/navajo_list.dart';
import 'package:gc_wizard/tools/crypto_and_encodings/nva_substitution_tables/535/widget/535.dart';
import 'package:gc_wizard/tools/crypto_and_encodings/nva_substitution_tables/hva/widget/hva.dart';
import 'package:gc_wizard/tools/crypto_and_encodings/nva_substitution_tables/juno/widget/juno.dart';
import 'package:gc_wizard/tools/crypto_and_encodings/nva_substitution_tables/jupiter/widget/jupiter.dart';
import 'package:gc_wizard/tools/crypto_and_encodings/nva_substitution_tables/zebra/widget/zebra.dart';
import 'package:gc_wizard/tools/crypto_and_encodings/one_time_pad/widget/one_time_pad.dart';
import 'package:gc_wizard/tools/crypto_and_encodings/playfair/widget/playfair.dart';
import 'package:gc_wizard/tools/crypto_and_encodings/pokemon/widget/pokemon.dart';
import 'package:gc_wizard/tools/crypto_and_encodings/pollux/widget/pollux.dart';
import 'package:gc_wizard/tools/crypto_and_encodings/polybios/widget/polybios.dart';
import 'package:gc_wizard/tools/crypto_and_encodings/porta/widget/porta.dart';
import 'package:gc_wizard/tools/crypto_and_encodings/prime_alphabet/widget/prime_alphabet.dart';
import 'package:gc_wizard/tools/crypto_and_encodings/protocolbuffer/widget/protocolbuffer.dart';
import 'package:gc_wizard/tools/crypto_and_encodings/punycode/widget/punycode.dart';
import 'package:gc_wizard/tools/crypto_and_encodings/rabbit/widget/rabbit.dart';
import 'package:gc_wizard/tools/crypto_and_encodings/ragbaby/widget/ragbaby.dart';
import 'package:gc_wizard/tools/crypto_and_encodings/rail_fence/widget/rail_fence.dart';
import 'package:gc_wizard/tools/crypto_and_encodings/rc4/widget/rc4.dart';
import 'package:gc_wizard/tools/crypto_and_encodings/reverse/widget/reverse.dart';
import 'package:gc_wizard/tools/crypto_and_encodings/roman_numbers/chronogram/widget/chronogram.dart';
import 'package:gc_wizard/tools/crypto_and_encodings/roman_numbers/roman_numbers/widget/roman_numbers.dart';
import 'package:gc_wizard/tools/crypto_and_encodings/rotation/rot123/widget/rot123.dart';
import 'package:gc_wizard/tools/crypto_and_encodings/rotation/rot13/widget/rot13.dart';
import 'package:gc_wizard/tools/crypto_and_encodings/rotation/rot18/widget/rot18.dart';
import 'package:gc_wizard/tools/crypto_and_encodings/rotation/rot47/widget/rot47.dart';
import 'package:gc_wizard/tools/crypto_and_encodings/rotation/rot5/widget/rot5.dart';
import 'package:gc_wizard/tools/crypto_and_encodings/rotation/rotation_general/widget/rotation_general.dart';
import 'package:gc_wizard/tools/crypto_and_encodings/rotation/rotxyz/widget/rotxyz.dart';
import 'package:gc_wizard/tools/crypto_and_encodings/skytale/widget/skytale.dart';
import 'package:gc_wizard/tools/crypto_and_encodings/slash_and_pipe/widget/slash_and_pipe.dart';
import 'package:gc_wizard/tools/crypto_and_encodings/solitaire/widget/solitaire.dart';
import 'package:gc_wizard/tools/crypto_and_encodings/straddling_checkerboard/widget/straddling_checkerboard.dart';
import 'package:gc_wizard/tools/crypto_and_encodings/substitution/widget/substitution.dart';
import 'package:gc_wizard/tools/crypto_and_encodings/tap_code/widget/tap_code.dart';
import 'package:gc_wizard/tools/crypto_and_encodings/nva_substitution_tables/tapir/widget/tapir.dart';
import 'package:gc_wizard/tools/crypto_and_encodings/text_analysis/widget/text_analysis.dart';
import 'package:gc_wizard/tools/crypto_and_encodings/text_analysis/widget/text_analysis_letter_frequencies.dart';
import 'package:gc_wizard/tools/crypto_and_encodings/trifid/widget/trifid.dart';
import 'package:gc_wizard/tools/crypto_and_encodings/trithemius/widget/trithemius.dart';
import 'package:gc_wizard/tools/crypto_and_encodings/universal_product_code/widget/universal_product_code.dart';
import 'package:gc_wizard/tools/crypto_and_encodings/upsidedown/widget/upsidedown.dart';
import 'package:gc_wizard/tools/crypto_and_encodings/vigenere/widget/vigenere.dart';
import 'package:gc_wizard/tools/crypto_and_encodings/wasd/widget/wasd.dart';
import 'package:gc_wizard/tools/crypto_and_encodings/zalgo_text/widget/zalgo_text.dart';
import 'package:gc_wizard/tools/crypto_and_encodings/zamonian_numbers/widget/zamonian_numbers.dart';
import 'package:gc_wizard/tools/formula_solver/widget/formula_solver_formulagroups.dart';
import 'package:gc_wizard/tools/games/bowling/widget/bowling.dart';
import 'package:gc_wizard/tools/games/catan/widget/catan.dart';
import 'package:gc_wizard/tools/games/dicenets/widget/dicenets.dart';
import 'package:gc_wizard/tools/games/logical_supporter/widget/logical_supporter.dart';
import 'package:gc_wizard/tools/games/nonogram/widget/nonogram_solver.dart';
import 'package:gc_wizard/tools/games/number_pyramid/widget/number_pyramid_solver.dart';
import 'package:gc_wizard/tools/games/sudoku/widget/sudoku_solver.dart';
import 'package:gc_wizard/tools/games/tower_of_hanoi/widget/tower_of_hanoi.dart';
import 'package:gc_wizard/tools/games/tridoku/widget/tridoku_solver.dart';
import 'package:gc_wizard/tools/games/verbal_arithmetic/widget/verbal_arithmetic.dart';
import 'package:gc_wizard/tools/games/word_search/widget/word_search.dart';
import 'package:gc_wizard/tools/general_tools/gcwizardscript/widget/gcwizard_script.dart';
import 'package:gc_wizard/tools/general_tools/randomizer/widget/randomizer_selection.dart';
import 'package:gc_wizard/tools/images_and_files/animated_image/widget/animated_image.dart';
import 'package:gc_wizard/tools/images_and_files/animated_image_morse_code/widget/animated_image_morse_code.dart';
import 'package:gc_wizard/tools/images_and_files/binary2image/widget/binary2image.dart';
import 'package:gc_wizard/tools/images_and_files/exif_reader/widget/exif_reader.dart';
import 'package:gc_wizard/tools/images_and_files/hex_viewer/widget/hex_viewer.dart';
import 'package:gc_wizard/tools/images_and_files/hexstring2file/widget/hexstring2file.dart';
import 'package:gc_wizard/tools/images_and_files/hidden_data/widget/hidden_data.dart';
import 'package:gc_wizard/tools/images_and_files/image_colorcorrections/widget/image_colorcorrections.dart';
import 'package:gc_wizard/tools/images_and_files/image_flip_rotate/widget/image_flip_rotate.dart';
import 'package:gc_wizard/tools/images_and_files/image_stretch_shrink/widget/image_stretch_shrink.dart';
import 'package:gc_wizard/tools/images_and_files/jabcode/widget/jab_code.dart';
import 'package:gc_wizard/tools/images_and_files/magic_eye_solver/widget/magic_eye_solver.dart';
import 'package:gc_wizard/tools/images_and_files/qr_code/widget/qr_code.dart';
import 'package:gc_wizard/tools/images_and_files/stegano/widget/stegano.dart';
import 'package:gc_wizard/tools/images_and_files/tupper_formula/widget/tupper_formula.dart';
import 'package:gc_wizard/tools/images_and_files/visual_cryptography/widget/visual_cryptography.dart';
import 'package:gc_wizard/tools/images_and_files/waveform/widget/waveform.dart';
import 'package:gc_wizard/tools/science_and_technology/alcohol_mass/widget/alcohol_mass.dart';
import 'package:gc_wizard/tools/science_and_technology/alphabet_number_systems/hebrew/widget/hebrew_number_system.dart';
import 'package:gc_wizard/tools/science_and_technology/alphabet_number_systems/milesian/widget/milesian_number_system.dart';
import 'package:gc_wizard/tools/science_and_technology/apparent_temperature/heat_index/widget/heat_index.dart';
import 'package:gc_wizard/tools/science_and_technology/apparent_temperature/humidex/widget/humidex.dart';
import 'package:gc_wizard/tools/science_and_technology/apparent_temperature/summer_simmer/widget/summer_simmer.dart';
import 'package:gc_wizard/tools/science_and_technology/apparent_temperature/utci/widget/utci.dart';
import 'package:gc_wizard/tools/science_and_technology/apparent_temperature/wbgt/widget/wbgt.dart';
import 'package:gc_wizard/tools/science_and_technology/apparent_temperature/wet_bulb_temperature/widget/wet_bulb_temperature.dart';
import 'package:gc_wizard/tools/science_and_technology/apparent_temperature/windchill/widget/windchill.dart';
import 'package:gc_wizard/tools/science_and_technology/astronomy/astrotimes/widget/astrotimes.dart';
import 'package:gc_wizard/tools/science_and_technology/astronomy/iau_constellation/widget/iau_all_constellations.dart';
import 'package:gc_wizard/tools/science_and_technology/astronomy/iau_constellation/widget/iau_single_constellations.dart';
import 'package:gc_wizard/tools/science_and_technology/astronomy/moon_position/widget/moon_position.dart';
import 'package:gc_wizard/tools/science_and_technology/astronomy/moon_rise_set/widget/moon_rise_set.dart';
import 'package:gc_wizard/tools/science_and_technology/astronomy/right_ascension_to_degree/widget/right_ascension_to_degree.dart';
import 'package:gc_wizard/tools/science_and_technology/astronomy/seasons/widget/seasons.dart';
import 'package:gc_wizard/tools/science_and_technology/astronomy/shadow_length/widget/shadow_length.dart';
import 'package:gc_wizard/tools/science_and_technology/astronomy/sun_position/widget/sun_position.dart';
import 'package:gc_wizard/tools/science_and_technology/astronomy/sun_rise_set/widget/sun_rise_set.dart';
import 'package:gc_wizard/tools/science_and_technology/ballistics/widget/ballistics.dart';
import 'package:gc_wizard/tools/science_and_technology/binary/widget/binary.dart';
import 'package:gc_wizard/tools/science_and_technology/bingo_calls/widget/bingo_calls.dart';
import 'package:gc_wizard/tools/science_and_technology/blood_alcohol_content/widget/blood_alcohol_content.dart';
import 'package:gc_wizard/tools/science_and_technology/celestial_navigation/widget/celestial_navigation.dart';
import 'package:gc_wizard/tools/science_and_technology/colors/color_tool/widget/color_tool.dart';
import 'package:gc_wizard/tools/science_and_technology/colors/pantone_color_codes/widget/pantone_color_codes.dart';
import 'package:gc_wizard/tools/science_and_technology/colors/ral_color_codes/widget/ral_color_codes.dart';
import 'package:gc_wizard/tools/science_and_technology/colors/xkcd_color_codes/widget/xkcd_color_codes.dart';
import 'package:gc_wizard/tools/science_and_technology/combinatorics/combination/widget/combination.dart';
import 'package:gc_wizard/tools/science_and_technology/combinatorics/combination_permutation/widget/combination_permutation.dart';
import 'package:gc_wizard/tools/science_and_technology/combinatorics/permutation/widget/permutation.dart';
import 'package:gc_wizard/tools/science_and_technology/complex_numbers/widget/complex_numbers.dart';
import 'package:gc_wizard/tools/science_and_technology/compound_interest/widget/compound_interest.dart';
import 'package:gc_wizard/tools/science_and_technology/countries/countries_calling_codes/widget/countries_calling_codes.dart';
import 'package:gc_wizard/tools/science_and_technology/countries/countries_ioc_codes/widget/countries_ioc_codes.dart';
import 'package:gc_wizard/tools/science_and_technology/countries/countries_iso_codes/widget/countries_iso_codes.dart';
import 'package:gc_wizard/tools/science_and_technology/countries/countries_vehicle_codes/widget/countries_vehicle_codes.dart';
import 'package:gc_wizard/tools/science_and_technology/countries/country_flags/widget/country_flags.dart';
import 'package:gc_wizard/tools/science_and_technology/cross_sums/cross_sum/widget/cross_sum.dart';
import 'package:gc_wizard/tools/science_and_technology/cross_sums/cross_sum_range/widget/cross_sum_range.dart';
import 'package:gc_wizard/tools/science_and_technology/cross_sums/cross_sum_range_frequency/widget/cross_sum_range_frequency.dart';
import 'package:gc_wizard/tools/science_and_technology/cross_sums/iterated_cross_sum_range/widget/iterated_cross_sum_range.dart';
import 'package:gc_wizard/tools/science_and_technology/cross_sums/iterated_cross_sum_range_frequency/widget/iterated_cross_sum_range_frequency.dart';
import 'package:gc_wizard/tools/science_and_technology/date_and_time/calendar/widget/calendar.dart';
import 'package:gc_wizard/tools/science_and_technology/date_and_time/calendar_week/widget/calendar_week.dart';
import 'package:gc_wizard/tools/science_and_technology/date_and_time/day_calculator/widget/day_calculator.dart';
import 'package:gc_wizard/tools/science_and_technology/date_and_time/day_of_the_year/widget/day_of_the_year.dart';
import 'package:gc_wizard/tools/science_and_technology/date_and_time/epoch_time/excel_time/widget/excel_time.dart';
import 'package:gc_wizard/tools/science_and_technology/date_and_time/epoch_time/unix_time/widget/unix_time.dart';
import 'package:gc_wizard/tools/science_and_technology/date_and_time/time_calculator/widget/time_calculator.dart';
import 'package:gc_wizard/tools/science_and_technology/date_and_time/weekday/widget/weekday.dart';
import 'package:gc_wizard/tools/science_and_technology/decabit/widget/decabit.dart';
import 'package:gc_wizard/tools/science_and_technology/divisor/widget/divisor.dart';
import 'package:gc_wizard/tools/science_and_technology/dna/dna_aminoacids/widget/dna_aminoacids.dart';
import 'package:gc_wizard/tools/science_and_technology/dna/dna_aminoacids_table/widget/dna_aminoacids_table.dart';
import 'package:gc_wizard/tools/science_and_technology/dna/dna_nucleicacidsequence/widget/dna_nucleicacidsequence.dart';
import 'package:gc_wizard/tools/science_and_technology/dtmf/widget/dtmf.dart';
import 'package:gc_wizard/tools/science_and_technology/euclidic_triangle/widget/triangle.dart';
import 'package:gc_wizard/tools/science_and_technology/gcd/widget/gcd.dart';
import 'package:gc_wizard/tools/science_and_technology/hexadecimal/widget/hexadecimal.dart';
import 'package:gc_wizard/tools/science_and_technology/iata_icao_search/widget/iata_icao_search.dart';
import 'package:gc_wizard/tools/science_and_technology/ieee754/widget/ieee754.dart';
import 'package:gc_wizard/tools/science_and_technology/ip_address/widget/ip_address.dart';
import 'package:gc_wizard/tools/science_and_technology/ip_address/widget/ip_address_minimumsubnet.dart';
import 'package:gc_wizard/tools/science_and_technology/ip_codes/widget/ip_codes.dart';
import 'package:gc_wizard/tools/science_and_technology/kaprekar/widget/kaprekar.dart';
import 'package:gc_wizard/tools/science_and_technology/lcm/widget/lcm.dart';
import 'package:gc_wizard/tools/science_and_technology/lueneburg_calculation_table/widget/lueneburg_calculation_table.dart';
import 'package:gc_wizard/tools/science_and_technology/machine_identification_code/widget/machine_identification_code.dart';
import 'package:gc_wizard/tools/science_and_technology/mathematical_constants/widget/mathematical_constants.dart';
import 'package:gc_wizard/tools/science_and_technology/midi/midi_coding/widget/midi_coding.dart';
import 'package:gc_wizard/tools/science_and_technology/midi/midi_overview/widget/midi_overview.dart';
import 'package:gc_wizard/tools/science_and_technology/music_notes/music_notes/widget/music_notes.dart';
import 'package:gc_wizard/tools/science_and_technology/number_sequences/look_and_say/widget/look_and_say_text.dart';
import 'package:gc_wizard/tools/science_and_technology/numeral_bases/widget/numeral_bases.dart';
import 'package:gc_wizard/tools/science_and_technology/paperformat/widget/paperformat.dart';
import 'package:gc_wizard/tools/science_and_technology/periodic_table/atomic_numbers_to_text/widget/atomic_numbers_to_text.dart';
import 'package:gc_wizard/tools/science_and_technology/periodic_table/periodic_table/widget/elements_of_geocaching.dart';
import 'package:gc_wizard/tools/science_and_technology/periodic_table/periodic_table/widget/periodic_table.dart';
import 'package:gc_wizard/tools/science_and_technology/periodic_table/periodic_table_data_view/widget/elements_of_geocaching_data_view.dart';
import 'package:gc_wizard/tools/science_and_technology/periodic_table/periodic_table_data_view/widget/periodic_table_data_view.dart';
import 'package:gc_wizard/tools/science_and_technology/physical_constants/widget/physical_constants.dart';
import 'package:gc_wizard/tools/science_and_technology/piano/widget/piano.dart';
import 'package:gc_wizard/tools/science_and_technology/postcode/widget/postcode.dart';
import 'package:gc_wizard/tools/science_and_technology/projectiles/widget/projectiles.dart';
import 'package:gc_wizard/tools/science_and_technology/quadratic_equation/widget/quadratic_equation.dart';
import 'package:gc_wizard/tools/science_and_technology/recycling/widget/recycling.dart';
import 'package:gc_wizard/tools/science_and_technology/regex/widget/regex.dart';
import 'package:gc_wizard/tools/science_and_technology/segment_display/14_segment_display/widget/fourteen_segments.dart';
import 'package:gc_wizard/tools/science_and_technology/segment_display/16_segment_display/widget/sixteen_segments.dart';
import 'package:gc_wizard/tools/science_and_technology/segment_display/7_segment_display/widget/seven_segments.dart';
import 'package:gc_wizard/tools/science_and_technology/sort/widget/sort.dart';
import 'package:gc_wizard/tools/science_and_technology/spelling_alphabets/spelling_alphabets_crypt/widget/spelling_alphabets_crypt.dart';
import 'package:gc_wizard/tools/science_and_technology/spelling_alphabets/spelling_alphabets_list/widget/spelling_alphabets_list.dart';
import 'package:gc_wizard/tools/science_and_technology/telegraphs/chappe/widget/chappe.dart';
import 'package:gc_wizard/tools/science_and_technology/telegraphs/edelcrantz/widget/edelcrantz.dart';
import 'package:gc_wizard/tools/science_and_technology/telegraphs/gauss_weber_telegraph/widget/gauss_weber_telegraph.dart';
import 'package:gc_wizard/tools/science_and_technology/telegraphs/murray/widget/murray.dart';
import 'package:gc_wizard/tools/science_and_technology/telegraphs/ohlsen_telegraph/widget/ohlsen_telegraph.dart';
import 'package:gc_wizard/tools/science_and_technology/telegraphs/pasley_telegraph/widget/pasley_telegraph.dart';
import 'package:gc_wizard/tools/science_and_technology/telegraphs/popham_telegraph/widget/popham_telegraph.dart';
import 'package:gc_wizard/tools/science_and_technology/telegraphs/prussia_telegraph/widget/prussia_telegraph.dart';
import 'package:gc_wizard/tools/science_and_technology/telegraphs/schilling_canstatt_telegraph/widget/schilling_canstatt_telegraph.dart';
import 'package:gc_wizard/tools/science_and_technology/telegraphs/semaphore/widget/semaphore.dart';
import 'package:gc_wizard/tools/science_and_technology/telegraphs/steinheil/widget/steinheil.dart';
import 'package:gc_wizard/tools/science_and_technology/telegraphs/wheatstone_cooke_5_needles/widget/wheatstone_cooke_5_needles.dart';
import 'package:gc_wizard/tools/science_and_technology/telegraphs/wigwag/widget/wigwag.dart';
import 'package:gc_wizard/tools/science_and_technology/teletypewriter/algol/widget/algol.dart';
import 'package:gc_wizard/tools/science_and_technology/teletypewriter/illiac/widget/illiac.dart';
import 'package:gc_wizard/tools/science_and_technology/teletypewriter/punchtape/widget/punchtape.dart';
import 'package:gc_wizard/tools/science_and_technology/teletypewriter/tts/widget/tts.dart';
import 'package:gc_wizard/tools/science_and_technology/teletypewriter/z22/widget/z22.dart';
import 'package:gc_wizard/tools/science_and_technology/teletypewriter/zc1/widget/zc1.dart';
import 'package:gc_wizard/tools/science_and_technology/ufi/widget/ufi.dart';
import 'package:gc_wizard/tools/science_and_technology/unit_converter/widget/unit_converter.dart';
import 'package:gc_wizard/tools/science_and_technology/uuid_guid/widget/uuid_guid.dart';
import 'package:gc_wizard/tools/science_and_technology/velocity_acceleration/widget/velocity_acceleration.dart';
import 'package:gc_wizard/tools/science_and_technology/wtfis/widget/wtfis.dart';
import 'package:gc_wizard/tools/symbol_tables/symbol_replacer/widget/symbol_replacer.dart';
import 'package:gc_wizard/tools/uncategorized/wedding_anniversaries/widget/wedding_anniversaries.dart';
import 'package:gc_wizard/tools/uncategorized/zodiac/widget/zodiac.dart';
import 'package:gc_wizard/tools/wherigo/earwigo_text_deobfuscation/widget/earwigo_text_deobfuscation.dart';
import 'package:gc_wizard/tools/wherigo/urwigo_hashbreaker/widget/urwigo_hashbreaker.dart';
import 'package:gc_wizard/tools/wherigo/urwigo_text_deobfuscation/widget/urwigo_text_deobfuscation.dart';
import 'package:gc_wizard/utils/ui_dependent_utils/common_widget_utils.dart';
import 'package:material_ui/material_ui.dart';
import 'package:prefs/prefs.dart';
import 'package:provider/provider.dart';

// Stored tab numbers (PREFERENCE_TABS_DEFAULT_TAB, PREFERENCE_TABS_LAST_VIEWED_TAB).
// They are independent of the displayed order, so that already stored values keep their meaning.
// 1 was the former tab "All tools", which is now part of the tools page. Do not reuse it.
const MAINVIEW_TAB_TOOLS = 0;
const MAINVIEW_TAB_LINKS = 2;
const MAINVIEW_TAB_GCC = 3;
const MAINVIEW_TAB_FAVORITES = 4;
const MAINVIEW_TAB_START = 5;
const MAINVIEW_TAB_MOPSOS = 6;

const GCC_LOGO = 'lib/application/category_views/gcc/icons/gcc-logo.png';
const MOPSOS_LOGO = 'lib/application/category_views/mopsos/icons/mopsos_logo.png';

/// Order of all tabs, see [visibleMainViewTabs] for the displayed ones
const _NAVIGATION_ORDER = [
  MAINVIEW_TAB_START,
  MAINVIEW_TAB_TOOLS,
  MAINVIEW_TAB_LINKS,
  MAINVIEW_TAB_GCC,
  MAINVIEW_TAB_MOPSOS,
  MAINVIEW_TAB_FAVORITES,
];

/// Tabs in the navigation bar and children of the IndexedStack in MainView. The skins can be hidden in the main menu.
List<int> visibleMainViewTabs() {
  return _NAVIGATION_ORDER.where((tab) {
    return switch (tab) {
      MAINVIEW_TAB_GCC => Prefs.getBool(PREFERENCE_SKIN_GCC),
      MAINVIEW_TAB_MOPSOS => Prefs.getBool(PREFERENCE_SKIN_MOPSOS),
      _ => true,
    };
  }).toList();
}

/// Stored tab number, or the tools page if this tab does not exist (anymore) or is hidden
int validMainViewTab(int storedTab) {
  return visibleMainViewTabs().contains(storedTab) ? storedTab : MAINVIEW_TAB_TOOLS;
}

/// Navigation bar of the main view. It is also displayed below the lists which are opened from the main view.
class MainNavigationBar extends StatelessWidget {
  const MainNavigationBar({super.key});

  @override
  Widget build(BuildContext context) {
    final tabModel = context.watch<TabsModel>();
    final visibleTabs = visibleMainViewTabs();

    return DecoratedBox(
      decoration: BoxDecoration(
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.25),
            blurRadius: 6,
            offset: const Offset(0, -2), // negativ = Schatten nach oben
          ),
        ],
      ),
      child: NavigationBarTheme(
        data: NavigationBarThemeData(
          indicatorColor: Colors.blueAccent.withValues(alpha: 0.2),
          iconTheme: WidgetStateProperty.resolveWith((states) {
            return IconThemeData(
              color: states.contains(WidgetState.selected)
                  ? Colors.blueAccent
                  : Colors.lightBlue.shade200,
            );
          }),
        ),
        child: NavigationBar(
          height: 60,
          backgroundColor: themeColors().primaryBackground(),
          selectedIndex: visibleTabs.indexOf(validMainViewTab(tabModel.mainViewTab ?? MAINVIEW_TAB_TOOLS)),
          labelBehavior: NavigationDestinationLabelBehavior.alwaysHide,
          onDestinationSelected: (value) {
            final tab = visibleTabs[value];
            Prefs.setInt(PREFERENCE_TABS_LAST_VIEWED_TAB, tab);
            tabModel.selectMainViewTab(tab);
          },
          destinations: visibleTabs.map((tab) => _buildDestination(context, tab)).toList(),
        ),
      ),
    );
  }

  NavigationDestination _buildDestination(BuildContext context, int tab) {
    return switch (tab) {
      MAINVIEW_TAB_START =>
        NavigationDestination(icon: const Icon(Icons.home), label: i18n(context, 'common_tabs_start')),
      MAINVIEW_TAB_LINKS => const NavigationDestination(icon: Icon(Icons.link), label: 'Links'),
      MAINVIEW_TAB_GCC =>
        NavigationDestination(icon: Image.asset(GCC_LOGO, width: 25, height: 25), label: 'GCC'),
      MAINVIEW_TAB_MOPSOS =>
        NavigationDestination(icon: Image.asset(MOPSOS_LOGO, width: 25, height: 25), label: 'Mopsos'),
      MAINVIEW_TAB_FAVORITES => const NavigationDestination(icon: Icon(Icons.star), label: 'Favorites'),
      _ => NavigationDestination(icon: const Icon(Icons.grid_view), label: i18n(context, 'common_tabs_tools')),
    };
  }
}

class MainView extends GCWWebStatefulWidget {
  MainView({super.key, super.webParameter})
      : super(apiSpecification: null);

  @override
  _MainViewState createState() => _MainViewState();
}

class _MainViewState extends State<MainView> {
  //var _isSearching = false;
  late TextEditingController _searchController;
  final _searchKey = GlobalKey<_MainViewState>();
  var _searchText = '';
  final _SHOW_SUPPORT_HINT_EVERY_N = 50;

  @override
  void initState() {
    super.initState();
    Prefs.init();
    _searchController = TextEditingController(text: _searchText);
    context.read<TabsModel>().onMainViewTabSelected = _clearSearch;

    _showWhatsNewDialog() {
      const _MAX_ENTRIES = 10;

      var mostRecentChangelogVersion = CHANGELOG.keys.first;
      var entries = i18n(context, 'changelog_' + mostRecentChangelogVersion)
          .split('\n')
          .map((entry) => entry.split('(')[0])
          .toList();
      if (entries.length > _MAX_ENTRIES) {
        entries = entries.sublist(0, _MAX_ENTRIES);
        entries.add('...');
      }

      showGCWDialog(
          context,
          i18n(context, 'common_newversion_title', parameters: [mostRecentChangelogVersion]),
          Text(entries.join('\n')),
          [
            GCWDialogButton(
                text: i18n(context, 'common_newversion_showchangelog'),
                onPressed: () {
                  Navigator.push(
                      context,
                      NoAnimationMaterialPageRoute<Object?>(
                          builder: (context) => registeredTools
                              .firstWhere((tool) => ContainsType(const {Changelog}, tool.tool))));
                }),
            GCWDialogButton(text: i18n(context, 'common_ok'))
          ],
          cancelButton: false);
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      var countAppOpened = Prefs.getInt(PREFERENCE_APP_COUNT_OPENED);

      if (countAppOpened > 1 && Prefs.getString(PREFERENCE_CHANGELOG_DISPLAYED) != CHANGELOG.keys.first) {
        _showWhatsNewDialog();
        Prefs.setString(PREFERENCE_CHANGELOG_DISPLAYED, CHANGELOG.keys.first);
        return;
      }

      if (countAppOpened > 0 && (countAppOpened == 10 || countAppOpened % _SHOW_SUPPORT_HINT_EVERY_N == 0)) {
        _checkForGoldVersion().then((value) {
          if (!value && !kIsWeb) {
            showGCWAlertDialog(
              context,
              i18n(context, 'common_support_title'),
              i18n(context, 'common_support_text', parameters: [Prefs.getInt(PREFERENCE_APP_COUNT_OPENED)]),
                  () => launchUrl(Uri.parse(i18n(context, 'common_support_link'))),
            );
          }
        });
      }
    });
  }

  @override
  void dispose() {
    Prefs.dispose();
    _searchController.dispose();

    super.dispose();
  }

  /// The search result would cover the selected tab, if the tab was selected on a list opened from the search result
  void _clearSearch() {
    if (!mounted || _searchText.isEmpty) return;

    _searchController.clear();
    setState(() => _searchText = '');
  }

  Future<bool> _checkForGoldVersion() async {
    await GCWPackageInfo.init();
    return GCWPackageInfo.getInstance().appName.toLowerCase().contains('gold');
  }

  @override
  Widget build(BuildContext context) {
    final tabModel = context.watch<TabsModel>();
    final activeTab = tabModel.tabs[tabModel.currentTabIndex];

    if (registeredTools.isEmpty) {
      initializeRegistry(context);

      var deepLink = _checkDeepLink();
      if (deepLink != null) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          Navigator.push(context, deepLink);
        });
        widget.webParameter = null;
      }
    }
    if (_mainToolList.isEmpty) _initStaticToolList();
    Favorites.initialize();

    final isSearchActive = _searchText.isNotEmpty;

    final visibleTabs = visibleMainViewTabs();
    // the selected tab may have been hidden in the meantime
    tabModel.mainViewTab = validMainViewTab(tabModel.mainViewTab ??
        (Prefs.getBool(PREFERENCE_TABS_USE_DEFAULT_TAB)
            ? Prefs.getInt(PREFERENCE_TABS_DEFAULT_TAB)
            : Prefs.getInt(PREFERENCE_TABS_LAST_VIEWED_TAB)));

    tabModel.setDefaultTab(
      Scaffold(
        appBar: AppBar(
          elevation: 0,
          leading: _buildIcon(),
          title: Text(i18n(context, 'common_app_title')),
          actions: <Widget>[
            const GCWTabMenu(),
            _buildMainMenuButton(),
          ],
        ),
        body: SafeArea(
          bottom: true,
          top: false,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                child: _buildSearchTextField(),
              ),
              Expanded(
                child: isSearchActive
                    ? GCWToolCardList(
                        key: ValueKey(_searchText), // starts at the top after each change
                        toolList: searchTools(registeredTools, _searchText),
                      )
                    : IndexedStack(
                        index: visibleTabs.indexOf(tabModel.mainViewTab!),
                        // the keys keep the state of the pages if a skin is shown or hidden
                        children: visibleTabs
                            .map((tab) => KeyedSubtree(key: ValueKey(tab), child: _buildPage(tab)))
                            .toList(),
                      ),
              ),
            ],
          ),
        ),
        bottomNavigationBar: isSearchActive ? null : const MainNavigationBar(),
      ),
    );

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) return;

        final navigator = activeTab.navKey.currentState;

        if (navigator != null && navigator.canPop()) { // Subpage of a tab
          navigator.maybePop();
        } else { // ROOT Level of a tab
          if (tabModel.tabs.length == 1) {
            SystemNavigator.pop();
            return;
          }

          showGCWAlertDialog(
            context,
            i18n(context, 'tabs_closetab_title'),
            i18n(context, 'tabs_closetab_text', parameters: [(activeTab.tool as GCWTool).toolName]),
                () {
              if (context.mounted) {
                context.read<TabsModel>().removeTab(activeTab.id);
              }
            }
          );
        }
      },
      child: IndexedStack(
        index: tabModel.currentTabIndex,
        children: tabModel.tabs.map((tabInfo) {
          return TabNavigator(tabInfo: tabInfo);
        }).toList()
      )
    );
  }

  Widget _buildPage(int tab) {
    return switch (tab) {
      MAINVIEW_TAB_START => ListenableBuilder(
          listenable: toolUsageNotifier,
          builder: (context, child) => StartView(
            recentlyUsed: recentlyUsedTools(limit: Prefs.getInt(PREFERENCE_START_COUNT_RECENT)),
            frequentlyUsed: frequentlyUsedTools(limit: Prefs.getInt(PREFERENCE_START_COUNT_FREQUENT)),
          ),
        ),
      MAINVIEW_TAB_LINKS => const LinkView(),
      MAINVIEW_TAB_GCC => const GCCView(),
      MAINVIEW_TAB_MOPSOS => const MopsosView(),
      MAINVIEW_TAB_FAVORITES => GCWToolCardList(toolList: Favorites.favoritedGCWTools(), sortByFrequency: true),
      _ => ToolsView(allTools: _mainToolList, categories: _categoryList),
    };
  }

  NoAnimationMaterialPageRoute<Object?>? _checkDeepLink() {
    if (widget.hasWebParameter()) {
      return createStartDeepLinkRoute(context, widget.webParameter!);
    }
    return null;
  }

  Widget _buildSearchTextField() {
    return GCWToolSearchField(
      key: _searchKey,
      controller: _searchController,
      hintText: i18n(context, 'common_search') + '...',
      onChanged: (text) {
        setState(() {
          _searchText = text;
        });
      },
    );
  }

  Widget _buildIcon() {
    return Center(
      child: Image.asset(
        applogoFilename(),
        width: 35.0,
        height: 35.0,
      ),
    );
  }

  IconButton _buildMainMenuButton() {
    return IconButton(
      icon: Icon(Icons.menu, color: themeColors().mainFont()),
      tooltip: MaterialLocalizations.of(context).openAppDrawerTooltip,
      onPressed: () {
        FocusManager.instance.primaryFocus?.unfocus();
        showMainMenu(context);
      },
    );
  }
}

const Set<Type> _mainToolTypes = {
  Abaddon,
  ADFGVX,
  Affine,
  AlcoholMass,
  ALGOL,
  AlphabetValues,
  Amsco,
  AnimatedImage,
  AnimatedImageMorseCode,
  Antipodes,
  ASCIIValues,
  AstroTimes,
  Atbash,
  Autokey,
  AtomicNumbersToText,
  AveMaria,
  BabylonNumbersSelection,
  Bacon,
  BaconAnalyze,
  Ballistics,
  BaseSelection,
  Battleship,
  BCDSelection,
  Beatnik,
  BeaufortSelection,
  Befunge,
  Beghilos,
  Bifid,
  Binary,
  Binary2Image,
  BingoCalls,
  BloodAlcoholContent,
  BookCipher,
  Bowling,
  BrailleSelection,
  Brainfk,
  BundeswehrTalkingBoardAuthentification,
  BundeswehrTalkingBoardObfuscation,
  BurrowsWheeler,
  Caesar,
  Calendar,
  CalendarWeek,
  Catan,
  CelestialNavigation,
  CenterThreePoints,
  CenterTwoPoints,
  CentroidArithmeticMean,
  CentroidCenterOfGravity,
  Chao,
  ChappeTelegraph,
  CheckDigitsSelection,
  Chef,
  ChickenLanguage,
  Chronogram,
  CipherWheel,
  CistercianNumbersSelection,
  ColorTool,
  Combination,
  CombinationPermutation,
  ComplexNumbers,
  CompoundInterest,
  CoordinateAveraging,
  CountriesCallingCodes,
  CountriesFlags,
  CountriesIOCCodes,
  CountriesISOCodes,
  CountriesVehicleCodes,
  Cow,
  CrossBearing,
  CrossSum,
  CrossSumRange,
  CrossSumRangeFrequency,
  CryptoPostcards,
  DayCalculator,
  DayOfTheYear,
  Deadfish,
  Decabit,
  DiceNets,
  DistanceBearingGeodetic,
  DistanceBearingRhumbline,
  Divisor,
  DTMF,
  DNAAminoAcids,
  DNAAminoAcidsTable,
  DNANucleicAcidSequence,
  SilverRatioSelection,
  DuckSpeak,
  EasterSelection,
  EarwigoTextDeobfuscation,
  Echo,
  EdelcrantzTelegraph,
  ElementsOfGeocaching,
  ElementsOfGeocachingDataView,
  EllipsoidTransform,
  EllipsoidTriangleCenterOfGravity,
  EllipsoidTriangleCircumCircle,
  EllipsoidTriangleExcircles,
  EllipsoidTriangleGergonnePoint,
  EllipsoidTriangleIncircle,
  EllipsoidTriangleNapoleonPoints,
  EllipsoidTriangleOrthocenter,
  EllipsoidTriangleMedians,
  EllipsoidTriangleArea,
  EnclosedAreas,
  Enigma,
  ExcelTime,
  ExifReader,
  EquilateralTriangle,
  ESelection,
  EuclidicTriangle,
  Fleissner,
  FormatConverter,
  FormulaSolverFormulaGroups,
  FourteenSegments,
  Fox,
  Gade,
  GaussWeberTelegraph,
  GCCode,
  GCWizardScript,
  GCD,
  Geohashing,
  Gray,
  Grenztruppen535,
  Gronsfeld,
  HeatIndex,
  HebrewNumberSystem,
  HashBreaker,
  HashSelection,
  Hexadecimal,
  HexString2File,
  HexViewer,
  HiddenData,
  Hill,
  Hohoho,
  Homophone,
  Houdini,
  Humidex,
  HVA,
  IATAICAOSearch,
  IAUAllConstellations,
  IAUSingleConstellation,
  IceCodesSelection,
  IEEE754,
  ILLIAC,
  ImageColorCorrections,
  ImageFlipRotate,
  ImageStretchShrink,
  IntersectBearings,
  IntersectFourPoints,
  IntersectGeodeticAndCircle,
  Intersection,
  IntersectThreeCircles,
  IntersectTwoCircles,
  IPAddress,
  IPAddressMinimumSubnet,
  IPCodes,
  IteratedCrossSumRange,
  IteratedCrossSumRangeFrequency,
  JabCode,
  Judoon,
  Juno,
  Jupiter,
  Kamasutra,
  Kaprekar,
  KarolRobot,
  Kenny,
  KeyboardSelection,
  Larrabee,
  LCM,
  LogicalSupporter,
  LookAndSayText,
  LuenebuergCalculationTable,
  MachineIdentificationCode,
  MagicEyeSolver,
  MajorSystem,
  MathematicalConstants,
  Malbolge,
  MapView,
  MayaCalendarSelection,
  MayaNumbersSelection,
  MexicanArmyCipherWheel,
  MIDI,
  MIDICoding,
  MilesianNumberSystem,
  MoonPosition,
  MoonRiseSet,
  Morbit,
  MorseSelection,
  MurrayTelegraph,
  MusicNotes,
  NonogramSolver,
  NumberPyramidSolver,
  Navajo,
  NavajoList,
  NumberSequenceSelection,
  MultiDecoder,
  NumeralBases,
  NumeralWordsSelection,
  OhlsenTelegraph,
  OneTimePad,
  Ook,
  OrthogonalProjectionBearing,
  OrthogonalProjectionTwoPoints,
  PantoneColorCodes,
  PaperFormats,
  PasleyTelegraph,
  PophamTelegraph,
  PeriodicTable,
  PeriodicTableDataView,
  Permutation,
  PhiSelection,
  PhysicalConstants,
  Piano,
  Postcode,
  Piet,
  PiSelection,
  PigLatin,
  Playfair,
  Pokemon,
  Pollux,
  Polybios,
  Porta,
  PredatorSelection,
  PrimeAlphabet,
  PrimesSelection,
  Projectiles,
  ProtocolBuffer,
  Punycode,
  PrussiaTelegraph,
  QrCode,
  QuadraticEquation,
  Rabbit,
  Ragbaby,
  RailFence,
  RALColorCodes,
  RandomizerSelection,
  RC4,
  Recycling,
  RegEx,
  Resection,
  ResistorSelection,
  Reverse,
  RightAscensionToDegree,
  RobberLanguage,
  RomanNumbers,
  Rot123,
  Rot13,
  Rot18,
  Rot5,
  Rot47,
  RotXYZ,
  RotationGeneral,
  RSASelection,
  SchillingCanstattTelegraph,
  ScrabbleSelection,
  ShadowLength,
  ShadoksSelection,
  Seasons,
  SemaphoreTelegraph,
  SevenSegments,
  SixteenSegments,
  Skytale,
  SlashAndPipe,
  Solitaire,
  Sort,
  SpellingAlphabetsCrypt,
  SpellingAlphabetsList,
  SpoonLanguage,
  SQRT2Selection,
  SQRT3Selection,
  SQRT5Selection,
  Stegano,
  SteinheilTelegraph,
  StraddlingCheckerboard,
  Substitution,
  SubstitutionBreaker,
  SudokuSolver,
  SummerSimmerIndex,
  SunPosition,
  SunRiseSet,
  SymbolReplacer,
  SymbolTableSelection,
  TapCode,
  Tapir,
  TeletypewriterSelection,
  TeletypewriterPunchTape,
  TextAnalysis,
  TextAnalysisLetterFrequencies,
  TimeCalculator,
  TomTomSelection,
  TowerOfHanoi,
  TridokuSolver,
  TupperFormula,
  Trifid,
  Trithemius,
  TTS,
  UFI,
  UICWagonCodeSelection,
  UniversalProductCode,
  UnitConverter,
  UnixTime,
  UpsideDown,
  UrwigoHashBreaker,
  UrwigoTextDeobfuscation,
  UTCI,
  UUIDGUID,
  VanitySelection,
  VariableCoordinateFormulas,
  VelocityAcceleration,
  VerbalArithmetic,
  Vigenere,
  VigenereBreaker,
  VisualCryptography,
  WaveForm,
  WASD,
  WaypointProjectionGeodetic,
  WaypointProjectionRhumbline,
  WBGT,
  WeddingAnniversaries,
  Weekday,
  WetBulbTemperature,
  WherigoSelection,
  WheatstoneCookeNeedleTelegraph,
  WhitespaceLanguage,
  WigWagSemaphoreTelegraph,
  Windchill,
  WordSearch,
  WTFis,
  XKCDColorCodes,
  Z22,
  ZalgoText,
  ZamonianNumbers,
  ZC1,
  Zebra,
  Zodiac
};

/// Categories in the order in which they are displayed on the tools page
const Map<Type, ToolCategory> _categoryToolTypes = {
  CryptographySelection: ToolCategory.CRYPTOGRAPHY,
  CoordsSelection: ToolCategory.COORDINATES,
  SymbolTableSelection: ToolCategory.SYMBOL_TABLES,
  ScienceAndTechnologySelection: ToolCategory.SCIENCE_AND_TECHNOLOGY,
  ImagesAndFilesSelection: ToolCategory.IMAGES_AND_FILES,
  GamesSelection: ToolCategory.GAMES,
  GeneralCodebreakersSelection: ToolCategory.GENERAL_CODEBREAKERS,
  FormulaSolverFormulaGroups: ToolCategory.FORMULA_SOLVER,
  MiscellaneousSelection: ToolCategory.MISCELLANEOUS,
};

ToolCategoryEntry _categoryEntry(GCWTool tool) {
  final category = _categoryToolTypes[tool.tool.runtimeType]!;

  return ToolCategoryEntry(
    tool: tool,
    icon: TOOL_CATEGORY_ICONS[category],
    toolCount: _categoryToolCount(category),
  );
}

int _categoryToolCount(ToolCategory category) {
  return switch (category) {
    ToolCategory.FORMULA_SOLVER => 1, // is a tool itself, not a selection
    ToolCategory.GAMES => GamesSelection.tools().length,
    ToolCategory.SYMBOL_TABLES => SymbolTableSelection.tools().length,
    _ => filterCategory(category).length,
  };
}

List<ToolCategoryEntry> _categoryList = [];
List<GCWTool> _mainToolList = [];

void refreshToolLists() {
  _categoryList = [];
  _mainToolList = [];
}

void _initStaticToolList() {
  _mainToolList = sortTools(filterTools(_mainToolTypes));

  final categories = Prefs.getBool(PREFERENCE_TOOL_COUNT_SORT)
      ? sortTools(filterTools(_categoryToolTypes.keys))
      : _categoryToolTypes.keys.map(filterFirstTool);
  _categoryList = categories.map(_categoryEntry).toList();
}
