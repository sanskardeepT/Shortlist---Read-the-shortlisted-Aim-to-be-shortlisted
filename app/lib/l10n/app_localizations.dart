import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_hi.dart';
import 'app_localizations_mr.dart';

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
    Locale('mr'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Shortlist'**
  String get appTitle;

  /// No description provided for @tagline.
  ///
  /// In en, this message translates to:
  /// **'Read the shortlisted. Aim to be shortlisted.'**
  String get tagline;

  /// No description provided for @onboardingTitle.
  ///
  /// In en, this message translates to:
  /// **'Set up your daily brief'**
  String get onboardingTitle;

  /// No description provided for @inviteCodeLabel.
  ///
  /// In en, this message translates to:
  /// **'Invite code'**
  String get inviteCodeLabel;

  /// No description provided for @inviteCodeHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. SHORTLIST2026'**
  String get inviteCodeHint;

  /// No description provided for @verifyAndContinue.
  ///
  /// In en, this message translates to:
  /// **'Verify & Continue'**
  String get verifyAndContinue;

  /// No description provided for @priorityExamLabel.
  ///
  /// In en, this message translates to:
  /// **'Priority exam'**
  String get priorityExamLabel;

  /// No description provided for @languageLabel.
  ///
  /// In en, this message translates to:
  /// **'Reading language'**
  String get languageLabel;

  /// No description provided for @homeDistrictLabel.
  ///
  /// In en, this message translates to:
  /// **'Home district (optional)'**
  String get homeDistrictLabel;

  /// No description provided for @degreeLabel.
  ///
  /// In en, this message translates to:
  /// **'Degree / stream (optional)'**
  String get degreeLabel;

  /// No description provided for @hobbyLabel.
  ///
  /// In en, this message translates to:
  /// **'Hobby (optional)'**
  String get hobbyLabel;

  /// No description provided for @todayTitle.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get todayTitle;

  /// No description provided for @readProgress.
  ///
  /// In en, this message translates to:
  /// **'{read} of {total} read'**
  String readProgress(int read, int total);

  /// No description provided for @doneForToday.
  ///
  /// In en, this message translates to:
  /// **'Done for today'**
  String get doneForToday;

  /// No description provided for @doneForTodaySubtitle.
  ///
  /// In en, this message translates to:
  /// **'You have finished today\'s shortlisted items. Avoid doomscrolling and revise instead.'**
  String get doneForTodaySubtitle;

  /// No description provided for @mustRead.
  ///
  /// In en, this message translates to:
  /// **'MUST READ'**
  String get mustRead;

  /// No description provided for @skim.
  ///
  /// In en, this message translates to:
  /// **'SKIM'**
  String get skim;

  /// No description provided for @whyItMatters.
  ///
  /// In en, this message translates to:
  /// **'Why it matters'**
  String get whyItMatters;

  /// No description provided for @sourceLink.
  ///
  /// In en, this message translates to:
  /// **'Original source'**
  String get sourceLink;

  /// No description provided for @reportMistake.
  ///
  /// In en, this message translates to:
  /// **'Report mistake'**
  String get reportMistake;

  /// No description provided for @reportSent.
  ///
  /// In en, this message translates to:
  /// **'Report submitted. Thank you.'**
  String get reportSent;

  /// No description provided for @discussWithAi.
  ///
  /// In en, this message translates to:
  /// **'Discuss with AI'**
  String get discussWithAi;

  /// No description provided for @markAsRead.
  ///
  /// In en, this message translates to:
  /// **'Mark as read'**
  String get markAsRead;

  /// No description provided for @alreadyRead.
  ///
  /// In en, this message translates to:
  /// **'Read'**
  String get alreadyRead;

  /// No description provided for @offlineBanner.
  ///
  /// In en, this message translates to:
  /// **'Offline — showing cached items'**
  String get offlineBanner;

  /// No description provided for @emptyFeed.
  ///
  /// In en, this message translates to:
  /// **'No approved items for today yet. Pull to refresh.'**
  String get emptyFeed;

  /// No description provided for @errorFeed.
  ///
  /// In en, this message translates to:
  /// **'Could not load news. Check your connection.'**
  String get errorFeed;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @notificationsLabel.
  ///
  /// In en, this message translates to:
  /// **'Daily news notifications'**
  String get notificationsLabel;

  /// No description provided for @notificationRationaleTitle.
  ///
  /// In en, this message translates to:
  /// **'Stay on top of Must-Read news'**
  String get notificationRationaleTitle;

  /// No description provided for @notificationRationaleBody.
  ///
  /// In en, this message translates to:
  /// **'Shortlist sends at most 3 pushes a day (none between 10 PM and 7 AM IST) for exam-critical updates.'**
  String get notificationRationaleBody;

  /// No description provided for @allowNotifications.
  ///
  /// In en, this message translates to:
  /// **'Allow notifications'**
  String get allowNotifications;

  /// No description provided for @notNow.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get notNow;

  /// No description provided for @deleteMyData.
  ///
  /// In en, this message translates to:
  /// **'Delete my local data'**
  String get deleteMyData;

  /// No description provided for @deleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'This clears your profile, cached news, and revision history on this phone.'**
  String get deleteConfirm;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @appVersion.
  ///
  /// In en, this message translates to:
  /// **'App version'**
  String get appVersion;

  /// No description provided for @correctionBadge.
  ///
  /// In en, this message translates to:
  /// **'Correction'**
  String get correctionBadge;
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
      <String>['en', 'hi', 'mr'].contains(locale.languageCode);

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
    case 'mr':
      return AppLocalizationsMr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
