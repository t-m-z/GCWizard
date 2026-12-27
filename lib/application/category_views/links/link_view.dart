import 'dart:ui';

import 'package:gc_wizard/application/category_views/links/link_view_data.dart';
import 'package:gc_wizard/application/i18n/logic/app_localizations.dart';
import 'package:gc_wizard/application/theme/theme.dart';
import 'package:gc_wizard/application/theme/theme_colors.dart';
import 'package:gc_wizard/application/tools/widget/gcw_toolcard.dart';
import 'package:gc_wizard/utils/ui_dependent_utils/common_widget_utils.dart';
import 'package:material_ui/material_ui.dart';

/// Title key of each section with the keys of its links, see [LINK]
const Map<String, List<String>> _SECTIONS = {
  'linkview_section_common_tools': [
    'netteleute',
    'cyberchef',
    'cachesleuth',
    'geocachingmysterytoolbox',
    'dennistreysa',
    'mysterymaster',
    'kryptografie',
    'dcode',
    'codeknacker',
    'boxentriq',
    'cryptii',
    'cipheridentifier',
    'guballasubstitution',
    'guballavigenere',
    'onlinetools',
  ],
  'linkview_section_stegano_tools': [
    'steg01',
    'steg02',
    'steg03',
    'steg04',
    'steg05',
    'steg06',
  ],
  'linkview_section_image_tools': [
    'magiceye',
    'ezgif',
    'decryptimage',
    'fotoforensic',
    'jabcode',
    'barcode',
  ],
  'linkview_section_audio_tools': [
    'oscilloscope',
  ],
  'linkview_section_math_tools': [
    'wolfram',
    'bruenner',
    'numbersequence',
    'numberempire',
    'pi',
  ],
  'linkview_section_science_tools': [
    'sun',
    'circuit',
    'chemistry',
    'logicly',
    'epochconverter',
  ],
  'linkview_section_letter_tools': [
    'anagram',
    'wortsuchen',
  ],
  'linkview_section_misc_tools': [
    'wigcrumbler',
    'coordinates',
    'lab2gpx',
    'flopp',
    'samuraisudoku',
    'steno',
    'jigidi',
  ],
};

const Map<String, IconData> _SECTION_ICONS = {
  'linkview_section_common_tools': Icons.build_outlined,
  'linkview_section_stegano_tools': Icons.visibility_off_outlined,
  'linkview_section_image_tools': Icons.image_outlined,
  'linkview_section_audio_tools': Icons.graphic_eq,
  'linkview_section_math_tools': Icons.calculate_outlined,
  'linkview_section_science_tools': Icons.science_outlined,
  'linkview_section_letter_tools': Icons.sort_by_alpha,
  'linkview_section_misc_tools': Icons.more_horiz,
};

/// Links page: one card per section. A closed card shows the number of links, an opened one the links.
class LinkView extends StatefulWidget {
  const LinkView({
    super.key,
  });

  @override
  _LinkViewState createState() => _LinkViewState();
}

class _LinkViewState extends State<LinkView> {
  final _openedSections = <String>{};

  @override
  Widget build(BuildContext context) {
    return ScrollConfiguration(
      behavior: ScrollConfiguration.of(context).copyWith(
        dragDevices: {PointerDeviceKind.touch, PointerDeviceKind.mouse},
      ),
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        children: [
          for (final section in _SECTIONS.entries)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _buildSection(context, section.key, section.value),
            ),
        ],
      ),
    );
  }

  Widget _buildSection(BuildContext context, String titleKey, List<String> links) {
    final isOpened = _openedSections.contains(titleKey);

    return GCWToolCard(
      rows: [
        InkWell(
          onTap: () => setState(() {
            isOpened ? _openedSections.remove(titleKey) : _openedSections.add(titleKey);
          }),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: [
                Icon(_SECTION_ICONS[titleKey], color: themeColors().secondary()),
                const SizedBox(width: 16),
                Expanded(child: Text(i18n(context, titleKey), style: gcwBoldTextStyle())),
                if (!isOpened) ...[
                  const SizedBox(width: 8),
                  Text(
                    links.length == 1
                        ? i18n(context, 'toolsview_entrycount_one')
                        : i18n(context, 'toolsview_entrycount', parameters: [links.length]),
                    style: gcwDescriptionTextStyle(),
                  ),
                ],
                const SizedBox(width: 10),
                Icon(isOpened ? Icons.expand_more : Icons.chevron_right, color: themeColors().mainFont()),
              ],
            ),
          ),
        ),
        if (isOpened) ...links.map(_buildLink),
      ],
    );
  }

  Widget _buildLink(String key) {
    final [name, url] = LINK[key]!;

    return InkWell(
      onTap: () => launchUrl(Uri.parse(url)),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(name, style: gcwTextStyle()),
                  Text(url, style: gcwDescriptionTextStyle().copyWith(color: themeColors().hyperLinkText())),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Icon(Icons.open_in_new, size: 20, color: themeColors().mainFont()),
          ],
        ),
      ),
    );
  }
}
