// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Vyavhar Register';

  @override
  String get appSubtitle => 'Social Event Gift & Shagun Ledger';

  @override
  String get eventsTab => 'Events';

  @override
  String get lookupTab => 'Lookup';

  @override
  String get settingsTab => 'Settings';

  @override
  String get newEvent => 'New Event';

  @override
  String get editEvent => 'Edit Event';

  @override
  String get deleteEvent => 'Delete Event';

  @override
  String get deleteEventConfirm =>
      'Are you sure you want to delete this event and all its entries?';

  @override
  String get noEventsTitle => 'No events yet';

  @override
  String get noEventsSubtitle =>
      'Tap \'+\' below to create a register for Shaadi, Tilak, Bhaat, or Grih Pravesh.';

  @override
  String get receivedLabel => 'Received (आया)';

  @override
  String get givenLabel => 'Given (गया)';

  @override
  String get summaryLabel => 'Summary';

  @override
  String get netBalance => 'Net Balance';

  @override
  String entriesCount(int count) {
    return '$count entries';
  }

  @override
  String get eventType => 'Event Type';

  @override
  String get eventTitle => 'Event Title';

  @override
  String get eventTitleHint => 'e.g., Ramesh\'s Wedding';

  @override
  String get eventDate => 'Date';

  @override
  String get eventPlace => 'Village / City';

  @override
  String get eventPlaceHint => 'e.g., Sitapur';

  @override
  String get notesLabel => 'Notes (Optional)';

  @override
  String get save => 'Save';

  @override
  String get cancel => 'Cancel';

  @override
  String get delete => 'Delete';

  @override
  String get edit => 'Edit';

  @override
  String get requiredField => 'This field is required';

  @override
  String get invalidAmount => 'Enter a valid amount';

  @override
  String get typeShaadi => 'Shaadi (Wedding)';

  @override
  String get typeTilak => 'Tilak';

  @override
  String get typeBhaat => 'Bhaat';

  @override
  String get typeMundan => 'Mundan';

  @override
  String get typeGrihPravesh => 'Grih Pravesh';

  @override
  String get typeOther => 'Other';

  @override
  String get relRishtedar => 'Relative';

  @override
  String get relMama => 'Mama / Maternal';

  @override
  String get relChacha => 'Chacha / Uncle';

  @override
  String get relBua => 'Bua / Aunt';

  @override
  String get relMausi => 'Mausi';

  @override
  String get relSamdhi => 'Samdhi';

  @override
  String get relPadosi => 'Neighbour';

  @override
  String get relDost => 'Friend';

  @override
  String get relGaonWale => 'Villager';

  @override
  String get relOther => 'Other';

  @override
  String get addEntry => 'Add Entry';

  @override
  String get editEntry => 'Edit Entry';

  @override
  String get deleteEntryConfirm =>
      'Are you sure you want to delete this entry?';

  @override
  String get personName => 'Person Name';

  @override
  String get personNameHint => 'e.g., Ramprasad Sharma';

  @override
  String get villageCity => 'Village / City';

  @override
  String get villageCityHint => 'e.g., Rampur';

  @override
  String get relationLabel => 'Relation';

  @override
  String get giftTypeLabel => 'Type';

  @override
  String get cashLabel => 'Cash (₹)';

  @override
  String get itemLabel => 'Item / Gift';

  @override
  String get amountLabel => 'Amount (₹)';

  @override
  String get itemDescLabel => 'Item Description';

  @override
  String get itemDescHint => 'e.g., Clothes, Utensils, Saree, Gold';

  @override
  String get estimatedValueOptional => 'Estimated Value ₹ (Optional)';

  @override
  String get saveAndAddNext => 'Save & Add Next';

  @override
  String get entrySaved => 'Entry saved';

  @override
  String get previousExchangeTitle => 'Previous Exchange';

  @override
  String get theyGaveUs => 'They gave us';

  @override
  String get weGaveThem => 'We gave them';

  @override
  String get searchHint => 'Search by name, village or item...';

  @override
  String get searchPersonHint => 'Search by person name or village...';

  @override
  String get noEntriesYet => 'No entries yet';

  @override
  String get noPersonResults => 'No records found';

  @override
  String get allPersons => 'All Persons';

  @override
  String get weShouldReturn => 'We received more';

  @override
  String get theyOweUs => 'We gave more';

  @override
  String get settled => 'Balanced';

  @override
  String get exportPdf => 'PDF Report';

  @override
  String get exportCsv => 'Excel / CSV';

  @override
  String get exportFullRegister => 'Export Full Register';

  @override
  String get proRequiredTitle => 'Pro Feature';

  @override
  String get freeLimitMessage =>
      'Free version supports up to 2 events. Upgrade to Pro for unlimited events, PDF/Excel export, and no ads.';

  @override
  String get proExportMessage =>
      'PDF and Excel/CSV export is available in the Pro version.';

  @override
  String get upgradeToPro => 'Upgrade to Pro';

  @override
  String get restorePurchase => 'Restore Purchase';

  @override
  String get proActive => 'Pro Active (All features unlocked)';

  @override
  String get proFeaturesDesc =>
      'Unlimited events • PDF & Excel export • Ad-free (One-time purchase)';

  @override
  String get languageLabel => 'Language / भाषा';

  @override
  String get hindi => 'हिन्दी';

  @override
  String get english => 'English';

  @override
  String get appLockLabel => 'App Lock (PIN / Biometric)';

  @override
  String get appLockSubtitle => 'Require authentication when opening app';

  @override
  String get unlockTitle => 'Vyavhar Register is Locked';

  @override
  String get unlockButton => 'Unlock';

  @override
  String get biometricNotAvailable =>
      'Biometric / device PIN lock is not set up on this phone';

  @override
  String get backupRestoreTitle => 'Backup & Restore';

  @override
  String get backupDatabase => 'Export Backup File';

  @override
  String get backupSubtitle => 'Save a full copy of your register';

  @override
  String get restoreDatabase => 'Restore from Backup';

  @override
  String get restoreSubtitle => 'Import data from a previous backup file';

  @override
  String get restoreConfirm =>
      'Restoring a backup will replace your current data. Continue?';

  @override
  String get backupSuccess => 'Backup saved successfully';

  @override
  String get restoreSuccess => 'Data restored successfully';

  @override
  String get invalidBackupFile => 'Invalid backup file';

  @override
  String get privacyPolicy => 'Privacy Policy';

  @override
  String get aboutApp => 'About App';

  @override
  String get aboutDesc =>
      '100% offline Vyavhar Register. All your data stays strictly on your device.';

  @override
  String get versionLabel => 'Version';

  @override
  String get shareError => 'Could not share file';

  @override
  String get loading => 'Loading...';
}
