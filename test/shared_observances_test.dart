import 'package:ethio_greg_dual_calendar/ethio_greg_dual_calendar.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final shared = SharedObservances.all;

  test('nothing is claimed as a day off', () {
    // Whether a date is a day off is jurisdictional, and this package cannot
    // know the jurisdiction. Asserting it would be wrong for some users.
    for (final holiday in shared.holidays) {
      expect(holiday.isWorkFree, isFalse, reason: holiday.id);
    }
    expect(shared.isHoliday(DateTime(2026)), isTrue);
    expect(shared.isWorkFree(DateTime(2026)), isFalse);
  });

  test('a host marks the ones its jurisdiction observes', () {
    final withNewYearOff = shared.override([
      shared.holidays
          .firstWhere((h) => h.id == 'shared.new_year')
          .copyWith(isWorkFree: true),
    ]);

    expect(withNewYearOff.isWorkFree(DateTime(2026)), isTrue);
    expect(withNewYearOff.holidays, hasLength(shared.holidays.length));
  });

  test('ids are namespaced and unique, and every one names itself', () {
    final ids = shared.holidays.map((h) => h.id).toList();
    expect(ids.toSet(), hasLength(ids.length));
    for (final holiday in shared.holidays) {
      expect(holiday.id, startsWith('shared.'));
      expect(holiday.name(), isNot(holiday.id));
    }
  });

  test('composes with the Ethiopian set, Labour Day aside', () {
    // Both sets carry 1 May, so a naive merge double-counts it — the doc
    // says to suppress one, and this is what that looks like.
    final naive = EthiopianHolidays.statutory.merge(shared);
    expect(naive.on(DateTime(2026, 5)), hasLength(2));

    final combined = EthiopianHolidays.statutory
        .merge(shared.without({'shared.labour_day'}));
    expect(combined.on(DateTime(2026, 5)).single.id, 'et.labour_day');
    expect(combined.isWorkFree(DateTime(2026, 5)), isTrue);

    // Christmas Day and Genna are different days and both survive.
    expect(combined.on(DateTime(2026, 12, 25)).single.id, 'shared.christmas');
    expect(combined.on(DateTime(2026, 1, 7)).single.id, 'et.genna');
  });
}
