// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Hindi (`hi`).
class AppLocalizationsHi extends AppLocalizations {
  AppLocalizationsHi([String locale = 'hi']) : super(locale);

  @override
  String get appTitle => 'व्यवहार रजिस्टर';

  @override
  String get appSubtitle => 'शादी, तिलक व सामाजिक व्यवहार का हिसाब';

  @override
  String get eventsTab => 'कार्यक्रम';

  @override
  String get lookupTab => 'हिसाब खोजें';

  @override
  String get settingsTab => 'सेटिंग्स';

  @override
  String get newEvent => 'नया कार्यक्रम';

  @override
  String get editEvent => 'कार्यक्रम बदलें';

  @override
  String get deleteEvent => 'कार्यक्रम हटाएं';

  @override
  String get deleteEventConfirm =>
      'क्या आप वाकई इस कार्यक्रम और इसकी सभी प्रविष्टियों को हटाना चाहते हैं?';

  @override
  String get noEventsTitle => 'अभी कोई कार्यक्रम नहीं है';

  @override
  String get noEventsSubtitle =>
      'नीचे \'+\' बटन दबाकर शादी, तिलक, भात या गृह प्रवेश का रजिस्टर बनाएं।';

  @override
  String get receivedLabel => 'आया';

  @override
  String get givenLabel => 'गया';

  @override
  String get summaryLabel => 'सारांश';

  @override
  String get netBalance => 'बाकी / अंतर';

  @override
  String entriesCount(int count) {
    return '$count प्रविष्टियां';
  }

  @override
  String get eventType => 'कार्यक्रम का प्रकार';

  @override
  String get eventTitle => 'कार्यक्रम का नाम';

  @override
  String get eventTitleHint => 'जैसे: रमेश की शादी';

  @override
  String get eventDate => 'तारीख';

  @override
  String get eventPlace => 'गाँव / शहर';

  @override
  String get eventPlaceHint => 'जैसे: सीतापुर';

  @override
  String get notesLabel => 'नोट / टिप्पणी (वैकल्पिक)';

  @override
  String get save => 'सहेजें';

  @override
  String get cancel => 'रद्द करें';

  @override
  String get delete => 'हटाएं';

  @override
  String get edit => 'बदलें';

  @override
  String get requiredField => 'यह भरना ज़रूरी है';

  @override
  String get invalidAmount => 'सही राशि दर्ज करें';

  @override
  String get typeShaadi => 'शादी';

  @override
  String get typeTilak => 'तिलक';

  @override
  String get typeBhaat => 'भात';

  @override
  String get typeMundan => 'मुंडन';

  @override
  String get typeGrihPravesh => 'गृह प्रवेश';

  @override
  String get typeOther => 'अन्य';

  @override
  String get relRishtedar => 'रिश्तेदार';

  @override
  String get relMama => 'मामा / ननिहाल';

  @override
  String get relChacha => 'चाचा / ताऊ';

  @override
  String get relBua => 'बुआ / फूफा';

  @override
  String get relMausi => 'मौसी / मौसा';

  @override
  String get relSamdhi => 'समधी';

  @override
  String get relPadosi => 'पड़ोसी';

  @override
  String get relDost => 'दोस्त / मित्र';

  @override
  String get relGaonWale => 'गाँव वाले';

  @override
  String get relOther => 'अन्य';

  @override
  String get addEntry => 'नई प्रविष्टि';

  @override
  String get editEntry => 'प्रविष्टि बदलें';

  @override
  String get deleteEntryConfirm => 'क्या आप इस प्रविष्टि को हटाना चाहते हैं?';

  @override
  String get personName => 'व्यक्ति का नाम';

  @override
  String get personNameHint => 'जैसे: श्री रामप्रसाद शर्मा';

  @override
  String get villageCity => 'गाँव / शहर';

  @override
  String get villageCityHint => 'जैसे: रामपुर';

  @override
  String get relationLabel => 'रिश्ता';

  @override
  String get giftTypeLabel => 'प्रकार';

  @override
  String get cashLabel => 'नकद (₹)';

  @override
  String get itemLabel => 'सामान / उपहार';

  @override
  String get amountLabel => 'राशि (₹)';

  @override
  String get itemDescLabel => 'सामान का विवरण';

  @override
  String get itemDescHint => 'जैसे: कपड़ा, बर्तन, साड़ी, सोना';

  @override
  String get estimatedValueOptional => 'अनुमानित मूल्य ₹ (वैकल्पिक)';

