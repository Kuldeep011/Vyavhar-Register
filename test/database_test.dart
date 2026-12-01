import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vyavhar_register/core/constants/app_constants.dart';
import 'package:vyavhar_register/data/database/app_database.dart';
import 'package:vyavhar_register/data/repositories/vyavhar_repository.dart';

void main() {
  late AppDatabase db;
  late VyavharRepository repo;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    repo = VyavharRepository(db);
  });

  tearDown(() async {
    await db.close();
  });

  test('Event CRUD and cascade delete', () async {
    final now = DateTime.now().millisecondsSinceEpoch;
    final eventId = await repo.createEvent(
      eventType: 'shaadi',
      title: 'रमेश की शादी',
      eventDate: now,
      place: 'सीतापुर',
    );
    expect(await repo.getEventCount(), 1);

    await repo.createEntry(
      eventId: eventId,
      direction: AppConstants.dirReceived,
      personName: 'रामप्रसाद',
      relation: 'mama',
      giftType: AppConstants.giftCash,
      amount: 1100,
      entryDate: now,
    );

    await repo.updateEvent(
      id: eventId,
      eventType: 'tilak',
      title: 'रमेश का तिलक',
      eventDate: now,
      place: 'रामपुर',
    );
    final updated = await repo.getEventById(eventId);
    expect(updated?.title, 'रमेश का तिलक');
    expect(updated?.eventType, 'tilak');

    await repo.deleteEvent(eventId);
    expect(await repo.getEventCount(), 0);
    expect(await repo.getAllEntriesForEvent(eventId), isEmpty);
  });

  test('Totals, net balance, and cross-event person lookup', () async {
    final now = DateTime.now().millisecondsSinceEpoch;
    final e1 = await repo.createEvent(
      eventType: 'shaadi',
      title: 'शादी 1',
      eventDate: now,
    );
    final e2 = await repo.createEvent(
      eventType: 'grih_pravesh',
      title: 'गृह प्रवेश',
      eventDate: now,
    );

    // Received 2100 from Ramprasad in e1, 501 from Suresh in e1
    await repo.createEntry(
      eventId: e1,
      direction: AppConstants.dirReceived,
      personName: 'रामप्रसाद शर्मा',
      village: 'रामपुर',
      relation: 'mama',
      giftType: AppConstants.giftCash,
      amount: 2100,
      entryDate: now,
    );
    await repo.createEntry(
      eventId: e1,
      direction: AppConstants.dirReceived,
      personName: 'सुरेश वर्मा',
      village: 'सीतापुर',
      relation: 'padosi',
      giftType: AppConstants.giftCash,
      amount: 501,
      entryDate: now,
    );
    // Given 1100 to Ramprasad in e2
    await repo.createEntry(
      eventId: e2,
      direction: AppConstants.dirGiven,
      personName: '  रामप्रसाद   शर्मा ',
      village: 'रामपुर',
      relation: 'mama',
      giftType: AppConstants.giftCash,
      amount: 1100,
      entryDate: now,
    );

    final e1Totals = await repo.getEventTotals(e1);
    expect(e1Totals.totalReceivedCash, 2601);
    expect(e1Totals.totalGivenCash, 0);
    expect(e1Totals.receivedCount, 2);
    expect(e1Totals.netBalance, 2601);

    final history = await repo.getPersonHistory('रामप्रसाद शर्मा');
    expect(history, isNotNull);
    expect(history!.summary.totalReceived, 2100);
    expect(history.summary.totalGiven, 1100);
    expect(history.summary.netBalance, 1000);
    expect(history.items.length, 2);

    final suggestions = await repo.getPersonSuggestions('रामप्र');
    expect(suggestions.length, 1);
    expect(suggestions.first.village, 'रामपुर');
  });

  test('Performance with 5,000+ entries: fast paginated fetch and totals',
      () async {
    final now = DateTime.now().millisecondsSinceEpoch;
    final eventId = await repo.createEvent(
      eventType: 'shaadi',
      title: 'बड़ा कार्यक्रम',
      eventDate: now,
    );

    // Batch insert 5,000 entries inside a transaction
    await db.batch((batch) {
      final rows = List.generate(5000, (i) {
        final name = 'व्यक्ति $i';
        return EntriesCompanion.insert(
          eventId: eventId,
          direction: i.isEven ? AppConstants.dirReceived : AppConstants.dirGiven,
          personName: name,
          personNameNormalized: normalizeName(name),
          amount: const Value(501.0),
          entryDate: now,
          createdAt: now + i,
        );
      });
      batch.insertAll(db.entries, rows);
    });

    final sw = Stopwatch()..start();
    final totals = await repo.getEventTotals(eventId);
    final page = await repo.getEntriesPage(
      eventId: eventId,
      direction: AppConstants.dirReceived,
      limit: 50,
      offset: 0,
    );
    sw.stop();

    expect(totals.totalEntries, 5000);
    expect(page.length, 50);
    expect(sw.elapsedMilliseconds, lessThan(500));
  });
}
