# Migrations-Inventar

Erzeugt mit `dart run tool/migration/inventory.dart`, nicht von Hand ändern. Einzelheiten je Tool: `inventory.csv`.

## Fortschritt

| Welle | Inhalt | Tools | Migriert | Tests im selben Ordner |
| --- | --- | ---: | ---: | ---: |
| A | Symboltabellen | 372 | 0 | - |
| B | Familien | 352 | 0 | 84 |
| C | Einzeltools | 260 | 0 | 142 |
| D | Sonderfälle | 72 | 0 | 24 |
|  | Summe | 1056 | 0 | - |

Nicht migriert, sondern neu gebaut: 118 Auswahlseiten und 8 App-Seiten.

## Familien

| Familie | Tools in Welle B | Sonderfälle in Welle D |
| --- | ---: | ---: |
| alphabet_number_systems | 2 | 0 |
| base | 7 | 0 |
| bcd | 16 | 0 |
| checkdigits_calculate_digit | 8 | 0 |
| checkdigits_calculate_number | 8 | 0 |
| checkdigits_checknumber | 8 | 0 |
| countries | 5 | 0 |
| crosstotal_output | 7 | 0 |
| distance_bearing | 2 | 0 |
| epoch_time | 2 | 0 |
| gauss_weber_telegraph | 2 | 0 |
| hashes | 51 | 0 |
| irrationalnumbers_decimalrange | 9 | 0 |
| irrationalnumbers_nthdecimal | 9 | 0 |
| irrationalnumbers_search | 9 | 0 |
| numbersequence_check | 37 | 0 |
| numbersequence_containsdigits | 37 | 0 |
| numbersequence_digits | 37 | 0 |
| numbersequence_nth | 37 | 0 |
| numbersequence_range | 37 | 0 |
| rotation | 4 | 0 |
| segmentdisplay_output | 1 | 22 |
| teletypewriter | 14 | 0 |
| vigenere_variants | 1 | 1 |
| waypoint_projection | 2 | 0 |

## Geteilte Logik

Tools, deren Code andere Tools importieren. Er muss vor der Migration nach `_common` oder `core/domain`.

| Ordner unter `lib/tools` | Benutzt von Einträgen |
| --- | ---: |
| coords/map_view | 51 |
| science_and_technology/cross_sums | 43 |
| science_and_technology/unit_converter | 39 |
| crypto_and_encodings/substitution | 28 |
| coords/waypoint_projection | 24 |
| science_and_technology/uic_wagoncode | 24 |
| science_and_technology/numeral_bases | 22 |
| crypto_and_encodings/alphabet_values | 16 |
| coords/distance_and_bearing | 15 |
| science_and_technology/colors | 13 |
| science_and_technology/colors/color_tool | 12 |
| crypto_and_encodings/vigenere | 9 |
| crypto_and_encodings/polybios | 8 |
| crypto_and_encodings/rotation | 8 |
| crypto_and_encodings/roman_numbers/roman_numbers | 7 |
| images_and_files/binary2image | 6 |
| crypto_and_encodings/morse | 4 |
| wherigo | 4 |
| coords/centroid/centroid_center_of_gravity | 3 |
| coords/segment_line | 3 |
| crypto_and_encodings/reverse | 3 |
| formula_solver | 3 |
| coords/centerpoint/center_three_points | 2 |
| coords/centerpoint/center_two_points | 2 |
| coords/intersect_lines/intersect_four_points | 2 |

Insgesamt 86 Ordner.

## Auffälligkeiten

- Alias nötig: `hashes_sha3.224` wird `hashes_sha3_224`
- Alias nötig: `hashes_sha3.224hmac` wird `hashes_sha3_224hmac`
- Alias nötig: `hashes_sha3.256` wird `hashes_sha3_256`
- Alias nötig: `hashes_sha3.256hmac` wird `hashes_sha3_256hmac`
- Alias nötig: `hashes_sha3.384` wird `hashes_sha3_384`
- Alias nötig: `hashes_sha3.384hmac` wird `hashes_sha3_384hmac`
- Alias nötig: `hashes_sha3.512` wird `hashes_sha3_512`
- Alias nötig: `hashes_sha3.512hmac` wird `hashes_sha3_512hmac`
- Alias nötig: `hashes_sha512.224` wird `hashes_sha512_224`
- Alias nötig: `hashes_sha512.224hmac` wird `hashes_sha512_224hmac`
- Alias nötig: `hashes_sha512.256` wird `hashes_sha512_256`
- Alias nötig: `hashes_sha512.256hmac` wird `hashes_sha512_256hmac`
- Alias nötig: `mersenne-fermat_numbersequence_check` wird `mersenne_fermat_numbersequence_check`
- Alias nötig: `mersenne-fermat_numbersequence_containsdigits` wird `mersenne_fermat_numbersequence_containsdigits`
- Alias nötig: `mersenne-fermat_numbersequence_digits` wird `mersenne_fermat_numbersequence_digits`
- Alias nötig: `mersenne-fermat_numbersequence_nth` wird `mersenne_fermat_numbersequence_nth`
- Alias nötig: `mersenne-fermat_numbersequence_range` wird `mersenne_fermat_numbersequence_range`
- Alias nötig: `pi_irrationalnumbers_decimalrange` wird `tau_irrationalnumbers_decimalrange`
- Alias nötig: `rsa_d.calculator` wird `rsa_d_calculator`
- Alias nötig: `rsa_d.checker` wird `rsa_d_checker`
- Alias nötig: `rsa_e.checker` wird `rsa_e_checker`
- Alias nötig: `rsa_n.calculator` wird `rsa_n_calculator`
- Alias nötig: `rsa_phi.calculator` wird `rsa_phi_calculator`
- Alias nötig: `rsa_primes.calculator` wird `rsa_primes_calculator`
- Alias nötig: `symboltables_semaphore` wird `semaphore_telegraph`
- Alter Link nicht eindeutig: `iau_constellation` (IAUAllConstellations, IAUSingleConstellation)
- Alter Link nicht eindeutig: `pi_irrationalnumbers_decimalrange` (PiDecimalRange, TauDecimalRange)
- Alter Link nicht eindeutig: `symboltables_semaphore` (SymbolTable, SemaphoreTelegraph)
- Neue ID mehrfach vergeben: `iau_constellation` (IAUAllConstellations, IAUSingleConstellation)
- Sonderfall der Spezifikation fehlt in der Registry: `clipboard_editor` (GCWClipboardEditor)
