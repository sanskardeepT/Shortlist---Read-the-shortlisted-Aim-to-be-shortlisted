import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shortlist/core/preferences.dart';
import 'package:shortlist/core/theme.dart';
import 'package:shortlist/data/models.dart';
import 'package:shortlist/features/detail/detail_screen.dart';
import 'package:shortlist/features/feed/feed_provider.dart';
import 'package:shortlist/features/feed/feed_screen.dart';
import 'package:shortlist/features/settings/settings_screen.dart';
import 'package:shortlist/l10n/app_localizations.dart';
import 'package:shortlist/main.dart';

class _FakeFeedNotifier extends FeedNotifier {
  final FeedState initial;
  _FakeFeedNotifier(this.initial);

  @override
  Future<FeedState> build() async => initial;
}

Widget _wrapWithApp(Widget child, {List<Override> overrides = const []}) {
  return ProviderScope(
    overrides: overrides,
    child: MaterialApp(
      locale: const Locale('en'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      theme: ShortlistTheme.light('en'),
      home: child,
    ),
  );
}

void main() {
  testWidgets('ShortlistApp boots to Onboarding with pre-filled invite code',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [sharedPrefsProvider.overrideWithValue(prefs)],
        child: const ShortlistApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Shortlist'), findsOneWidget);
    expect(find.text('SHORTLIST2026'), findsOneWidget);
    expect(find.text('Maharashtra'), findsOneWidget);
    expect(find.text('All India'), findsOneWidget);
  });

  testWidgets('FeedScreen renders lead story, Maharashtra toggle, and Done state',
      (tester) async {
    SharedPreferences.setMockInitialValues({
      'onboarded': true,
      'exam': 'MPSC',
      'lang': 'en',
      'news_state': 'Maharashtra',
    });
    final prefs = await SharedPreferences.getInstance();

    final sample = NewsItemModel(
      id: 'item-1',
      sourceId: 'pib',
      sourceUrl: 'https://pib.gov.in/1',
      publishedAt: DateTime.utc(2026, 12, 25),
      exam: 'both',
      subject: 'Economy',
      paper: 'GS3',
      questionType: 'Policy',
      maharashtraFlag: true,
      priority: 'must-read',
      title: 'Maharashtra Green Hydrogen Policy',
      summary: 'Cabinet approved incentives for green hydrogen hubs.',
      whyItMatters: 'Key for MPSC GS3 Economy.',
      recallQuestions: const [RecallQuestion(q: 'Q1', a: 'A1')],
      interviewQuestions: const [
        InterviewQuestion(q: 'IQ1', points: ['P1']),
      ],
      isRead: true,
    );

    await tester.pumpWidget(
      _wrapWithApp(
        const FeedScreen(),
        overrides: [
          sharedPrefsProvider.overrideWithValue(prefs),
          feedProvider.overrideWith(
            () => _FakeFeedNotifier(FeedState(items: [sample])),
          ),
        ],
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Maharashtra Green Hydrogen Policy'), findsOneWidget);
    expect(find.text('Done for today'), findsOneWidget);
    expect(find.text('Maharashtra'), findsOneWidget);
  });

  testWidgets('DetailScreen renders summary, Why it matters, and Discuss button',
      (tester) async {
    SharedPreferences.setMockInitialValues({'onboarded': true, 'lang': 'en'});
    final prefs = await SharedPreferences.getInstance();

    final sample = NewsItemModel(
      id: 'item-2',
      sourceId: 'rbi',
      sourceUrl: 'https://rbi.org.in/1',
      publishedAt: DateTime.utc(2026, 12, 25),
      exam: 'UPSC',
      subject: 'Economy',
      paper: 'GS3',
      questionType: 'Monetary',
      maharashtraFlag: false,
      priority: 'must-read',
      title: 'RBI Liquidity Framework',
      summary: 'RBI updated overnight liquidity rules.',
      whyItMatters: 'Direct Prelims & GS3 banking topic.',
      recallQuestions: const [],
      interviewQuestions: const [],
    );

    await tester.pumpWidget(
      _wrapWithApp(
        const DetailScreen(newsId: 'item-2'),
        overrides: [
          sharedPrefsProvider.overrideWithValue(prefs),
          feedProvider.overrideWith(
            () => _FakeFeedNotifier(FeedState(items: [sample])),
          ),
        ],
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('RBI Liquidity Framework'), findsOneWidget);
    expect(find.text('Direct Prelims & GS3 banking topic.'), findsOneWidget);
    expect(find.text('Discuss with AI'), findsOneWidget);
  });

  testWidgets('SettingsScreen renders exam, language, state, and delete data',
      (tester) async {
    SharedPreferences.setMockInitialValues({
      'onboarded': true,
      'exam': 'UPSC',
      'lang': 'en',
      'news_state': 'Maharashtra',
    });
    final prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      _wrapWithApp(
        const SettingsScreen(),
        overrides: [sharedPrefsProvider.overrideWithValue(prefs)],
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('UPSC'), findsOneWidget);
    expect(find.text('MPSC'), findsOneWidget);
    expect(find.text('Maharashtra'), findsOneWidget);
    expect(find.text('Delete my local data'), findsOneWidget);
  });
}
