enum CalendarSystem {
  JULIANDATE,
  JULIANCALENDAR,
  MODIFIEDJULIANDATE,
  GREGORIANCALENDAR,
  ISLAMICCALENDAR,
  PERSIANYAZDEGARDCALENDAR,
  HEBREWCALENDAR,
  COPTICCALENDAR,
  POTRZEBIECALENDAR,
  MAYACALENDAR,
  EXCELTIMESTAMP,
  UNIXTIMESTAMP,
}

const MIN_JD = 0.0;
const MAX_JD = 99999999.9;

const JD_UNIX_START = 2440587.5;
const JD_EXCEL_START = 2415020.5;

const Map<CalendarSystem, Map<int, String>> MONTH_NAMES = {
  CalendarSystem.ISLAMICCALENDAR: MONTH_ISLAMIC,
  CalendarSystem.PERSIANYAZDEGARDCALENDAR: MONTH_PERSIAN,
  CalendarSystem.HEBREWCALENDAR: MONTH_HEBREW,
  CalendarSystem.COPTICCALENDAR: MONTH_COPTIC,
  CalendarSystem.POTRZEBIECALENDAR: MONTH_POTRZEBIE,
};

const Map<int, String> MONTH_ISLAMIC = {
  1: 'Muharram',
  2: 'Safar',
  3: 'Rabi al-Awwal',
  4: 'Rabi al-Akhir',
  5: 'Djumada l-Ula',
  6: 'Djumada t-Akhira',
  7: 'Radjab',
  8: 'Shaban',
  9: 'Ramadan',
  10: 'Shawwal',
  11: 'Dhu l-Kada',
  12: 'Dhu l-Hidjdja'
};

const Map<int, String> MONTH_PERSIAN = {
  1: 'Farwardin',
  2: 'Ordibehescht',
  3: 'Chordād',
  4: 'Tir',
  5: 'Mordād',
  6: 'Schahriwar',
  7: 'Mehr',
  8: 'Ābān',
  9: 'Āzar',
  10: 'Déi',
  11: 'Bahman',
  12: 'Esfand'
};

const Map<int, String> MONTH_COPTIC = {
  1: 'Thoth',
  2: 'Paophi',
  3: 'Athyr',
  4: 'Cohiac',
  5: 'Tybi',
  6: 'Mechir',
  7: 'Phamenoth',
  8: 'Pharmouthi',
  9: 'Pachons',
  10: 'Payni',
  11: 'Epiphi',
  12: 'Mesori',
  13: 'Epagomenai'
};

const Map<int, String> MONTH_HEBREW = {
  1: 'Tishri',
  2: 'Heshvan',
  3: 'Kislev',
  4: 'Tevet',
  5: 'Shevat',
  6: 'Adar aleph',
  7: 'Adar beth',
  8: 'Nisan',
  9: 'Iyar',
  10: 'Sivan',
  11: 'Tammuz',
  12: 'Av',
  13: 'Elul'
};

const Map<int, String> MONTH_HEBREW_COMMON = {
  1: 'Tishri',
  2: 'Heshvan',
  3: 'Kislev',
  4: 'Tevet',
  5: 'Shevat',
  6: 'Adar',
  7: 'Nisan',
  8: 'Iyar',
  9: 'Sivan',
  10: 'Tammuz',
  11: 'Av',
  12: 'Elul'
};

const Map<int, String> MONTH_POTRZEBIE = {
  1: 'Tales',
  2: 'Calculated',
  3: 'To',
  4: 'Drive',
  5: 'You',
  6: 'Humor',
  7: 'In',
  8: 'A',
  9: 'Jugular',
  10: 'Vein',
};

// 1 = Monday
const Map<int, String> WEEKDAY_ISLAMIC = {
  1: 'yaum al-ithnayna',
  2: 'yaum ath-thalatha',
  3: 'yaum al-arba`a',
  4: 'yaum al-chamis',
  5: 'yaum al-dschum`a',
  6: 'yaum as-sabt',
  7: 'yaum al-ahad'
};

const Map<int, String> WEEKDAY_PERSIAN = {
  1: 'do – Schambé',
  2: 'ße – Schambé',
  3: 'tschahár – Schambé',
  4: 'pansch – Schambé',
  5: 'Djomé',
  6: 'Schambé',
  7: 'yek – Schambé'
};

const Map<int, String> WEEKDAY_HEBREW = {
  1: 'Jom Scheni',
  2: 'Jom Schlischi',
  3: 'Jom Revi’i',
  4: 'Jom Chamischi',
  5: 'Jom Schischi',
  6: 'Schabbat',
  7: 'Jom Rischon'
};
