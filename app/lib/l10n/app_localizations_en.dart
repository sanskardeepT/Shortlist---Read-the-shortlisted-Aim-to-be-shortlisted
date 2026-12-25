// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Shortlist';

  @override
  String get tagline => 'Read the shortlisted. Aim to be shortlisted.';

  @override
  String get onboardingTitle => 'Set up your daily brief';

  @override
  String get inviteCodeLabel => 'Invite code';

  @override
  String get inviteCodeHint => 'e.g. SHORTLIST2026';

  @override
  String get verifyAndContinue => 'Verify & Continue';

  @override
  String get priorityExamLabel => 'Priority exam';

  @override
  String get languageLabel => 'Reading language';

  @override
  String get homeDistrictLabel => 'Home district (optional)';

  @override
  String get degreeLabel => 'Degree / stream (optional)';

  @override
  String get hobbyLabel => 'Hobby (optional)';

  @override
  String get todayTitle => 'Today';

  @override
  String readProgress(int read, int total) {
    return '$read of $total read';
  }

  @override
  String get doneForToday => 'Done for today';

  @override
  String get doneForTodaySubtitle =>
      'You have finished today\'s shortlisted items. Avoid doomscrolling and revise instead.';

  @override
  String get mustRead => 'MUST READ';

  @override
  String get skim => 'SKIM';

  @override
  String get whyItMatters => 'Why it matters';

  @override
  String get sourceLink => 'Original source';

  @override
  String get reportMistake => 'Report mistake';

  @override
  String get reportSent => 'Report submitted. Thank you.';

  @override
  String get discussWithAi => 'Discuss with AI';

  @override
  String get markAsRead => 'Mark as read';

  @override
  String get alreadyRead => 'Read';

  @override
  String get offlineBanner => 'Offline — showing cached items';

  @override
  String get emptyFeed => 'No approved items for today yet. Pull to refresh.';

  @override
  String get errorFeed => 'Could not load news. Check your connection.';

  @override
  String get retry => 'Retry';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get notificationsLabel => 'Daily news notifications';

  @override
  String get notificationRationaleTitle => 'Stay on top of Must-Read news';

  @override
  String get notificationRationaleBody =>
      'Shortlist sends at most 3 pushes a day (none between 10 PM and 7 AM IST) for exam-critical updates.';

  @override
  String get allowNotifications => 'Allow notifications';

  @override
  String get notNow => 'Not now';

  @override
  String get deleteMyData => 'Delete my local data';

  @override
  String get deleteConfirm =>
      'This clears your profile, cached news, and revision history on this phone.';

  @override
  String get cancel => 'Cancel';

  @override
  String get delete => 'Delete';

  @override
  String get appVersion => 'App version';

  @override
  String get correctionBadge => 'Correction';
}
