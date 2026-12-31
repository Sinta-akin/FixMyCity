// Phase 8 — honest l10n formatting: Nepali numerals + Bikram Sambat dates.
// BS anchors cross-checked against nepali-datetime (pip):
// 1 Baisakh 2081 = 2024-04-13, 2082 = 2025-04-14, 2083 = 2026-04-14.
import 'package:flutter_test/flutter_test.dart';
import 'package:fixmycity/core/utils/locale_format.dart';

void main() {
  group('toNepaliDigits', () {
    test('converts every ASCII digit, leaves other chars', () {
      expect(toNepaliDigits('0123456789'), '०१२३४५६७८९');
      expect(toNepaliDigits('FMS-2841'), 'FMS-२८४१');
      expect(toNepaliDigits('no digits'), 'no digits');
      expect(toNepaliDigits(''), '');
    });
  });

  group('gregorianToBs anchors', () {
    test('Nepali New Year dates', () {
      expect(gregorianToBs(DateTime(2024, 4, 13)), (
        year: 2081,
        month: 1,
        day: 1,
      ));
      expect(gregorianToBs(DateTime(2025, 4, 14)), (
        year: 2082,
        month: 1,
        day: 1,
      ));
      expect(gregorianToBs(DateTime(2026, 4, 14)), (
        year: 2083,
        month: 1,
        day: 1,
      ));
      expect(gregorianToBs(DateTime(2023, 4, 14)), (
        year: 2080,
        month: 1,
        day: 1,
      ));
    });

    test('mid-year dates (python round-trip verified)', () {
      expect(gregorianToBs(DateTime(2026, 12, 13)), (
        year: 2083,
        month: 8,
        day: 27,
      ));
      expect(gregorianToBs(DateTime(2025, 11, 7)), (
        year: 2082,
        month: 7,
        day: 21,
      ));
      expect(gregorianToBs(DateTime(2023, 1, 1)), (
        year: 2079,
        month: 9,
        day: 17,
      ));
      expect(gregorianToBs(DateTime(2026, 3, 31)), (
        year: 2082,
        month: 12,
        day: 17,
      ));
    });

    test('range edges (python-verified)', () {
      expect(gregorianToBs(DateTime(2039, 4, 14)), (
        year: 2095,
        month: 12,
        day: 30,
      ));
      expect(gregorianToBs(DateTime(2018, 4, 14)), (
        year: 2075,
        month: 1,
        day: 1,
      ));
    });

    test('out of supported range returns null (no guessing)', () {
      expect(gregorianToBs(DateTime(2018, 4, 13)), isNull); // before epoch
      expect(gregorianToBs(DateTime(2039, 4, 15)), isNull); // after 2095
    });

    test('table sanity: every year sums 365 or 366', () {
      for (final entry in bsMonthDays.entries) {
        final sum = entry.value.fold<int>(0, (a, b) => a + b);
        expect(sum, inInclusiveRange(365, 366), reason: 'BS ${entry.key}');
        expect(entry.value.length, 12);
      }
    });
  });

  group('LocaleFormat', () {
    final dt = DateTime(2024, 4, 13, 9, 5);
    test('gregorian latin default', () {
      const f = LocaleFormat.gregorianLatin;
      expect(f.dateTime(dt), '13/04/2024 09:05');
      expect(f.number(340), '340');
    });
    test('BS dates, latin digits', () {
      const f = LocaleFormat(useBsDates: true);
      expect(f.dateTime(dt), '01/01/2081 09:05');
    });
    test('BS dates + Nepali numerals', () {
      const f = LocaleFormat(useNepaliNumerals: true, useBsDates: true);
      expect(f.dateTime(dt), '०१/०१/२०८१ ०९:०५');
      expect(f.number(340), '३४०');
    });
    test('gregorian + Nepali numerals', () {
      const f = LocaleFormat(useNepaliNumerals: true);
      expect(f.dateTime(dt), '१३/०४/२०२४ ०९:०५');
    });
    test('out-of-range falls back to Gregorian (with digits if on)', () {
      const f = LocaleFormat(useBsDates: true);
      expect(f.dateTime(DateTime(2050, 1, 1, 9, 5)), '01/01/2050 09:05');
    });
  });
}
