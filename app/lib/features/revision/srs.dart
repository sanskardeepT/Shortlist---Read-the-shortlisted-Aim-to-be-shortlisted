const List<int> kSrsIntervals = [1, 3, 7, 15, 30];

class SrsCardState {
  final String newsId;
  final int questionIndex;
  final String question;
  final String answer;
  final int intervalDays;
  final DateTime nextDueAt;
  final int confidence; // 1=guessing, 2=somewhat, 3=sure, 4=confident_wrong

  const SrsCardState({
    required this.newsId,
    required this.questionIndex,
    required this.question,
    required this.answer,
    required this.intervalDays,
    required this.nextDueAt,
    required this.confidence,
  });
}

({int nextIntervalDays, DateTime nextDueAt, int storedConfidence})
    scheduleNextReview({
  required int currentIntervalDays,
  required int confidence, // 1=guessing, 2=somewhat, 3=sure
  required bool isCorrect,
  DateTime? now,
}) {
  final refNow = now ?? DateTime.now().toUtc();

  if (!isCorrect) {
    // Confident-but-wrong (confidence == 3) gets priority flag (4) and returns first.
    return (
      nextIntervalDays: 1,
      nextDueAt: refNow.add(const Duration(days: 1)),
      storedConfidence: confidence == 3 ? 4 : 1,
    );
  }

  final idx = kSrsIntervals.indexOf(currentIntervalDays);
  int nextIdx;
  if (idx == -1) {
    nextIdx = 0;
  } else if (confidence >= 3) {
    nextIdx = (idx + 1).clamp(0, kSrsIntervals.length - 1);
  } else if (confidence == 2) {
    nextIdx = idx; // Hold current interval until sure
  } else {
    nextIdx = 0; // Guessing even if right -> stay at Day 1
  }

  final nextDays = kSrsIntervals[nextIdx];
  return (
    nextIntervalDays: nextDays,
    nextDueAt: refNow.add(Duration(days: nextDays)),
    storedConfidence: confidence,
  );
}

List<SrsCardState> sortRevisionQueue(List<SrsCardState> cards) {
  final copy = List<SrsCardState>.from(cards);
  copy.sort((a, b) {
    // Confident-but-wrong (4) always comes first
    final aTrap = a.confidence == 4 ? 0 : 1;
    final bTrap = b.confidence == 4 ? 0 : 1;
    if (aTrap != bTrap) return aTrap.compareTo(bTrap);
    return a.nextDueAt.compareTo(b.nextDueAt);
  });
  return copy;
}
