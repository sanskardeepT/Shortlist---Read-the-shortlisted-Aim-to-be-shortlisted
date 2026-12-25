// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Marathi (`mr`).
class AppLocalizationsMr extends AppLocalizations {
  AppLocalizationsMr([String locale = 'mr']) : super(locale);

  @override
  String get appTitle => 'Shortlist';

  @override
  String get tagline => 'Read the shortlisted. Aim to be shortlisted.';

  @override
  String get onboardingTitle => 'तुमचा दैनिक ब्रीफ सेट करा';

  @override
  String get inviteCodeLabel => 'इनव्हाइट कोड';

  @override
  String get inviteCodeHint => 'उदा. SHORTLIST2026';

  @override
  String get verifyAndContinue => 'पडताळा आणि पुढे जा';

  @override
  String get priorityExamLabel => 'प्राधान्य परीक्षा';

  @override
  String get languageLabel => 'वाचनाची भाषा';

  @override
  String get homeDistrictLabel => 'मूळ जिल्हा (ऐच्छिक)';

  @override
  String get degreeLabel => 'पदवी / शाखा (ऐच्छिक)';

  @override
  String get hobbyLabel => 'छंद (ऐच्छिक)';

  @override
  String get todayTitle => 'आज';

  @override
  String readProgress(int read, int total) {
    return '$total पैकी $read वाचले';
  }

  @override
  String get doneForToday => 'आजचे वाचन पूर्ण';

  @override
  String get doneForTodaySubtitle =>
      'तुम्ही आजच्या निवडक बातम्या वाचल्या आहेत. आता उजळणी करा.';

  @override
  String get mustRead => 'अवश्य वाचा';

  @override
  String get skim => 'सारांश';

  @override
  String get whyItMatters => 'परीक्षेसाठी महत्त्व';

  @override
  String get sourceLink => 'मूळ स्रोत';

  @override
  String get reportMistake => 'चूक नोंदवा';

  @override
  String get reportSent => 'तक्रार नोंदवली आहे. धन्यवाद.';

  @override
  String get discussWithAi => 'AI सोबत चर्चा करा';

  @override
  String get markAsRead => 'वाचले म्हणून खूण करा';

  @override
  String get alreadyRead => 'वाचले';

  @override
  String get offlineBanner => 'ऑफलाइन — जतन केलेल्या बातम्या';

  @override
  String get emptyFeed => 'आजसाठी मंजूर बातम्या नाहीत. रिफ्रेश करा.';

  @override
  String get errorFeed => 'बातम्या लोड झाल्या नाहीत. इंटरनेट तपासा.';

  @override
  String get retry => 'पुन्हा प्रयत्न करा';

  @override
  String get settingsTitle => 'सेटिंग्ज';

  @override
  String get notificationsLabel => 'दैनिक बातम्यांच्या सूचना';

  @override
  String get notificationRationaleTitle => 'महत्त्वाच्या बातम्या वेळेवर मिळवा';

  @override
  String get notificationRationaleBody =>
      'Shortlist दिवसातून कमाल 3 सूचना पाठवते (रात्री 10 ते सकाळी 7 IST दरम्यान कोणतीही सूचना नाही).';

  @override
  String get allowNotifications => 'परवानगी द्या';

  @override
  String get notNow => 'आत्ता नको';

  @override
  String get deleteMyData => 'माझा स्थानिक डेटा हटवा';

  @override
  String get deleteConfirm =>
      'यामुळे या फोनवरील तुमची माहिती आणि जतन केलेल्या बातम्या हटवल्या जातील.';

  @override
  String get cancel => 'रद्द करा';

  @override
  String get delete => 'हटवा';

  @override
  String get appVersion => 'ॲप आवृत्ती';

  @override
  String get correctionBadge => 'दुरुस्ती';
}
