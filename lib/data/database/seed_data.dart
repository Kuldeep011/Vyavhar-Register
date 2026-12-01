import 'package:flutter/foundation.dart';

import '../../core/constants/app_constants.dart';
import 'app_database.dart';
import '../repositories/vyavhar_repository.dart';

/// Seeds realistic Hindi sample data ONLY in debug mode when the database is empty.
Future<void> seedDebugDataIfEmpty(AppDatabase db) async {
  if (!kDebugMode) return;
  final repo = VyavharRepository(db);
  final count = await repo.getEventCount();
  if (count > 0) return;

  final now = DateTime.now();
  final event1Id = await repo.createEvent(
    eventType: 'shaadi',
    title: 'रमेश की शादी',
    eventDate: now.subtract(const Duration(days: 30)).millisecondsSinceEpoch,
    place: 'सीतापुर',
    notes: 'बड़े बेटे की शादी का व्यवहार रजिस्टर',
  );

  final event2Id = await repo.createEvent(
    eventType: 'grih_pravesh',
    title: 'नए घर का गृह प्रवेश',
    eventDate: now.subtract(const Duration(days: 10)).millisecondsSinceEpoch,
    place: 'रामपुर',
  );

  final d1 = now.subtract(const Duration(days: 30)).millisecondsSinceEpoch;
  final d2 = now.subtract(const Duration(days: 10)).millisecondsSinceEpoch;

  await repo.createEntry(
    eventId: event1Id,
    direction: AppConstants.dirReceived,
    personName: 'श्री रामप्रसाद शर्मा',
    village: 'रामपुर',
    relation: 'mama',
    giftType: AppConstants.giftCash,
    amount: 2100,
    entryDate: d1,
  );
  await repo.createEntry(
    eventId: event1Id,
    direction: AppConstants.dirReceived,
    personName: 'सुरेश कुमार वर्मा',
    village: 'सीतापुर',
    relation: 'padosi',
    giftType: AppConstants.giftCash,
    amount: 501,
    entryDate: d1,
  );
  await repo.createEntry(
    eventId: event1Id,
    direction: AppConstants.dirReceived,
    personName: 'श्रीमती कमला देवी',
    village: 'लखीमपुर',
    relation: 'bua',
    giftType: AppConstants.giftItem,
    amount: 1100,
    itemDescription: 'साड़ी व बर्तन सेट',
    entryDate: d1,
  );
  await repo.createEntry(
    eventId: event1Id,
    direction: AppConstants.dirGiven,
    personName: 'श्री मोहनलाल गुप्ता',
    village: 'हरदोई',
    relation: 'samdhi',
    giftType: AppConstants.giftCash,
    amount: 5100,
    entryDate: d1,
  );

  await repo.createEntry(
    eventId: event2Id,
    direction: AppConstants.dirGiven,
    personName: 'श्री रामप्रसाद शर्मा',
    village: 'रामपुर',
    relation: 'mama',
    giftType: AppConstants.giftCash,
    amount: 1100,
    entryDate: d2,
  );
  await repo.createEntry(
    eventId: event2Id,
    direction: AppConstants.dirReceived,
    personName: 'राजेश तिवारी',
    village: 'सीतापुर',
    relation: 'dost',
    giftType: AppConstants.giftCash,
    amount: 1100,
    entryDate: d2,
  );
}
