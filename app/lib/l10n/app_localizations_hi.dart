// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Hindi (`hi`).
class AppLocalizationsHi extends AppLocalizations {
  AppLocalizationsHi([String locale = 'hi']) : super(locale);

  @override
  String get appTitle => 'Shortlist';

  @override
  String get tagline => 'Read the shortlisted. Aim to be shortlisted.';

  @override
  String get onboardingTitle => 'अपना दैनिक ब्रीफ सेट करें';

  @override
  String get inviteCodeLabel => 'इनवाइट कोड';

  @override
  String get inviteCodeHint => 'जैसे SHORTLIST2026';

  @override
  String get verifyAndContinue => 'सत्यापित करें और आगे बढ़ें';

  @override
  String get priorityExamLabel => 'प्राथमिक परीक्षा';

  @override
  String get languageLabel => 'पढ़ने की भाषा';

  @override
  String get homeDistrictLabel => 'गृह जिला (वैकल्पिक)';

  @override
  String get degreeLabel => 'डिग्री / विषय (वैकल्पिक)';

  @override
  String get hobbyLabel => 'रुचि / हॉबी (वैकल्पिक)';

  @override
  String get todayTitle => 'आज';

  @override
  String readProgress(int read, int total) {
    return '$total में से $read पढ़े';
  }

  @override
  String get doneForToday => 'आज का पठन पूरा';

  @override
  String get doneForTodaySubtitle =>
      'आपने आज की शॉर्टलिस्ट की गई खबरें पढ़ ली हैं। अब दोहराव करें।';

  @override
  String get mustRead => 'अवश्य पढ़ें';

  @override
  String get skim => 'संक्षिप्त';

  @override
  String get whyItMatters => 'परीक्षा के लिए महत्व';

  @override
  String get sourceLink => 'मूल स्रोत';

  @override
  String get reportMistake => 'गलती रिपोर्ट करें';

  @override
  String get reportSent => 'रिपोर्ट दर्ज की गई। धन्यवाद।';

  @override
  String get discussWithAi => 'AI से चर्चा करें';

  @override
  String get markAsRead => 'पढ़ा हुआ चिह्नित करें';

  @override
  String get alreadyRead => 'पढ़ा गया';

  @override
  String get offlineBanner => 'ऑफ़लाइन — सहेजी गई खबरें';

  @override
  String get emptyFeed => 'आज के लिए कोई स्वीकृत खबर नहीं है। रीफ़्रेश करें।';

  @override
  String get errorFeed => 'खबरें लोड नहीं हो सकीं। कनेक्शन जांचें।';

  @override
  String get retry => 'पुनः प्रयास करें';

  @override
  String get settingsTitle => 'सेटिंग्स';

  @override
  String get notificationsLabel => 'दैनिक समाचार सूचनाएं';

  @override
  String get notificationRationaleTitle => 'ज़रूरी खबरों से अपडेट रहें';

  @override
  String get notificationRationaleBody =>
      'Shortlist दिन में अधिकतम 3 अलर्ट भेजता है (रात 10 से सुबह 7 IST तक कोई अलर्ट नहीं)।';

  @override
  String get allowNotifications => 'अनुमति दें';

  @override
  String get notNow => 'अभी नहीं';

  @override
  String get deleteMyData => 'मेरा स्थानीय डेटा हटाएं';

  @override
  String get deleteConfirm =>
      'इससे इस फ़ोन से आपकी प्रोफ़ाइल और सहेजी गई खबरें हट जाएंगी।';

  @override
  String get cancel => 'रद्द करें';

  @override
  String get delete => 'हटाएं';

  @override
  String get appVersion => 'ऐप संस्करण';

  @override
  String get correctionBadge => 'संशोधन';
}
