import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../features/revision/srs.dart';
import 'models.dart';

part 'database.g.dart';

class CachedNewsItems extends Table {
  TextColumn get id => text()();
  TextColumn get lang => text()();
  TextColumn get sourceId => text()();
  TextColumn get sourceUrl => text()();
  DateTimeColumn get publishedAt => dateTime()();
  TextColumn get exam => text()();
  TextColumn get subject => text()();
  TextColumn get paper => text()();
  TextColumn get questionType => text()();
  BoolColumn get maharashtraFlag => boolean()();
  TextColumn get priority => text()();
  TextColumn get title => text()();
  TextColumn get summary => text()();
  TextColumn get whyItMatters => text()();
  TextColumn get questionsJson => text()();
  TextColumn get imageUrl => text().nullable()();
  TextColumn get imageCredit => text().nullable()();
  BoolColumn get isCorrection => boolean().withDefault(const Constant(false))();
  TextColumn get correctionNote => text().nullable()();
  BoolColumn get isRead => boolean().withDefault(const Constant(false))();
  DateTimeColumn get readAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id, lang};
}

class RevisionCards extends Table {
  TextColumn get newsId => text()();
  IntColumn get questionIndex => integer()();
  TextColumn get question => text()();
  TextColumn get answer => text()();
  IntColumn get intervalDays => integer().withDefault(const Constant(1))();
  DateTimeColumn get nextDueAt => dateTime()();
  IntColumn get confidence => integer().withDefault(const Constant(2))(); // 1=guessing,2=mid,3=sure

  @override
  Set<Column> get primaryKey => {newsId, questionIndex};
}

@DriftDatabase(tables: [CachedNewsItems, RevisionCards])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(driftDatabase(name: 'shortlist_local'));

  @override
  int get schemaVersion => 1;

  Future<void> upsertFeedItems(List<NewsItemModel> items, String lang) async {
    await batch((b) {
      for (final item in items) {
        b.insert(
          cachedNewsItems,
          CachedNewsItemsCompanion.insert(
            id: item.id,
            lang: lang,
            sourceId: item.sourceId,
            sourceUrl: item.sourceUrl,
            publishedAt: item.publishedAt,
            exam: item.exam,
            subject: item.subject,
            paper: item.paper,
            questionType: item.questionType,
            maharashtraFlag: item.maharashtraFlag,
            priority: item.priority,
            title: item.title,
            summary: item.summary,
            whyItMatters: item.whyItMatters,
            questionsJson: item.encodeQuestionsJson(),
            imageUrl: Value(item.imageUrl),
            imageCredit: Value(item.imageCredit),
            isCorrection: Value(item.isCorrection),
            correctionNote: Value(item.correctionNote),
          ),
          onConflict: DoUpdate(
            (old) => CachedNewsItemsCompanion(
              title: Value(item.title),
              summary: Value(item.summary),
              whyItMatters: Value(item.whyItMatters),
              questionsJson: Value(item.encodeQuestionsJson()),
              imageUrl: Value(item.imageUrl),
              imageCredit: Value(item.imageCredit),
              isCorrection: Value(item.isCorrection),
              correctionNote: Value(item.correctionNote),
              priority: Value(item.priority),
            ),
          ),
        );
      }
    });
  }

  Future<List<NewsItemModel>> getCachedFeed(String lang) async {
    final rows = await (select(cachedNewsItems)
          ..where((t) => t.lang.equals(lang))
          ..orderBy([(t) => OrderingTerm.desc(t.publishedAt)]))
        .get();
    return rows.map(_rowToModel).toList();
  }

  Future<NewsItemModel?> getCachedItem(String id, String lang) async {
    final row = await (select(cachedNewsItems)
          ..where((t) => t.id.equals(id) & t.lang.equals(lang)))
        .getSingleOrNull();
    return row == null ? null : _rowToModel(row);
  }

  Future<void> markItemRead(String id, NewsItemModel item) async {
    final now = DateTime.now().toUtc();
    await (update(cachedNewsItems)..where((t) => t.id.equals(id))).write(
      CachedNewsItemsCompanion(
        isRead: const Value(true),
        readAt: Value(now),
      ),
    );

    // Seed spaced repetition cards for this item (day 1)
    await batch((b) {
      for (var i = 0; i < item.recallQuestions.length; i++) {
        final rq = item.recallQuestions[i];
        b.insert(
          revisionCards,
          RevisionCardsCompanion.insert(
            newsId: item.id,
            questionIndex: i,
            question: rq.q,
            answer: rq.a,
            nextDueAt: now.add(const Duration(days: 1)),
          ),
          mode: InsertMode.insertOrIgnore,
        );
      }
    });
  }

  Future<List<SrsCardState>> getDueRevisionCards() async {
    final now = DateTime.now().toUtc();
    final rows = await (select(revisionCards)
          ..where((t) => t.nextDueAt.isSmallerOrEqualValue(now)))
        .get();
    final cards = rows
        .map((r) => SrsCardState(
              newsId: r.newsId,
              questionIndex: r.questionIndex,
              question: r.question,
              answer: r.answer,
              intervalDays: r.intervalDays,
              nextDueAt: r.nextDueAt,
              confidence: r.confidence,
            ))
        .toList();
    return sortRevisionQueue(cards);
  }

  Future<void> updateRevisionCard({
    required String newsId,
    required int questionIndex,
    required int nextIntervalDays,
    required DateTime nextDueAt,
    required int confidence,
  }) async {
    await (update(revisionCards)
          ..where(
              (t) => t.newsId.equals(newsId) & t.questionIndex.equals(questionIndex)))
        .write(
      RevisionCardsCompanion(
        intervalDays: Value(nextIntervalDays),
        nextDueAt: Value(nextDueAt),
        confidence: Value(confidence),
      ),
    );
  }

  Future<List<NewsItemModel>> getGlimpses(String lang, int days) async {
    final cutoff = DateTime.now().toUtc().subtract(Duration(days: days));
    final rows = await (select(cachedNewsItems)
          ..where((t) =>
              t.lang.equals(lang) & t.publishedAt.isBiggerOrEqualValue(cutoff))
          ..orderBy([(t) => OrderingTerm.desc(t.publishedAt)]))
        .get();
    return rows.map(_rowToModel).toList();
  }

  Future<void> clearAllData() async {
    await delete(cachedNewsItems).go();
    await delete(revisionCards).go();
  }

  NewsItemModel _rowToModel(CachedNewsItem row) {
    final decoded = jsonDecode(row.questionsJson) as Map<String, dynamic>;
    final recall = ((decoded['recall'] as List?) ?? const [])
        .map((e) => RecallQuestion.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
    final interview = ((decoded['interview'] as List?) ?? const [])
        .map((e) =>
            InterviewQuestion.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();

    return NewsItemModel(
      id: row.id,
      sourceId: row.sourceId,
      sourceUrl: row.sourceUrl,
      publishedAt: row.publishedAt,
      exam: row.exam,
      subject: row.subject,
      paper: row.paper,
      questionType: row.questionType,
      maharashtraFlag: row.maharashtraFlag,
      priority: row.priority,
      title: row.title,
      summary: row.summary,
      whyItMatters: row.whyItMatters,
      recallQuestions: recall,
      interviewQuestions: interview,
      imageUrl: row.imageUrl,
      imageCredit: row.imageCredit,
      isCorrection: row.isCorrection,
      correctionNote: row.correctionNote,
      isRead: row.isRead,
    );
  }
}

final databaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
});
