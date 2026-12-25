import 'package:flutter_test/flutter_test.dart';
import 'package:shortlist/features/revision/srs.dart';

void main() {
  test('scheduleNextReview progresses 1 -> 3 -> 7 -> 15 -> 30 when sure and right', () {
    final now = DateTime.utc(2026, 12, 24);
    var interval = 1;
    for (final expected in [3, 7, 15, 30, 30]) {
      final res = scheduleNextReview(
        currentIntervalDays: interval,
        confidence: 3,
        isCorrect: true,
        now: now,
      );
      expect(res.nextIntervalDays, expected);
      interval = res.nextIntervalDays;
    }
  });

  test('confident-but-wrong resets to 1 day and sorts first in queue', () {
    final now = DateTime.utc(2026, 12, 24);
    final res = scheduleNextReview(
      currentIntervalDays: 15,
      confidence: 3,
      isCorrect: false,
      now: now,
    );
    expect(res.nextIntervalDays, 1);
    expect(res.storedConfidence, 4);

    final queue = sortRevisionQueue([
      SrsCardState(
        newsId: 'normal',
        questionIndex: 0,
        question: 'Q1',
        answer: 'A1',
        intervalDays: 1,
        nextDueAt: now.subtract(const Duration(hours: 5)),
        confidence: 2,
      ),
      SrsCardState(
        newsId: 'trap',
        questionIndex: 0,
        question: 'Q2',
        answer: 'A2',
        intervalDays: 1,
        nextDueAt: now,
        confidence: res.storedConfidence,
      ),
    ]);

    expect(queue.first.newsId, 'trap');
  });
}
