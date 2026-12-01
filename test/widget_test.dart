import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vyavhar_register/core/constants/app_constants.dart';
import 'package:vyavhar_register/core/providers/app_providers.dart';
import 'package:vyavhar_register/data/database/app_database.dart';
import 'package:vyavhar_register/data/repositories/vyavhar_repository.dart';
import 'package:vyavhar_register/features/entry_form/entry_form_screen.dart';
import 'package:vyavhar_register/l10n/app_localizations.dart';
import 'package:vyavhar_register/main.dart';

void main() {
  testWidgets('App renders in Hindi by default and shows empty state',
      (tester) async {
    SharedPreferences.setMockInitialValues({'is_pro_unlocked': true});
    final prefs = await SharedPreferences.getInstance();
    final db = AppDatabase.forTesting(NativeDatabase.memory());

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          databaseProvider.overrideWith((ref) {
            ref.onDispose(db.close);
            return db;
          }),
        ],
        child: const VyavharRegisterApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('व्यवहार रजिस्टर'), findsOneWidget);
    expect(find.text('नया कार्यक्रम'), findsOneWidget);
  });

  testWidgets('Fast entry flow: Save & Add Next saves entry and resets form',
      (tester) async {
    SharedPreferences.setMockInitialValues({'is_pro_unlocked': true});
    final prefs = await SharedPreferences.getInstance();
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    final repo = VyavharRepository(db);

    final eventId = await repo.createEvent(
      eventType: 'shaadi',
      title: 'टेस्ट शादी',
      eventDate: DateTime.now().millisecondsSinceEpoch,
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          databaseProvider.overrideWith((ref) {
            ref.onDispose(db.close);
            return db;
          }),
        ],
        child: MaterialApp(
          locale: const Locale('hi'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: EntryFormScreen(
            eventId: eventId,
            initialDirection: AppConstants.dirReceived,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Enter person name
    await tester.enterText(
      find.byType(TextFormField).first,
      'रमेश कुमार',
    );
    // Tap quick amount chip ₹501
    await tester.tap(find.text('₹501'));
    await tester.pump();

    // Scroll to Save & Add Next and tap
    await tester.scrollUntilVisible(
      find.text('सहेजें और अगला जोड़ें'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('सहेजें और अगला जोड़ें'));
    await tester.pumpAndSettle();

    // Verify saved to DB
    final entries = await repo.getAllEntriesForEvent(eventId);
    expect(entries.length, 1);
    expect(entries.first.personName, 'रमेश कुमार');
    expect(entries.first.amount, 501);

    // Verify form cleared for next entry
    expect(find.text('रमेश कुमार'), findsNothing);
  });
}
