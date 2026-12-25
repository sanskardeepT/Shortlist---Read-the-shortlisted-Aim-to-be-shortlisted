import 'dart:convert';

class RecallQuestion {
  final String q;
  final String a;

  const RecallQuestion({required this.q, required this.a});

  factory RecallQuestion.fromJson(Map<String, dynamic> json) => RecallQuestion(
        q: (json['q'] ?? '') as String,
        a: (json['a'] ?? '') as String,
      );

  Map<String, dynamic> toJson() => {'q': q, 'a': a};
}

class InterviewQuestion {
  final String q;
  final List<String> points;

  const InterviewQuestion({required this.q, required this.points});

  factory InterviewQuestion.fromJson(Map<String, dynamic> json) =>
      InterviewQuestion(
        q: (json['q'] ?? '') as String,
        points: ((json['points'] as List?) ?? const [])
            .map((e) => e.toString())
            .toList(),
      );

  Map<String, dynamic> toJson() => {'q': q, 'points': points};
}

class NewsItemModel {
  final String id;
  final String sourceId;
  final String sourceUrl;
  final DateTime publishedAt;
  final String exam; // UPSC | MPSC | both
  final String subject;
  final String paper;
  final String questionType;
  final bool maharashtraFlag;
  final String priority; // must-read | skim
  final String title;
  final String summary;
  final String whyItMatters;
  final List<RecallQuestion> recallQuestions;
  final List<InterviewQuestion> interviewQuestions;
  final String? imageUrl;
  final String? imageCredit;
  final bool isCorrection;
  final String? correctionNote;
  final bool isRead;

  const NewsItemModel({
    required this.id,
    required this.sourceId,
    required this.sourceUrl,
    required this.publishedAt,
    required this.exam,
    required this.subject,
    required this.paper,
    required this.questionType,
    required this.maharashtraFlag,
    required this.priority,
    required this.title,
    required this.summary,
    required this.whyItMatters,
    required this.recallQuestions,
    required this.interviewQuestions,
    this.imageUrl,
    this.imageCredit,
    this.isCorrection = false,
    this.correctionNote,
    this.isRead = false,
  });

  factory NewsItemModel.fromApi(Map<String, dynamic> json) => NewsItemModel(
        id: json['id'] as String,
        sourceId: (json['source_id'] ?? 'pib') as String,
        sourceUrl: (json['source_url'] ?? '') as String,
        publishedAt: DateTime.tryParse((json['published_at'] ?? '') as String) ??
            DateTime.now().toUtc(),
        exam: (json['exam'] ?? 'both') as String,
        subject: (json['subject'] ?? 'General') as String,
        paper: (json['paper'] ?? 'Prelims') as String,
        questionType: (json['question_type'] ?? 'Factual') as String,
        maharashtraFlag: json['maharashtra_flag'] == true,
        priority: (json['priority'] ?? 'skim') as String,
        title: (json['title'] ?? '') as String,
        summary: (json['summary'] ?? '') as String,
        whyItMatters: (json['why_it_matters'] ?? '') as String,
        recallQuestions: ((json['recall_questions'] as List?) ?? const [])
            .map((e) => RecallQuestion.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList(),
        interviewQuestions:
            ((json['interview_questions'] as List?) ?? const [])
                .map((e) =>
                    InterviewQuestion.fromJson(Map<String, dynamic>.from(e as Map)))
                .toList(),
        imageUrl: json['image_url'] as String?,
        imageCredit: json['image_credit'] as String?,
        isCorrection: json['is_correction'] == true,
        correctionNote: json['correction_note'] as String?,
      );

  NewsItemModel copyWith({bool? isRead}) => NewsItemModel(
        id: id,
        sourceId: sourceId,
        sourceUrl: sourceUrl,
        publishedAt: publishedAt,
        exam: exam,
        subject: subject,
        paper: paper,
        questionType: questionType,
        maharashtraFlag: maharashtraFlag,
        priority: priority,
        title: title,
        summary: summary,
        whyItMatters: whyItMatters,
        recallQuestions: recallQuestions,
        interviewQuestions: interviewQuestions,
        imageUrl: imageUrl,
        imageCredit: imageCredit,
        isCorrection: isCorrection,
        correctionNote: correctionNote,
        isRead: isRead ?? this.isRead,
      );

  String encodeQuestionsJson() => jsonEncode({
        'recall': recallQuestions.map((e) => e.toJson()).toList(),
        'interview': interviewQuestions.map((e) => e.toJson()).toList(),
      });
}

const Map<String, double> _subjectWeights = {
  'Polity': 1.5,
  'Economy': 1.5,
  'Environment': 1.3,
  'Science & Tech': 1.2,
  'IR': 1.2,
  'Geography': 1.1,
  'Social Justice': 1.1,
  'Maharashtra': 1.2,
};

double computeItemScore(
  NewsItemModel item,
  String userExam, {
  String userState = 'Maharashtra',
  DateTime? now,
}) {
  final refNow = now ?? DateTime.now().toUtc();
  double score = 0;

  if (item.priority == 'must-read') score += 40;
  if (item.exam == userExam || item.exam == 'both') score += 25;
  if (userState == 'Maharashtra' && item.maharashtraFlag) score += 35;
  if (userExam == 'MPSC' && item.maharashtraFlag) score += 20;

  score += (_subjectWeights[item.subject] ?? 1.0) * 10;

  final ageHours = refNow.difference(item.publishedAt).inHours.clamp(0, 168);
  score += (168 - ageHours) * 0.15;

  return score;
}

List<NewsItemModel> sortFeedItems(
  List<NewsItemModel> items,
  String userExam, {
  String userState = 'Maharashtra',
  DateTime? now,
}) {
  final copy = List<NewsItemModel>.from(items);
  copy.sort((a, b) {
    final sa = computeItemScore(a, userExam, userState: userState, now: now);
    final sb = computeItemScore(b, userExam, userState: userState, now: now);
    return sb.compareTo(sa);
  });
  return copy;
}

class UserProfile {
  final bool onboarded;
  final String inviteCode;
  final String exam; // UPSC | MPSC
  final String lang; // en | hi | mr
  final String newsState; // Maharashtra | All India
  final String homeDistrict;
  final String degree;
  final String hobby;
  final bool notificationsEnabled;
  final String deviceId;

  const UserProfile({
    this.onboarded = false,
    this.inviteCode = '',
    this.exam = 'UPSC',
    this.lang = 'en',
    this.newsState = 'Maharashtra',
    this.homeDistrict = '',
    this.degree = '',
    this.hobby = '',
    this.notificationsEnabled = true,
    this.deviceId = '',
  });

  UserProfile copyWith({
    bool? onboarded,
    String? inviteCode,
    String? exam,
    String? lang,
    String? newsState,
    String? homeDistrict,
    String? degree,
    String? hobby,
    bool? notificationsEnabled,
    String? deviceId,
  }) =>
      UserProfile(
        onboarded: onboarded ?? this.onboarded,
        inviteCode: inviteCode ?? this.inviteCode,
        exam: exam ?? this.exam,
        lang: lang ?? this.lang,
        newsState: newsState ?? this.newsState,
        homeDistrict: homeDistrict ?? this.homeDistrict,
        degree: degree ?? this.degree,
        hobby: hobby ?? this.hobby,
        notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
        deviceId: deviceId ?? this.deviceId,
      );
}
