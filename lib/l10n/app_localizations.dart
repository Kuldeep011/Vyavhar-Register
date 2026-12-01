import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_hi.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('hi'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In hi, this message translates to:
  /// **'व्यवहार रजिस्टर'**
  String get appTitle;

  /// No description provided for @appSubtitle.
  ///
  /// In hi, this message translates to:
  /// **'शादी, तिलक व सामाजिक व्यवहार का हिसाब'**
  String get appSubtitle;

  /// No description provided for @eventsTab.
  ///
  /// In hi, this message translates to:
  /// **'कार्यक्रम'**
  String get eventsTab;

  /// No description provided for @lookupTab.
  ///
  /// In hi, this message translates to:
  /// **'हिसाब खोजें'**
  String get lookupTab;

  /// No description provided for @settingsTab.
  ///
  /// In hi, this message translates to:
  /// **'सेटिंग्स'**
  String get settingsTab;

  /// No description provided for @newEvent.
  ///
  /// In hi, this message translates to:
  /// **'नया कार्यक्रम'**
  String get newEvent;

  /// No description provided for @editEvent.
  ///
  /// In hi, this message translates to:
  /// **'कार्यक्रम बदलें'**
  String get editEvent;

  /// No description provided for @deleteEvent.
  ///
  /// In hi, this message translates to:
  /// **'कार्यक्रम हटाएं'**
  String get deleteEvent;

  /// No description provided for @deleteEventConfirm.
  ///
  /// In hi, this message translates to:
  /// **'क्या आप वाकई इस कार्यक्रम और इसकी सभी प्रविष्टियों को हटाना चाहते हैं?'**
  String get deleteEventConfirm;

  /// No description provided for @noEventsTitle.
  ///
  /// In hi, this message translates to:
  /// **'अभी कोई कार्यक्रम नहीं है'**
  String get noEventsTitle;

  /// No description provided for @noEventsSubtitle.
  ///
  /// In hi, this message translates to:
  /// **'नीचे \'+\' बटन दबाकर शादी, तिलक, भात या गृह प्रवेश का रजिस्टर बनाएं।'**
  String get noEventsSubtitle;

  /// No description provided for @receivedLabel.
  ///
  /// In hi, this message translates to:
  /// **'आया'**
  String get receivedLabel;

  /// No description provided for @givenLabel.
  ///
  /// In hi, this message translates to:
  /// **'गया'**
  String get givenLabel;

  /// No description provided for @summaryLabel.
  ///
  /// In hi, this message translates to:
  /// **'सारांश'**
  String get summaryLabel;

  /// No description provided for @netBalance.
  ///
  /// In hi, this message translates to:
  /// **'बाकी / अंतर'**
  String get netBalance;

  /// No description provided for @entriesCount.
  ///
  /// In hi, this message translates to:
  /// **'{count} प्रविष्टियां'**
  String entriesCount(int count);

  /// No description provided for @eventType.
  ///
  /// In hi, this message translates to:
  /// **'कार्यक्रम का प्रकार'**
  String get eventType;

  /// No description provided for @eventTitle.
  ///
  /// In hi, this message translates to:
  /// **'कार्यक्रम का नाम'**
  String get eventTitle;

  /// No description provided for @eventTitleHint.
  ///
  /// In hi, this message translates to:
  /// **'जैसे: रमेश की शादी'**
  String get eventTitleHint;

  /// No description provided for @eventDate.
  ///
  /// In hi, this message translates to:
  /// **'तारीख'**
  String get eventDate;

  /// No description provided for @eventPlace.
  ///
  /// In hi, this message translates to:
  /// **'गाँव / शहर'**
  String get eventPlace;

  /// No description provided for @eventPlaceHint.
  ///
  /// In hi, this message translates to:
  /// **'जैसे: सीतापुर'**
  String get eventPlaceHint;

  /// No description provided for @notesLabel.
  ///
  /// In hi, this message translates to:
  /// **'नोट / टिप्पणी (वैकल्पिक)'**
  String get notesLabel;

  /// No description provided for @save.
  ///
  /// In hi, this message translates to:
  /// **'सहेजें'**
  String get save;

  /// No description provided for @cancel.
  ///
  /// In hi, this message translates to:
  /// **'रद्द करें'**
  String get cancel;

  /// No description provided for @delete.
  ///
  /// In hi, this message translates to:
  /// **'हटाएं'**
  String get delete;

  /// No description provided for @edit.
  ///
  /// In hi, this message translates to:
  /// **'बदलें'**
  String get edit;

  /// No description provided for @requiredField.
  ///
  /// In hi, this message translates to:
  /// **'यह भरना ज़रूरी है'**
  String get requiredField;

  /// No description provided for @invalidAmount.
  ///
  /// In hi, this message translates to:
  /// **'सही राशि दर्ज करें'**
  String get invalidAmount;

  /// No description provided for @typeShaadi.
  ///
  /// In hi, this message translates to:
  /// **'शादी'**
  String get typeShaadi;

  /// No description provided for @typeTilak.
  ///
  /// In hi, this message translates to:
  /// **'तिलक'**
  String get typeTilak;

  /// No description provided for @typeBhaat.
  ///
  /// In hi, this message translates to:
  /// **'भात'**
  String get typeBhaat;

  /// No description provided for @typeMundan.
  ///
  /// In hi, this message translates to:
  /// **'मुंडन'**
  String get typeMundan;

  /// No description provided for @typeGrihPravesh.
  ///
  /// In hi, this message translates to:
  /// **'गृह प्रवेश'**
  String get typeGrihPravesh;

  /// No description provided for @typeOther.
  ///
  /// In hi, this message translates to:
  /// **'अन्य'**
  String get typeOther;

  /// No description provided for @relRishtedar.
  ///
  /// In hi, this message translates to:
  /// **'रिश्तेदार'**
  String get relRishtedar;

  /// No description provided for @relMama.
  ///
  /// In hi, this message translates to:
  /// **'मामा / ननिहाल'**
  String get relMama;

  /// No description provided for @relChacha.
  ///
  /// In hi, this message translates to:
  /// **'चाचा / ताऊ'**
  String get relChacha;

  /// No description provided for @relBua.
  ///
  /// In hi, this message translates to:
  /// **'बुआ / फूफा'**
  String get relBua;

  /// No description provided for @relMausi.
  ///
  /// In hi, this message translates to:
  /// **'मौसी / मौसा'**
  String get relMausi;

  /// No description provided for @relSamdhi.
  ///
  /// In hi, this message translates to:
  /// **'समधी'**
  String get relSamdhi;

  /// No description provided for @relPadosi.
  ///
  /// In hi, this message translates to:
  /// **'पड़ोसी'**
  String get relPadosi;

  /// No description provided for @relDost.
  ///
  /// In hi, this message translates to:
  /// **'दोस्त / मित्र'**
  String get relDost;

  /// No description provided for @relGaonWale.
  ///
  /// In hi, this message translates to:
  /// **'गाँव वाले'**
  String get relGaonWale;

  /// No description provided for @relOther.
  ///
  /// In hi, this message translates to:
  /// **'अन्य'**
  String get relOther;

  /// No description provided for @addEntry.
  ///
  /// In hi, this message translates to:
  /// **'नई प्रविष्टि'**
  String get addEntry;

  /// No description provided for @editEntry.
  ///
  /// In hi, this message translates to:
  /// **'प्रविष्टि बदलें'**
  String get editEntry;

  /// No description provided for @deleteEntryConfirm.
  ///
  /// In hi, this message translates to:
  /// **'क्या आप इस प्रविष्टि को हटाना चाहते हैं?'**
  String get deleteEntryConfirm;

  /// No description provided for @personName.
  ///
  /// In hi, this message translates to:
  /// **'व्यक्ति का नाम'**
  String get personName;

  /// No description provided for @personNameHint.
  ///
  /// In hi, this message translates to:
  /// **'जैसे: श्री रामप्रसाद शर्मा'**
  String get personNameHint;

  /// No description provided for @villageCity.
  ///
  /// In hi, this message translates to:
  /// **'गाँव / शहर'**
  String get villageCity;

  /// No description provided for @villageCityHint.
  ///
  /// In hi, this message translates to:
  /// **'जैसे: रामपुर'**
  String get villageCityHint;

  /// No description provided for @relationLabel.
  ///
  /// In hi, this message translates to:
  /// **'रिश्ता'**
  String get relationLabel;

  /// No description provided for @giftTypeLabel.
  ///
  /// In hi, this message translates to:
  /// **'प्रकार'**
  String get giftTypeLabel;

  /// No description provided for @cashLabel.
  ///
  /// In hi, this message translates to:
  /// **'नकद (₹)'**
  String get cashLabel;

  /// No description provided for @itemLabel.
  ///
  /// In hi, this message translates to:
  /// **'सामान / उपहार'**
  String get itemLabel;

  /// No description provided for @amountLabel.
  ///
  /// In hi, this message translates to:
  /// **'राशि (₹)'**
  String get amountLabel;

  /// No description provided for @itemDescLabel.
  ///
  /// In hi, this message translates to:
  /// **'सामान का विवरण'**
  String get itemDescLabel;

  /// No description provided for @itemDescHint.
  ///
  /// In hi, this message translates to:
  /// **'जैसे: कपड़ा, बर्तन, साड़ी, सोना'**
  String get itemDescHint;

  /// No description provided for @estimatedValueOptional.
  ///
  /// In hi, this message translates to:
  /// **'अनुमानित मूल्य ₹ (वैकल्पिक)'**
  String get estimatedValueOptional;

  /// No description provided for @saveAndAddNext.
  ///
  /// In hi, this message translates to:
  /// **'सहेजें और अगला जोड़ें'**
  String get saveAndAddNext;

  /// No description provided for @entrySaved.
  ///
  /// In hi, this message translates to:
  /// **'प्रविष्टि सहेजी गई'**
  String get entrySaved;

  /// No description provided for @previousExchangeTitle.
  ///
  /// In hi, this message translates to:
  /// **'पिछला व्यवहार'**
  String get previousExchangeTitle;

  /// No description provided for @theyGaveUs.
  ///
  /// In hi, this message translates to:
  /// **'इन्होंने हमें दिया'**
  String get theyGaveUs;

  /// No description provided for @weGaveThem.
  ///
  /// In hi, this message translates to:
  /// **'हमने इन्हें दिया'**
  String get weGaveThem;

  /// No description provided for @searchHint.
  ///
  /// In hi, this message translates to:
  /// **'नाम, गाँव या सामान से खोजें...'**
  String get searchHint;

  /// No description provided for @searchPersonHint.
  ///
  /// In hi, this message translates to:
  /// **'व्यक्ति या गाँव का नाम लिखें...'**
  String get searchPersonHint;

  /// No description provided for @noEntriesYet.
  ///
  /// In hi, this message translates to:
  /// **'अभी कोई प्रविष्टि नहीं है'**
  String get noEntriesYet;

  /// No description provided for @noPersonResults.
  ///
  /// In hi, this message translates to:
  /// **'कोई रिकॉर्ड नहीं मिला'**
  String get noPersonResults;

  /// No description provided for @allPersons.
  ///
  /// In hi, this message translates to:
  /// **'सभी व्यक्ति'**
  String get allPersons;

  /// No description provided for @weShouldReturn.
  ///
  /// In hi, this message translates to:
  /// **'हमें लौटाना है'**
  String get weShouldReturn;

  /// No description provided for @theyOweUs.
  ///
  /// In hi, this message translates to:
  /// **'इनसे लेना बाकी'**
  String get theyOweUs;

  /// No description provided for @settled.
  ///
  /// In hi, this message translates to:
  /// **'बराबर'**
  String get settled;

  /// No description provided for @exportPdf.
  ///
  /// In hi, this message translates to:
  /// **'PDF रिपोर्ट'**
  String get exportPdf;

  /// No description provided for @exportCsv.
  ///
  /// In hi, this message translates to:
  /// **'Excel / CSV'**
  String get exportCsv;

  /// No description provided for @exportFullRegister.
  ///
  /// In hi, this message translates to:
  /// **'पूरा रजिस्टर एक्सपोर्ट करें'**
  String get exportFullRegister;

  /// No description provided for @proRequiredTitle.
  ///
  /// In hi, this message translates to:
  /// **'प्रो (Pro) सुविधा'**
  String get proRequiredTitle;

  /// No description provided for @freeLimitMessage.
  ///
  /// In hi, this message translates to:
  /// **'मुफ़्त संस्करण में अधिकतम 2 कार्यक्रम बनाए जा सकते हैं। असीमित कार्यक्रम, PDF/Excel एक्सपोर्ट और विज्ञापन हटाने के लिए Pro लें।'**
  String get freeLimitMessage;

  /// No description provided for @proExportMessage.
  ///
  /// In hi, this message translates to:
  /// **'PDF और Excel/CSV एक्सपोर्ट केवल Pro संस्करण में उपलब्ध है।'**
  String get proExportMessage;

  /// No description provided for @upgradeToPro.
  ///
  /// In hi, this message translates to:
  /// **'Pro अपग्रेड करें'**
  String get upgradeToPro;

  /// No description provided for @restorePurchase.
  ///
  /// In hi, this message translates to:
  /// **'खरीदारी रीस्टोर करें'**
  String get restorePurchase;

  /// No description provided for @proActive.
  ///
  /// In hi, this message translates to:
  /// **'Pro सक्रिय है (सभी सुविधाएं खुली हैं)'**
  String get proActive;

  /// No description provided for @proFeaturesDesc.
  ///
  /// In hi, this message translates to:
  /// **'असीमित कार्यक्रम • PDF व Excel एक्सपोर्ट • कोई विज्ञापन नहीं (एक बार का भुगतान)'**
  String get proFeaturesDesc;

  /// No description provided for @languageLabel.
  ///
  /// In hi, this message translates to:
  /// **'भाषा / Language'**
  String get languageLabel;

  /// No description provided for @hindi.
  ///
  /// In hi, this message translates to:
  /// **'हिन्दी'**
  String get hindi;

  /// No description provided for @english.
  ///
  /// In hi, this message translates to:
  /// **'English'**
  String get english;

  /// No description provided for @appLockLabel.
  ///
  /// In hi, this message translates to:
  /// **'ऐप लॉक (पिन / फिंगरप्रिंट)'**
  String get appLockLabel;

  /// No description provided for @appLockSubtitle.
  ///
  /// In hi, this message translates to:
  /// **'ऐप खोलते समय सुरक्षा जांच'**
  String get appLockSubtitle;

  /// No description provided for @unlockTitle.
  ///
  /// In hi, this message translates to:
  /// **'व्यवहार रजिस्टर लॉक है'**
  String get unlockTitle;

  /// No description provided for @unlockButton.
  ///
  /// In hi, this message translates to:
  /// **'अनलॉक करें'**
  String get unlockButton;

  /// No description provided for @biometricNotAvailable.
  ///
  /// In hi, this message translates to:
  /// **'इस फोन में बायोमेट्रिक/पिन लॉक उपलब्ध नहीं है'**
  String get biometricNotAvailable;

  /// No description provided for @backupRestoreTitle.
  ///
  /// In hi, this message translates to:
  /// **'बैकअप और रीस्टोर'**
  String get backupRestoreTitle;

  /// No description provided for @backupDatabase.
  ///
  /// In hi, this message translates to:
  /// **'डेटा बैकअप सहेजें'**
  String get backupDatabase;

  /// No description provided for @backupSubtitle.
  ///
  /// In hi, this message translates to:
  /// **'पूरा डेटा एक फ़ाइल में सुरक्षित रखें'**
  String get backupSubtitle;

  /// No description provided for @restoreDatabase.
  ///
  /// In hi, this message translates to:
  /// **'बैकअप वापस लाएं (रीस्टोर)'**
  String get restoreDatabase;

  /// No description provided for @restoreSubtitle.
  ///
  /// In hi, this message translates to:
  /// **'पुरानी बैकअप फ़ाइल से डेटा वापस लाएं'**
  String get restoreSubtitle;

  /// No description provided for @restoreConfirm.
  ///
  /// In hi, this message translates to:
  /// **'बैकअप रीस्टोर करने से वर्तमान डेटा बदल जाएगा। क्या आप आगे बढ़ना चाहते हैं?'**
  String get restoreConfirm;

  /// No description provided for @backupSuccess.
  ///
  /// In hi, this message translates to:
  /// **'बैकअप सफलतापूर्वक सहेजा गया'**
  String get backupSuccess;

  /// No description provided for @restoreSuccess.
  ///
  /// In hi, this message translates to:
  /// **'डेटा सफलतापूर्वक रीस्टोर हो गया'**
  String get restoreSuccess;

  /// No description provided for @invalidBackupFile.
  ///
  /// In hi, this message translates to:
  /// **'अमान्य बैकअप फ़ाइल'**
  String get invalidBackupFile;

  /// No description provided for @privacyPolicy.
  ///
  /// In hi, this message translates to:
  /// **'गोपनीयता नीति (Privacy Policy)'**
  String get privacyPolicy;

  /// No description provided for @aboutApp.
  ///
  /// In hi, this message translates to:
  /// **'ऐप के बारे में'**
  String get aboutApp;

  /// No description provided for @aboutDesc.
  ///
  /// In hi, this message translates to:
  /// **'100% ऑफ़लाइन व्यवहार रजिस्टर। आपका सारा डेटा केवल आपके फ़ोन में रहता है।'**
  String get aboutDesc;

  /// No description provided for @versionLabel.
  ///
  /// In hi, this message translates to:
  /// **'संस्करण'**
  String get versionLabel;

  /// No description provided for @shareError.
  ///
  /// In hi, this message translates to:
  /// **'फ़ाइल साझा करने में समस्या आई'**
  String get shareError;

  /// No description provided for @loading.
  ///
  /// In hi, this message translates to:
  /// **'लोड हो रहा है...'**
  String get loading;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'hi'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'hi':
      return AppLocalizationsHi();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
