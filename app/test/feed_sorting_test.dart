import 'package:flutter_test/flutter_test.dart';
import 'package:shortlist/data/models.dart';

NewsItemModel _makeItem({
  required String id,
  String exam = 'both',
  String subject = 'Polity',
  String priority = 'skim',
  bool maharashtraFlag = false,
  required DateTime publishedAt,
}) {
  return NewsItemModel(
    id: id,
    sourceId: 'pib',
    sourceUrl: 'https://pib.gov.in/$id',
    publishedAt: publishedAt,
    exam: exam,
    subject: subject,
    paper: 'GS2',
    questionType: 'Policy',
    maharashtraFlag: maharashtraFlag,
    priority: priority,
    title: 'Title $id',
    summary: 'Summary $id',
    whyItMatters: 'Why $id',
    recallQuestions: const [],
    interviewQuestions: const [],
  );
}

void main() {
  test('must-read items sort ahead of skim items', () {
    final now = DateTime.utc(2026, 12, 24, 12);
    final items = [
      _makeItem(id: 'skim', priority: 'skim', publishedAt: now),
      _makeItem(
        id: 'must',
        priority: 'must-read',
        publishedAt: now.subtract(const Duration(hours: 4)),
      ),
    ];

    final sorted = sortFeedItems(items, 'UPSC', now: now);
    expect(sorted.first.id, 'must');
  });

  test('MPSC users get Maharashtra boost over non-MH item of same priority', () {
    final now = DateTime.utc(2026, 12, 24, 12);
    final items = [
      _makeItem(
        id: 'national',
        exam: 'UPSC',
        maharashtraFlag: false,
        publishedAt: now,
      ),
      _makeItem(
        id: 'mh',
        exam: 'MPSC',
        maharashtraFlag: true,
        publishedAt: now.subtract(const Duration(hours: 2)),
      ),
    ];

    final sorted = sortFeedItems(items, 'MPSC', now: now);
    expect(sorted.first.id, 'mh');
  });
}
