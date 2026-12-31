// FixMyStreet — Locale-aware number + date formatting (Phase 8).
// ponytail: pure Dart, no intl/ARB. Storage stays UTC Gregorian;
// display converts to Bikram Sambat (BS) when the user opts in.

/// ASCII digits → Devanagari digits (०१२३४५६७८९).
const Map<String, String> _devanagariDigits = {
  '0': '०',
  '1': '१',
  '2': '२',
  '3': '३',
  '4': '४',
  '5': '५',
  '6': '६',
  '7': '७',
  '8': '८',
  '9': '९',
};

/// Replaces every ASCII digit in [value] with its Devanagari equivalent.
String toNepaliDigits(String value) {
  final buffer = StringBuffer();
  for (final rune in value.runes) {
    final char = String.fromCharCode(rune);
    buffer.write(_devanagariDigits[char] ?? char);
  }
  return buffer.toString();
}

/// Bikram Sambat month lengths (Baisakh..Chaitra) for BS years 2075–2095.
/// Source: nepali-datetime (pip) `_days_in_month`, cross-checked against
/// known anchors (1 Baisakh 2081 = 2024-04-13, 2082 = 2025-04-14,
/// 2083 = 2026-04-14, 2080 = 2023-04-14) and AD↔BS round-trips.
const Map<int, List<int>> bsMonthDays = {
  2075: [31, 31, 32, 31, 31, 31, 30, 29, 30, 29, 30, 30],
  2076: [31, 32, 31, 32, 31, 30, 30, 30, 29, 29, 30, 30],
  2077: [31, 32, 31, 32, 31, 30, 30, 30, 29, 30, 29, 31],
  2078: [31, 31, 31, 32, 31, 31, 30, 29, 30, 29, 30, 30],
  2079: [31, 31, 32, 31, 31, 31, 30, 29, 30, 29, 30, 30],
  2080: [31, 32, 31, 32, 31, 30, 30, 30, 29, 29, 30, 30],
  2081: [31, 32, 31, 32, 31, 30, 30, 30, 29, 30, 29, 31],
  2082: [31, 31, 32, 31, 31, 31, 30, 29, 30, 29, 30, 30],
  2083: [31, 31, 32, 31, 31, 31, 30, 29, 30, 29, 30, 30],
  2084: [31, 31, 32, 31, 31, 30, 30, 30, 29, 30, 30, 30],
  2085: [31, 32, 31, 32, 30, 31, 30, 30, 29, 30, 30, 30],
  2086: [30, 32, 31, 32, 31, 30, 30, 30, 29, 30, 30, 30],
  2087: [31, 31, 32, 31, 31, 31, 30, 29, 30, 30, 30, 30],
  2088: [30, 31, 32, 32, 30, 31, 30, 30, 29, 30, 30, 30],
  2089: [30, 32, 31, 32, 31, 30, 30, 30, 29, 30, 30, 30],
  2090: [30, 32, 31, 32, 31, 30, 30, 30, 29, 30, 30, 30],
  2091: [31, 31, 32, 31, 31, 31, 30, 30, 29, 30, 30, 30],
  2092: [30, 31, 32, 32, 31, 30, 30, 30, 29, 30, 30, 30],
  2093: [30, 32, 31, 32, 31, 30, 30, 30, 29, 30, 30, 30],
  2094: [31, 31, 32, 31, 31, 30, 30, 30, 29, 30, 30, 30],
  2095: [31, 31, 32, 31, 31, 31, 30, 29, 30, 30, 30, 30],
};

/// AD date of 1 Baisakh 2075, the table's origin.
final DateTime _bsEpochAd = DateTime(2018, 4, 14);

int _daysInBsYear(int bsYear) =>
    bsMonthDays[bsYear]!.fold(0, (sum, d) => sum + d);

/// Converts a Gregorian [DateTime] to Bikram Sambat (year, month, day).
/// Returns null outside the supported range (BS 2075–2095, i.e.
/// AD 2018-04-14 … 2039-04-14). Callers fall back to Gregorian.
({int year, int month, int day})? gregorianToBs(DateTime ad) {
  final dayOnly = DateTime(ad.year, ad.month, ad.day);
  var diff = dayOnly.difference(_bsEpochAd).inDays;
  if (diff < 0) return null;
  var year = 2075;
  while (bsMonthDays.containsKey(year)) {
    final yearDays = _daysInBsYear(year);
    if (diff < yearDays) break;
    diff -= yearDays;
    year++;
  }
  if (!bsMonthDays.containsKey(year)) return null;
  final months = bsMonthDays[year]!;
  var month = 1;
  for (final monthDays in months) {
    if (diff < monthDays) break;
    diff -= monthDays;
    month++;
  }
  return (year: year, month: month, day: diff + 1);
}

/// User display-format preferences persisted on the profile.
class LocaleFormat {
  const LocaleFormat({this.useNepaliNumerals = false, this.useBsDates = false});

  final bool useNepaliNumerals;
  final bool useBsDates;

  static const LocaleFormat gregorianLatin = LocaleFormat();

  /// [value] with Devanagari digits when numerals are on, else unchanged.
  String number(int value) {
    final text = value.toString();
    return useNepaliNumerals ? toNepaliDigits(text) : text;
  }

  /// Any string's digits converted when numerals are on.
  String digits(String value) =>
      useNepaliNumerals ? toNepaliDigits(value) : value;

  /// `dd/mm/yyyy HH:mm` in Gregorian, or Bikram Sambat when [useBsDates]
  /// is on and the date is inside the supported BS range. Digits follow
  /// [useNepaliNumerals]. Out-of-range dates stay Gregorian (honest: the
  /// converter refuses to guess rather than showing a wrong BS date).
  String dateTime(DateTime dt) {
    final h = dt.hour.toString().padLeft(2, '0');
    final m = dt.minute.toString().padLeft(2, '0');
    final String datePart;
    final bs = useBsDates ? gregorianToBs(dt) : null;
    if (bs != null) {
      datePart =
          '${bs.day.toString().padLeft(2, '0')}/'
          '${bs.month.toString().padLeft(2, '0')}/${bs.year}';
    } else {
      datePart =
          '${dt.day.toString().padLeft(2, '0')}/'
          '${dt.month.toString().padLeft(2, '0')}/${dt.year}';
    }
    return digits('$datePart $h:$m');
  }
}