  @override
  String get saveAndAddNext => 'सहेजें और अगला जोड़ें';

  @override
  String get entrySaved => 'प्रविष्टि सहेजी गई';

  @override
  String get previousExchangeTitle => 'पिछला व्यवहार';

  @override
  String get theyGaveUs => 'इन्होंने हमें दिया';

  @override
  String get weGaveThem => 'हमने इन्हें दिया';

  @override
  String get searchHint => 'नाम, गाँव या सामान से खोजें...';

  @override
  String get searchPersonHint => 'व्यक्ति या गाँव का नाम लिखें...';

  @override
  String get noEntriesYet => 'अभी कोई प्रविष्टि नहीं है';

  @override
  String get noPersonResults => 'कोई रिकॉर्ड नहीं मिला';

  @override
  String get allPersons => 'सभी व्यक्ति';

  @override
  String get weShouldReturn => 'हमें लौटाना है';

  @override
  String get theyOweUs => 'इनसे लेना बाकी';

  @override
  String get settled => 'बराबर';

  @override
  String get exportPdf => 'PDF रिपोर्ट';

  @override
  String get exportCsv => 'Excel / CSV';

  @override
  String get exportFullRegister => 'पूरा रजिस्टर एक्सपोर्ट करें';

  @override
  String get proRequiredTitle => 'प्रो (Pro) सुविधा';

  @override
  String get freeLimitMessage =>
      'मुफ़्त संस्करण में अधिकतम 2 कार्यक्रम बनाए जा सकते हैं। असीमित कार्यक्रम, PDF/Excel एक्सपोर्ट और विज्ञापन हटाने के लिए Pro लें।';

  @override
  String get proExportMessage =>
      'PDF और Excel/CSV एक्सपोर्ट केवल Pro संस्करण में उपलब्ध है।';

  @override
  String get upgradeToPro => 'Pro अपग्रेड करें';

  @override
  String get restorePurchase => 'खरीदारी रीस्टोर करें';

  @override
  String get proActive => 'Pro सक्रिय है (सभी सुविधाएं खुली हैं)';

  @override
  String get proFeaturesDesc =>
      'असीमित कार्यक्रम • PDF व Excel एक्सपोर्ट • कोई विज्ञापन नहीं (एक बार का भुगतान)';

  @override
  String get languageLabel => 'भाषा / Language';

  @override
  String get hindi => 'हिन्दी';

  @override
  String get english => 'English';

  @override
  String get appLockLabel => 'ऐप लॉक (पिन / फिंगरप्रिंट)';

  @override
  String get appLockSubtitle => 'ऐप खोलते समय सुरक्षा जांच';

  @override
  String get unlockTitle => 'व्यवहार रजिस्टर लॉक है';

  @override
  String get unlockButton => 'अनलॉक करें';

  @override
  String get biometricNotAvailable =>
      'इस फोन में बायोमेट्रिक/पिन लॉक उपलब्ध नहीं है';

  @override
  String get backupRestoreTitle => 'बैकअप और रीस्टोर';

  @override
  String get backupDatabase => 'डेटा बैकअप सहेजें';

  @override
  String get backupSubtitle => 'पूरा डेटा एक फ़ाइल में सुरक्षित रखें';

  @override
  String get restoreDatabase => 'बैकअप वापस लाएं (रीस्टोर)';

  @override
  String get restoreSubtitle => 'पुरानी बैकअप फ़ाइल से डेटा वापस लाएं';

  @override
  String get restoreConfirm =>
      'बैकअप रीस्टोर करने से वर्तमान डेटा बदल जाएगा। क्या आप आगे बढ़ना चाहते हैं?';

  @override
  String get backupSuccess => 'बैकअप सफलतापूर्वक सहेजा गया';

  @override
  String get restoreSuccess => 'डेटा सफलतापूर्वक रीस्टोर हो गया';

  @override
  String get invalidBackupFile => 'अमान्य बैकअप फ़ाइल';

  @override
  String get privacyPolicy => 'गोपनीयता नीति (Privacy Policy)';

  @override
  String get aboutApp => 'ऐप के बारे में';

  @override
  String get aboutDesc =>
      '100% ऑफ़लाइन व्यवहार रजिस्टर। आपका सारा डेटा केवल आपके फ़ोन में रहता है।';

  @override
  String get versionLabel => 'संस्करण';

  @override
  String get shareError => 'फ़ाइल साझा करने में समस्या आई';

  @override
  String get loading => 'लोड हो रहा है...';
}
