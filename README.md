# GC Wizard

<p align="center">
  <img src="https://github.com/GCWizard/GCWizard/blob/master/assets/logo/circle_border_128.png?raw=true" alt="GC Wizard logo"/>
</p>

The GC Wizard is an open-source tool collection for **Android** and **iOS**. There is also an alpha version of a **[Web View](http://gcwizard.net)**.

It was originally created to offer Geocachers an offline tool to support them with in-field mysteries and riddles. So, the GC Wizard contains numerous tools for simple cryptography, geodetic and scientific calculations as well as hundreds of sets of various symbols.

Meanwhile the project became very huge and might be practicable for many non-Geocaching issues.

Translated into 🇬🇧 🇩🇪 🇫🇷 🇰🇷 🇳🇱 🇸🇰 🇸🇪 (Crowdin: [Translate into your language](https://crowdin.com/project/gc-wizard))

Based on **Flutter/Dart**.

## Philosophy
1. There are so many great Geocaches out there. We had so much fun with them. With the GC Wizard, **we want to give something back to the community**. We may not make such great Geocaches, but hopefully a great supporting tool.
1. The **GC Wizard will always be free** for everybody.
1. With making this project open-source we want to invite all the great GC tool providers to share their knowledge and algorithms. Nobody should need to build a ROT-13 tool or whatever from scratch anymore. **Somebody already did it**.

## Highlights

### General
* **Formula Solver**: For handling variables in multi stage caches
* **GC Wizard Script**: BASIC-like scripting engine incl. graphics; draw labeled points, lines, circles and texts on a map with OpenStreetMap tiles (see [Map drawing](#gc-wizard-script-map-drawing))
* **Multi Decoder**: Enter an unknown code and let several decoders and calculators interpret it in a row
* More than **250 sets of Symbol Tables**: Direct decoding symbols to characters; save own encoding as an image
* **[Online Manual](https://blog.gcwizard.net/manual/en/)**: Every tool has its own manual page, translated into 🇬🇧 🇩🇪

### Cryptography & Encodings
* **Alphabet Values** (A = 1, B = 2, ...): Completely configurable alphabets with language specific special character handling
* **Braille** graphical decoder: Type the points into a graphical interface; supports different languages
* **Book Cipher**: Choose the correct system (e.g. Line + Letter Number or Section + Line + Word Number, ...), handle special characters and empty lines, ...
* **Enigma**: A full working Enigma simulator incl. numerous possible settings
* **Esoteric Languages**: Generators and interpretors for several esoteric programming languages like Brainfuck, Ook, Malbolge and Chef
* **Morse**
* **Numeral Words**: Lists of important numbers in different languages. For English and German there are parsers to identify even complex numeral words like "onethousandthreehundredfourty-two"
* **Substitution** and **Vigenère Code Breakers**: Try to find the solution without knowing the keys
* **Classic Codes**: Playfair, Polybios, Railfence, ...
* **Historic codes**: Caesar, Vigenère, old telegraph codes, ...
* **Military codes**: ADFGX, Cipher Wheel, Tapir, ...
* **Technical encodings**: BCD, CCITT, Hashes (incl. brute-force hash breaker), RSA, ...
* ...

### Coordinates
* **High precision coordinate algorithms** which support even with very long distances by always considering the earth's shape (ellipsoid)
* Support of **many different rotation ellipsoids**, even other planets
* **Coordinate Formats**: Support of UTM, MGRS, XYZ, SwissGrid, QTH, NAC, PlusCode, Geohash, ...
* **Waypoint Projection**: Includes precise reverse projection
* **Open Map**: Set own points and lines between points, measure paths, export as and import from GPX/KML files; OpenStreetMap and satellite view
* **Variable Coordinate**: Interpolate coordinate formulas if some parts of coordinate are not given. Show result on map
* Several **high-precise calculations**: Antipode, Cross bearing, Center point of two and three coordinates, different intersections of lines and circles, ...

### Science and Technology
*  **Astronomy**: Calculate position of sun and moon at a certain place and time
* **Color Space Converter**: Convert color values between RGB, HSL, Hex, CMYK, YPbPr, ...
* **Countries**: ISO and IOC codes, calling and vehicle registration codes, flags, IATA and ICAO airfield codes
* **Date and Time functions**: Weekday, time differences, ...
* **Irrational Numbers**: *π*, *φ* and *e*: Show and search up to > 1,000,000 digits
* **Number sequences**: Factorial, Fibonacci, Fermat, Mersenne and Co.
* **Numeral Systems**: Converts decimal to binary, hexadecimal, ...; supports negative bases
* **Periodic Table of the Elements**: Interactive view and lists which order the elements by any criterion
* **Phone Keys** (Vanity): Converts classic phone keys to letters. Supports phone model specific behaviours
* **Prime Numbers**: Search prime numbers up to 1,000,000
* **Segment Display**: Graphical interface for decoding and encoding 7, 14 or 16 segment displays
* **Unit Converter**: Length, Volume, Pressure, Power and many more; convert between common units incl. prefixes like *micro* and *kilo*
* Apparent Temperature, Combinatorics, Cross Sums, DTMF, Keyboard layouts, Projectiles, Resistor codes, ...

### Images and Files
* **Hex Viewer**
* **Exif/Metadata Viewer** for images
* **Wherigo Analyzer** to show content of WIG cartridges
* Analyse frames of **Animated Images**
* **Color corrections**: Adjust contrast, saturation, gamma, edge detection, ...
* Search for **Hidden Data** or hidden archives
* Read **QR/Barcodes** from images, create QR/Barcodes from binary input
* ...

## GC Wizard Script: Map drawing
The graphic functions of the GC Wizard Script can draw on a virtual map. The elements are collected with WGS84 coordinates and rendered with `MAPDRAW` onto the graphic canvas, with OpenStreetMap tiles as background. A graphic screen mode (`SCREEN(1)` or `SCREEN(2)`) is required.

| Function | Description |
|---|---|
| `MAPDRAWPOINT(lat, lon, text, symbol, textsize)` | `symbol` = 0: point (filled circle, radius = max(4, STROKE) px), label right of the point. `symbol` = 1: `text` is interpreted as unicode and drawn as symbol (emoji, height = `textsize`) centered at the coordinate instead of the point: the emoji itself (`"🏁"`), code points as `"U+1F600"` or `"0x1F600"` (several separated by blanks, e.g. flags `"U+1F1E9 U+1F1EA"`) or a decimal code point (`128512`). `symbol` = 2: `text` is the index (number, starting with 0) of an image in the symbol list of the GC Wizard Script tool; the image is scaled to the height `textsize` (aspect ratio kept) and drawn centered at the coordinate, if an image with this index exists |
| `MAPDRAWLINE(lat1, lon1, lat2, lon2, text, measure, textsize, orthodrome)` | Line between two coordinates, label above the middle of the line. `orthodrome` ≠ 0: orthodrome (geodetic line, shortest way on the WGS84 ellipsoid), `orthodrome` = 0: loxodrome (rhumb line, constant bearing; a straight line on the map). Same algorithms as the map view. `measure` ≠ 0 adds the length along the line in meters as second label line, e.g. `1234 m` |
| `MAPDRAWPOLYLINE(list, text, measure, textsize, orthodrome)` | Polyline through the coordinates of a list, either flat (`lat1, lon1, lat2, lon2, ...`) or a list of `[lat, lon]` lists; at least 2 points. Every segment is an orthodrome (`orthodrome` ≠ 0) or a loxodrome (`orthodrome` = 0). Label above the middle of the polyline, `measure` ≠ 0 adds the total length in meters |
| `MAPDRAWCIRCLE(lat, lon, r, text, textsize)` | Circle with radius `r` in **meters** (geodetic, FILL is respected), label at the center |
| `MAPDRAWTEXT(lat, lon, text, textsize)` | Text starting at the coordinate |
| `MAPDRAWCLEAR()` | Clears the virtual map |
| `MAPDRAW(zoom)` | Renders the virtual map onto the canvas; `zoom` 1–19 as in OSM, `0` = automatic so that all elements are visible. The map is centered on the elements. |

* `textsize` is mandatory for all functions with a text: font size of the label in pixels (> 0, max. 500); symbols (`symbol` = 1) and images of the symbol list (`symbol` = 2) are scaled to this height.
* `text` is mandatory; use `""` for no label. Labels have the color of their element and are drawn on top of all elements.
* Every element keeps the `COLOR`, `STROKE` and `FILL` that were set when it was added. After `MAPDRAW` the current style applies again, so further graphic commands draw on top of the map.
* `SCREEN(...)` clears the virtual map as well.
* The save icon in the graphics output divider (only shown when the virtual map has elements) exports the virtual map as **JSON**, **GeoJSON**, **KML** or **GPX**. Lines contain their length; in GPX points and texts become waypoints, lines and circles tracks.
* Errors: no elements → `ERROR: THE MAP IS EMPTY`; no graphic mode → invalid screen mode; zoom outside 0–19, negative radius, an invalid point list, an invalid code point, a negative/non-numeric symbol index or `textsize` ≤ 0 or > 500 → data out of range; no list for `MAPDRAWPOLYLINE` → no list to work with.
* Map data © OpenStreetMap contributors; the attribution is shown on the rendered map.

```
SCREEN(1)
COLOR(255, 0, 0)
STROKE(3)
FILL(0)
MAPDRAWCIRCLE(52.5163, 13.3777, 500, "Brandenburger Tor", 16)
MAPDRAWLINE(52.5163, 13.3777, 52.5200, 13.4050, "Unter den Linden", 1, 16, 1)
DIM ROUTE
LISTADD(ROUTE, 52.5163)
LISTADD(ROUTE, 13.3777)
LISTADD(ROUTE, 52.5145)
LISTADD(ROUTE, 13.3501)
LISTADD(ROUTE, 52.5186)
LISTADD(ROUTE, 13.3762)
MAPDRAWPOLYLINE(ROUTE, "Runde", 1, 16, 0)
COLOR(0, 0, 255)
MAPDRAWPOINT(52.5200, 13.4050, "Final", 0, 20)
MAPDRAWPOINT(52.5186, 13.3762, "U+1F3C1", 1, 32)
MAPDRAWPOINT(52.5170, 13.3880, 0, 2, 32)
MAPDRAWTEXT(52.5180, 13.3900, "Start hier", 24)
MAPDRAW(0)
```

## Links

* [Manual](https://blog.gcwizard.net/manual/en/) 🇬🇧 🇩🇪
* [Web View](http://gcwizard.net)
* [FAQ](https://blog.gcwizard.net/category/faq/)

### Development
* [Github](https://github.com/GCWizard/GCWizard): Code and assets
* [Crowdin](https://crowdin.com/project/gc-wizard): Translations
  
### E-mail
* info@gcwizard.net

### Social Media
* [Blog](https://blog.gcwizard.net/) 🇬🇧 🇩🇪
* [Mastodon](https://fosstodon.org/@gcwizard) 🇬🇧

### App Stores
* There are **two versions** available: Normal and *Gold*. *Gold* version **is absolutely the same** (only another logo 😉), no additional features. It is just for supporting the developers.
* [Google PlayStore](https://play.google.com/store/apps/details?id=de.sman42.gc_wizard) ([Gold](https://play.google.com/store/apps/details?id=de.sman42.gc_wizard_gold))
* [Apple AppStore](https://apps.apple.com/us/app/id1506766126) ([Gold](https://apps.apple.com/us/app/id1510372318))
