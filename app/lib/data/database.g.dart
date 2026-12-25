// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'database.dart';

// ignore_for_file: type=lint
class $CachedNewsItemsTable extends CachedNewsItems
    with TableInfo<$CachedNewsItemsTable, CachedNewsItem> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CachedNewsItemsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _langMeta = const VerificationMeta('lang');
  @override
  late final GeneratedColumn<String> lang = GeneratedColumn<String>(
    'lang',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sourceIdMeta = const VerificationMeta(
    'sourceId',
  );
  @override
  late final GeneratedColumn<String> sourceId = GeneratedColumn<String>(
    'source_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sourceUrlMeta = const VerificationMeta(
    'sourceUrl',
  );
  @override
  late final GeneratedColumn<String> sourceUrl = GeneratedColumn<String>(
    'source_url',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _publishedAtMeta = const VerificationMeta(
    'publishedAt',
  );
  @override
  late final GeneratedColumn<DateTime> publishedAt = GeneratedColumn<DateTime>(
    'published_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _examMeta = const VerificationMeta('exam');
  @override
  late final GeneratedColumn<String> exam = GeneratedColumn<String>(
    'exam',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _subjectMeta = const VerificationMeta(
    'subject',
  );
  @override
  late final GeneratedColumn<String> subject = GeneratedColumn<String>(
    'subject',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _paperMeta = const VerificationMeta('paper');
  @override
  late final GeneratedColumn<String> paper = GeneratedColumn<String>(
    'paper',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _questionTypeMeta = const VerificationMeta(
    'questionType',
  );
  @override
  late final GeneratedColumn<String> questionType = GeneratedColumn<String>(
    'question_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _maharashtraFlagMeta = const VerificationMeta(
    'maharashtraFlag',
  );
  @override
  late final GeneratedColumn<bool> maharashtraFlag = GeneratedColumn<bool>(
    'maharashtra_flag',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("maharashtra_flag" IN (0, 1))',
    ),
  );
  static const VerificationMeta _priorityMeta = const VerificationMeta(
    'priority',
  );
  @override
  late final GeneratedColumn<String> priority = GeneratedColumn<String>(
    'priority',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _summaryMeta = const VerificationMeta(
    'summary',
  );
  @override
  late final GeneratedColumn<String> summary = GeneratedColumn<String>(
    'summary',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _whyItMattersMeta = const VerificationMeta(
    'whyItMatters',
  );
  @override
  late final GeneratedColumn<String> whyItMatters = GeneratedColumn<String>(
    'why_it_matters',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _questionsJsonMeta = const VerificationMeta(
    'questionsJson',
  );
  @override
  late final GeneratedColumn<String> questionsJson = GeneratedColumn<String>(
    'questions_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _imageUrlMeta = const VerificationMeta(
    'imageUrl',
  );
  @override
  late final GeneratedColumn<String> imageUrl = GeneratedColumn<String>(
    'image_url',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _imageCreditMeta = const VerificationMeta(
    'imageCredit',
  );
  @override
  late final GeneratedColumn<String> imageCredit = GeneratedColumn<String>(
    'image_credit',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isCorrectionMeta = const VerificationMeta(
    'isCorrection',
  );
  @override
  late final GeneratedColumn<bool> isCorrection = GeneratedColumn<bool>(
    'is_correction',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_correction" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _correctionNoteMeta = const VerificationMeta(
    'correctionNote',
  );
  @override
  late final GeneratedColumn<String> correctionNote = GeneratedColumn<String>(
    'correction_note',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isReadMeta = const VerificationMeta('isRead');
  @override
  late final GeneratedColumn<bool> isRead = GeneratedColumn<bool>(
    'is_read',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_read" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _readAtMeta = const VerificationMeta('readAt');
  @override
  late final GeneratedColumn<DateTime> readAt = GeneratedColumn<DateTime>(
    'read_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    lang,
    sourceId,
    sourceUrl,
    publishedAt,
    exam,
    subject,
    paper,
    questionType,
    maharashtraFlag,
    priority,
    title,
    summary,
    whyItMatters,
    questionsJson,
    imageUrl,
    imageCredit,
    isCorrection,
    correctionNote,
    isRead,
    readAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cached_news_items';
  @override
  VerificationContext validateIntegrity(
    Insertable<CachedNewsItem> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('lang')) {
      context.handle(
        _langMeta,
        lang.isAcceptableOrUnknown(data['lang']!, _langMeta),
      );
    } else if (isInserting) {
      context.missing(_langMeta);
    }
    if (data.containsKey('source_id')) {
      context.handle(
        _sourceIdMeta,
        sourceId.isAcceptableOrUnknown(data['source_id']!, _sourceIdMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceIdMeta);
    }
    if (data.containsKey('source_url')) {
      context.handle(
        _sourceUrlMeta,
        sourceUrl.isAcceptableOrUnknown(data['source_url']!, _sourceUrlMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceUrlMeta);
    }
    if (data.containsKey('published_at')) {
      context.handle(
        _publishedAtMeta,
        publishedAt.isAcceptableOrUnknown(
          data['published_at']!,
          _publishedAtMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_publishedAtMeta);
    }
    if (data.containsKey('exam')) {
      context.handle(
        _examMeta,
        exam.isAcceptableOrUnknown(data['exam']!, _examMeta),
      );
    } else if (isInserting) {
      context.missing(_examMeta);
    }
    if (data.containsKey('subject')) {
      context.handle(
        _subjectMeta,
        subject.isAcceptableOrUnknown(data['subject']!, _subjectMeta),
      );
    } else if (isInserting) {
      context.missing(_subjectMeta);
    }
    if (data.containsKey('paper')) {
      context.handle(
        _paperMeta,
        paper.isAcceptableOrUnknown(data['paper']!, _paperMeta),
      );
    } else if (isInserting) {
      context.missing(_paperMeta);
    }
    if (data.containsKey('question_type')) {
      context.handle(
        _questionTypeMeta,
        questionType.isAcceptableOrUnknown(
          data['question_type']!,
          _questionTypeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_questionTypeMeta);
    }
    if (data.containsKey('maharashtra_flag')) {
      context.handle(
        _maharashtraFlagMeta,
        maharashtraFlag.isAcceptableOrUnknown(
          data['maharashtra_flag']!,
          _maharashtraFlagMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_maharashtraFlagMeta);
    }
    if (data.containsKey('priority')) {
      context.handle(
        _priorityMeta,
        priority.isAcceptableOrUnknown(data['priority']!, _priorityMeta),
      );
    } else if (isInserting) {
      context.missing(_priorityMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('summary')) {
      context.handle(
        _summaryMeta,
        summary.isAcceptableOrUnknown(data['summary']!, _summaryMeta),
      );
    } else if (isInserting) {
      context.missing(_summaryMeta);
    }
    if (data.containsKey('why_it_matters')) {
      context.handle(
        _whyItMattersMeta,
        whyItMatters.isAcceptableOrUnknown(
          data['why_it_matters']!,
          _whyItMattersMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_whyItMattersMeta);
    }
    if (data.containsKey('questions_json')) {
      context.handle(
        _questionsJsonMeta,
        questionsJson.isAcceptableOrUnknown(
          data['questions_json']!,
          _questionsJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_questionsJsonMeta);
    }
    if (data.containsKey('image_url')) {
      context.handle(
        _imageUrlMeta,
        imageUrl.isAcceptableOrUnknown(data['image_url']!, _imageUrlMeta),
      );
    }
    if (data.containsKey('image_credit')) {
      context.handle(
        _imageCreditMeta,
        imageCredit.isAcceptableOrUnknown(
          data['image_credit']!,
          _imageCreditMeta,
        ),
      );
    }
    if (data.containsKey('is_correction')) {
      context.handle(
        _isCorrectionMeta,
        isCorrection.isAcceptableOrUnknown(
          data['is_correction']!,
          _isCorrectionMeta,
        ),
      );
    }
    if (data.containsKey('correction_note')) {
      context.handle(
        _correctionNoteMeta,
        correctionNote.isAcceptableOrUnknown(
          data['correction_note']!,
          _correctionNoteMeta,
        ),
      );
    }
    if (data.containsKey('is_read')) {
      context.handle(
        _isReadMeta,
        isRead.isAcceptableOrUnknown(data['is_read']!, _isReadMeta),
      );
    }
    if (data.containsKey('read_at')) {
      context.handle(
        _readAtMeta,
        readAt.isAcceptableOrUnknown(data['read_at']!, _readAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id, lang};
  @override
  CachedNewsItem map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CachedNewsItem(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      lang: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}lang'],
      )!,
      sourceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_id'],
      )!,
      sourceUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_url'],
      )!,
      publishedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}published_at'],
      )!,
      exam: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}exam'],
      )!,
      subject: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}subject'],
      )!,
      paper: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}paper'],
      )!,
      questionType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}question_type'],
      )!,
      maharashtraFlag: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}maharashtra_flag'],
      )!,
      priority: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}priority'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      summary: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}summary'],
      )!,
      whyItMatters: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}why_it_matters'],
      )!,
      questionsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}questions_json'],
      )!,
      imageUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}image_url'],
      ),
      imageCredit: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}image_credit'],
      ),
      isCorrection: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_correction'],
      )!,
      correctionNote: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}correction_note'],
      ),
      isRead: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_read'],
      )!,
      readAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}read_at'],
      ),
    );
  }

  @override
  $CachedNewsItemsTable createAlias(String alias) {
    return $CachedNewsItemsTable(attachedDatabase, alias);
  }
}

class CachedNewsItem extends DataClass implements Insertable<CachedNewsItem> {
  final String id;
  final String lang;
  final String sourceId;
  final String sourceUrl;
  final DateTime publishedAt;
  final String exam;
  final String subject;
  final String paper;
  final String questionType;
  final bool maharashtraFlag;
  final String priority;
  final String title;
  final String summary;
  final String whyItMatters;
  final String questionsJson;
  final String? imageUrl;
  final String? imageCredit;
  final bool isCorrection;
  final String? correctionNote;
  final bool isRead;
  final DateTime? readAt;
  const CachedNewsItem({
    required this.id,
    required this.lang,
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
    required this.questionsJson,
    this.imageUrl,
    this.imageCredit,
    required this.isCorrection,
    this.correctionNote,
    required this.isRead,
    this.readAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['lang'] = Variable<String>(lang);
    map['source_id'] = Variable<String>(sourceId);
    map['source_url'] = Variable<String>(sourceUrl);
    map['published_at'] = Variable<DateTime>(publishedAt);
    map['exam'] = Variable<String>(exam);
    map['subject'] = Variable<String>(subject);
    map['paper'] = Variable<String>(paper);
    map['question_type'] = Variable<String>(questionType);
    map['maharashtra_flag'] = Variable<bool>(maharashtraFlag);
    map['priority'] = Variable<String>(priority);
    map['title'] = Variable<String>(title);
    map['summary'] = Variable<String>(summary);
    map['why_it_matters'] = Variable<String>(whyItMatters);
    map['questions_json'] = Variable<String>(questionsJson);
    if (!nullToAbsent || imageUrl != null) {
      map['image_url'] = Variable<String>(imageUrl);
    }
    if (!nullToAbsent || imageCredit != null) {
      map['image_credit'] = Variable<String>(imageCredit);
    }
    map['is_correction'] = Variable<bool>(isCorrection);
    if (!nullToAbsent || correctionNote != null) {
      map['correction_note'] = Variable<String>(correctionNote);
    }
    map['is_read'] = Variable<bool>(isRead);
    if (!nullToAbsent || readAt != null) {
      map['read_at'] = Variable<DateTime>(readAt);
    }
    return map;
  }

  CachedNewsItemsCompanion toCompanion(bool nullToAbsent) {
    return CachedNewsItemsCompanion(
      id: Value(id),
      lang: Value(lang),
      sourceId: Value(sourceId),
      sourceUrl: Value(sourceUrl),
      publishedAt: Value(publishedAt),
      exam: Value(exam),
      subject: Value(subject),
      paper: Value(paper),
      questionType: Value(questionType),
      maharashtraFlag: Value(maharashtraFlag),
      priority: Value(priority),
      title: Value(title),
      summary: Value(summary),
      whyItMatters: Value(whyItMatters),
      questionsJson: Value(questionsJson),
      imageUrl: imageUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(imageUrl),
      imageCredit: imageCredit == null && nullToAbsent
          ? const Value.absent()
          : Value(imageCredit),
      isCorrection: Value(isCorrection),
      correctionNote: correctionNote == null && nullToAbsent
          ? const Value.absent()
          : Value(correctionNote),
      isRead: Value(isRead),
      readAt: readAt == null && nullToAbsent
          ? const Value.absent()
          : Value(readAt),
    );
  }

  factory CachedNewsItem.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CachedNewsItem(
      id: serializer.fromJson<String>(json['id']),
      lang: serializer.fromJson<String>(json['lang']),
      sourceId: serializer.fromJson<String>(json['sourceId']),
      sourceUrl: serializer.fromJson<String>(json['sourceUrl']),
      publishedAt: serializer.fromJson<DateTime>(json['publishedAt']),
      exam: serializer.fromJson<String>(json['exam']),
      subject: serializer.fromJson<String>(json['subject']),
      paper: serializer.fromJson<String>(json['paper']),
      questionType: serializer.fromJson<String>(json['questionType']),
      maharashtraFlag: serializer.fromJson<bool>(json['maharashtraFlag']),
      priority: serializer.fromJson<String>(json['priority']),
      title: serializer.fromJson<String>(json['title']),
      summary: serializer.fromJson<String>(json['summary']),
      whyItMatters: serializer.fromJson<String>(json['whyItMatters']),
      questionsJson: serializer.fromJson<String>(json['questionsJson']),
      imageUrl: serializer.fromJson<String?>(json['imageUrl']),
      imageCredit: serializer.fromJson<String?>(json['imageCredit']),
      isCorrection: serializer.fromJson<bool>(json['isCorrection']),
      correctionNote: serializer.fromJson<String?>(json['correctionNote']),
      isRead: serializer.fromJson<bool>(json['isRead']),
      readAt: serializer.fromJson<DateTime?>(json['readAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'lang': serializer.toJson<String>(lang),
      'sourceId': serializer.toJson<String>(sourceId),
      'sourceUrl': serializer.toJson<String>(sourceUrl),
      'publishedAt': serializer.toJson<DateTime>(publishedAt),
      'exam': serializer.toJson<String>(exam),
      'subject': serializer.toJson<String>(subject),
      'paper': serializer.toJson<String>(paper),
      'questionType': serializer.toJson<String>(questionType),
      'maharashtraFlag': serializer.toJson<bool>(maharashtraFlag),
      'priority': serializer.toJson<String>(priority),
      'title': serializer.toJson<String>(title),
      'summary': serializer.toJson<String>(summary),
      'whyItMatters': serializer.toJson<String>(whyItMatters),
      'questionsJson': serializer.toJson<String>(questionsJson),
      'imageUrl': serializer.toJson<String?>(imageUrl),
      'imageCredit': serializer.toJson<String?>(imageCredit),
      'isCorrection': serializer.toJson<bool>(isCorrection),
      'correctionNote': serializer.toJson<String?>(correctionNote),
      'isRead': serializer.toJson<bool>(isRead),
      'readAt': serializer.toJson<DateTime?>(readAt),
    };
  }

  CachedNewsItem copyWith({
    String? id,
    String? lang,
    String? sourceId,
    String? sourceUrl,
    DateTime? publishedAt,
    String? exam,
    String? subject,
    String? paper,
    String? questionType,
    bool? maharashtraFlag,
    String? priority,
    String? title,
    String? summary,
    String? whyItMatters,
    String? questionsJson,
    Value<String?> imageUrl = const Value.absent(),
    Value<String?> imageCredit = const Value.absent(),
    bool? isCorrection,
    Value<String?> correctionNote = const Value.absent(),
    bool? isRead,
    Value<DateTime?> readAt = const Value.absent(),
  }) => CachedNewsItem(
    id: id ?? this.id,
    lang: lang ?? this.lang,
    sourceId: sourceId ?? this.sourceId,
    sourceUrl: sourceUrl ?? this.sourceUrl,
    publishedAt: publishedAt ?? this.publishedAt,
    exam: exam ?? this.exam,
    subject: subject ?? this.subject,
    paper: paper ?? this.paper,
    questionType: questionType ?? this.questionType,
    maharashtraFlag: maharashtraFlag ?? this.maharashtraFlag,
    priority: priority ?? this.priority,
    title: title ?? this.title,
    summary: summary ?? this.summary,
    whyItMatters: whyItMatters ?? this.whyItMatters,
    questionsJson: questionsJson ?? this.questionsJson,
    imageUrl: imageUrl.present ? imageUrl.value : this.imageUrl,
    imageCredit: imageCredit.present ? imageCredit.value : this.imageCredit,
    isCorrection: isCorrection ?? this.isCorrection,
    correctionNote: correctionNote.present
        ? correctionNote.value
        : this.correctionNote,
    isRead: isRead ?? this.isRead,
    readAt: readAt.present ? readAt.value : this.readAt,
  );
  CachedNewsItem copyWithCompanion(CachedNewsItemsCompanion data) {
    return CachedNewsItem(
      id: data.id.present ? data.id.value : this.id,
      lang: data.lang.present ? data.lang.value : this.lang,
      sourceId: data.sourceId.present ? data.sourceId.value : this.sourceId,
      sourceUrl: data.sourceUrl.present ? data.sourceUrl.value : this.sourceUrl,
      publishedAt: data.publishedAt.present
          ? data.publishedAt.value
          : this.publishedAt,
      exam: data.exam.present ? data.exam.value : this.exam,
      subject: data.subject.present ? data.subject.value : this.subject,
      paper: data.paper.present ? data.paper.value : this.paper,
      questionType: data.questionType.present
          ? data.questionType.value
          : this.questionType,
      maharashtraFlag: data.maharashtraFlag.present
          ? data.maharashtraFlag.value
          : this.maharashtraFlag,
      priority: data.priority.present ? data.priority.value : this.priority,
      title: data.title.present ? data.title.value : this.title,
      summary: data.summary.present ? data.summary.value : this.summary,
      whyItMatters: data.whyItMatters.present
          ? data.whyItMatters.value
          : this.whyItMatters,
      questionsJson: data.questionsJson.present
          ? data.questionsJson.value
          : this.questionsJson,
      imageUrl: data.imageUrl.present ? data.imageUrl.value : this.imageUrl,
      imageCredit: data.imageCredit.present
          ? data.imageCredit.value
          : this.imageCredit,
      isCorrection: data.isCorrection.present
          ? data.isCorrection.value
          : this.isCorrection,
      correctionNote: data.correctionNote.present
          ? data.correctionNote.value
          : this.correctionNote,
      isRead: data.isRead.present ? data.isRead.value : this.isRead,
      readAt: data.readAt.present ? data.readAt.value : this.readAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CachedNewsItem(')
          ..write('id: $id, ')
          ..write('lang: $lang, ')
          ..write('sourceId: $sourceId, ')
          ..write('sourceUrl: $sourceUrl, ')
          ..write('publishedAt: $publishedAt, ')
          ..write('exam: $exam, ')
          ..write('subject: $subject, ')
          ..write('paper: $paper, ')
          ..write('questionType: $questionType, ')
          ..write('maharashtraFlag: $maharashtraFlag, ')
          ..write('priority: $priority, ')
          ..write('title: $title, ')
          ..write('summary: $summary, ')
          ..write('whyItMatters: $whyItMatters, ')
          ..write('questionsJson: $questionsJson, ')
          ..write('imageUrl: $imageUrl, ')
          ..write('imageCredit: $imageCredit, ')
          ..write('isCorrection: $isCorrection, ')
          ..write('correctionNote: $correctionNote, ')
          ..write('isRead: $isRead, ')
          ..write('readAt: $readAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    lang,
    sourceId,
    sourceUrl,
    publishedAt,
    exam,
    subject,
    paper,
    questionType,
    maharashtraFlag,
    priority,
    title,
    summary,
    whyItMatters,
    questionsJson,
    imageUrl,
    imageCredit,
    isCorrection,
    correctionNote,
    isRead,
    readAt,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CachedNewsItem &&
          other.id == this.id &&
          other.lang == this.lang &&
          other.sourceId == this.sourceId &&
          other.sourceUrl == this.sourceUrl &&
          other.publishedAt == this.publishedAt &&
          other.exam == this.exam &&
          other.subject == this.subject &&
          other.paper == this.paper &&
          other.questionType == this.questionType &&
          other.maharashtraFlag == this.maharashtraFlag &&
          other.priority == this.priority &&
          other.title == this.title &&
          other.summary == this.summary &&
          other.whyItMatters == this.whyItMatters &&
          other.questionsJson == this.questionsJson &&
          other.imageUrl == this.imageUrl &&
          other.imageCredit == this.imageCredit &&
          other.isCorrection == this.isCorrection &&
          other.correctionNote == this.correctionNote &&
          other.isRead == this.isRead &&
          other.readAt == this.readAt);
}

class CachedNewsItemsCompanion extends UpdateCompanion<CachedNewsItem> {
  final Value<String> id;
  final Value<String> lang;
  final Value<String> sourceId;
  final Value<String> sourceUrl;
  final Value<DateTime> publishedAt;
  final Value<String> exam;
  final Value<String> subject;
  final Value<String> paper;
  final Value<String> questionType;
  final Value<bool> maharashtraFlag;
  final Value<String> priority;
  final Value<String> title;
  final Value<String> summary;
  final Value<String> whyItMatters;
  final Value<String> questionsJson;
  final Value<String?> imageUrl;
  final Value<String?> imageCredit;
  final Value<bool> isCorrection;
  final Value<String?> correctionNote;
  final Value<bool> isRead;
  final Value<DateTime?> readAt;
  final Value<int> rowid;
  const CachedNewsItemsCompanion({
    this.id = const Value.absent(),
    this.lang = const Value.absent(),
    this.sourceId = const Value.absent(),
    this.sourceUrl = const Value.absent(),
    this.publishedAt = const Value.absent(),
    this.exam = const Value.absent(),
    this.subject = const Value.absent(),
    this.paper = const Value.absent(),
    this.questionType = const Value.absent(),
    this.maharashtraFlag = const Value.absent(),
    this.priority = const Value.absent(),
    this.title = const Value.absent(),
    this.summary = const Value.absent(),
    this.whyItMatters = const Value.absent(),
    this.questionsJson = const Value.absent(),
    this.imageUrl = const Value.absent(),
    this.imageCredit = const Value.absent(),
    this.isCorrection = const Value.absent(),
    this.correctionNote = const Value.absent(),
    this.isRead = const Value.absent(),
    this.readAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CachedNewsItemsCompanion.insert({
    required String id,
    required String lang,
    required String sourceId,
    required String sourceUrl,
    required DateTime publishedAt,
    required String exam,
    required String subject,
    required String paper,
    required String questionType,
    required bool maharashtraFlag,
    required String priority,
    required String title,
    required String summary,
    required String whyItMatters,
    required String questionsJson,
    this.imageUrl = const Value.absent(),
    this.imageCredit = const Value.absent(),
    this.isCorrection = const Value.absent(),
    this.correctionNote = const Value.absent(),
    this.isRead = const Value.absent(),
    this.readAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       lang = Value(lang),
       sourceId = Value(sourceId),
       sourceUrl = Value(sourceUrl),
       publishedAt = Value(publishedAt),
       exam = Value(exam),
       subject = Value(subject),
       paper = Value(paper),
       questionType = Value(questionType),
       maharashtraFlag = Value(maharashtraFlag),
       priority = Value(priority),
       title = Value(title),
       summary = Value(summary),
       whyItMatters = Value(whyItMatters),
       questionsJson = Value(questionsJson);
  static Insertable<CachedNewsItem> custom({
    Expression<String>? id,
    Expression<String>? lang,
    Expression<String>? sourceId,
    Expression<String>? sourceUrl,
    Expression<DateTime>? publishedAt,
    Expression<String>? exam,
    Expression<String>? subject,
    Expression<String>? paper,
    Expression<String>? questionType,
    Expression<bool>? maharashtraFlag,
    Expression<String>? priority,
    Expression<String>? title,
    Expression<String>? summary,
    Expression<String>? whyItMatters,
    Expression<String>? questionsJson,
    Expression<String>? imageUrl,
    Expression<String>? imageCredit,
    Expression<bool>? isCorrection,
    Expression<String>? correctionNote,
    Expression<bool>? isRead,
    Expression<DateTime>? readAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (lang != null) 'lang': lang,
      if (sourceId != null) 'source_id': sourceId,
      if (sourceUrl != null) 'source_url': sourceUrl,
      if (publishedAt != null) 'published_at': publishedAt,
      if (exam != null) 'exam': exam,
      if (subject != null) 'subject': subject,
      if (paper != null) 'paper': paper,
      if (questionType != null) 'question_type': questionType,
      if (maharashtraFlag != null) 'maharashtra_flag': maharashtraFlag,
      if (priority != null) 'priority': priority,
      if (title != null) 'title': title,
      if (summary != null) 'summary': summary,
      if (whyItMatters != null) 'why_it_matters': whyItMatters,
      if (questionsJson != null) 'questions_json': questionsJson,
      if (imageUrl != null) 'image_url': imageUrl,
      if (imageCredit != null) 'image_credit': imageCredit,
      if (isCorrection != null) 'is_correction': isCorrection,
      if (correctionNote != null) 'correction_note': correctionNote,
      if (isRead != null) 'is_read': isRead,
      if (readAt != null) 'read_at': readAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CachedNewsItemsCompanion copyWith({
    Value<String>? id,
    Value<String>? lang,
    Value<String>? sourceId,
    Value<String>? sourceUrl,
    Value<DateTime>? publishedAt,
    Value<String>? exam,
    Value<String>? subject,
    Value<String>? paper,
    Value<String>? questionType,
    Value<bool>? maharashtraFlag,
    Value<String>? priority,
    Value<String>? title,
    Value<String>? summary,
    Value<String>? whyItMatters,
    Value<String>? questionsJson,
    Value<String?>? imageUrl,
    Value<String?>? imageCredit,
    Value<bool>? isCorrection,
    Value<String?>? correctionNote,
    Value<bool>? isRead,
    Value<DateTime?>? readAt,
    Value<int>? rowid,
  }) {
    return CachedNewsItemsCompanion(
      id: id ?? this.id,
      lang: lang ?? this.lang,
      sourceId: sourceId ?? this.sourceId,
      sourceUrl: sourceUrl ?? this.sourceUrl,
      publishedAt: publishedAt ?? this.publishedAt,
      exam: exam ?? this.exam,
      subject: subject ?? this.subject,
      paper: paper ?? this.paper,
      questionType: questionType ?? this.questionType,
      maharashtraFlag: maharashtraFlag ?? this.maharashtraFlag,
      priority: priority ?? this.priority,
      title: title ?? this.title,
      summary: summary ?? this.summary,
      whyItMatters: whyItMatters ?? this.whyItMatters,
      questionsJson: questionsJson ?? this.questionsJson,
      imageUrl: imageUrl ?? this.imageUrl,
      imageCredit: imageCredit ?? this.imageCredit,
      isCorrection: isCorrection ?? this.isCorrection,
      correctionNote: correctionNote ?? this.correctionNote,
      isRead: isRead ?? this.isRead,
      readAt: readAt ?? this.readAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (lang.present) {
      map['lang'] = Variable<String>(lang.value);
    }
    if (sourceId.present) {
      map['source_id'] = Variable<String>(sourceId.value);
    }
    if (sourceUrl.present) {
      map['source_url'] = Variable<String>(sourceUrl.value);
    }
    if (publishedAt.present) {
      map['published_at'] = Variable<DateTime>(publishedAt.value);
    }
    if (exam.present) {
      map['exam'] = Variable<String>(exam.value);
    }
    if (subject.present) {
      map['subject'] = Variable<String>(subject.value);
    }
    if (paper.present) {
      map['paper'] = Variable<String>(paper.value);
    }
    if (questionType.present) {
      map['question_type'] = Variable<String>(questionType.value);
    }
    if (maharashtraFlag.present) {
      map['maharashtra_flag'] = Variable<bool>(maharashtraFlag.value);
    }
    if (priority.present) {
      map['priority'] = Variable<String>(priority.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (summary.present) {
      map['summary'] = Variable<String>(summary.value);
    }
    if (whyItMatters.present) {
      map['why_it_matters'] = Variable<String>(whyItMatters.value);
    }
    if (questionsJson.present) {
      map['questions_json'] = Variable<String>(questionsJson.value);
    }
    if (imageUrl.present) {
      map['image_url'] = Variable<String>(imageUrl.value);
    }
    if (imageCredit.present) {
      map['image_credit'] = Variable<String>(imageCredit.value);
    }
    if (isCorrection.present) {
      map['is_correction'] = Variable<bool>(isCorrection.value);
    }
    if (correctionNote.present) {
      map['correction_note'] = Variable<String>(correctionNote.value);
    }
    if (isRead.present) {
      map['is_read'] = Variable<bool>(isRead.value);
    }
    if (readAt.present) {
      map['read_at'] = Variable<DateTime>(readAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CachedNewsItemsCompanion(')
          ..write('id: $id, ')
          ..write('lang: $lang, ')
          ..write('sourceId: $sourceId, ')
          ..write('sourceUrl: $sourceUrl, ')
          ..write('publishedAt: $publishedAt, ')
          ..write('exam: $exam, ')
          ..write('subject: $subject, ')
          ..write('paper: $paper, ')
          ..write('questionType: $questionType, ')
          ..write('maharashtraFlag: $maharashtraFlag, ')
          ..write('priority: $priority, ')
          ..write('title: $title, ')
          ..write('summary: $summary, ')
          ..write('whyItMatters: $whyItMatters, ')
          ..write('questionsJson: $questionsJson, ')
          ..write('imageUrl: $imageUrl, ')
          ..write('imageCredit: $imageCredit, ')
          ..write('isCorrection: $isCorrection, ')
          ..write('correctionNote: $correctionNote, ')
          ..write('isRead: $isRead, ')
          ..write('readAt: $readAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $RevisionCardsTable extends RevisionCards
    with TableInfo<$RevisionCardsTable, RevisionCard> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RevisionCardsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _newsIdMeta = const VerificationMeta('newsId');
  @override
  late final GeneratedColumn<String> newsId = GeneratedColumn<String>(
    'news_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _questionIndexMeta = const VerificationMeta(
    'questionIndex',
  );
  @override
  late final GeneratedColumn<int> questionIndex = GeneratedColumn<int>(
    'question_index',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _questionMeta = const VerificationMeta(
    'question',
  );
  @override
  late final GeneratedColumn<String> question = GeneratedColumn<String>(
    'question',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _answerMeta = const VerificationMeta('answer');
  @override
  late final GeneratedColumn<String> answer = GeneratedColumn<String>(
    'answer',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _intervalDaysMeta = const VerificationMeta(
    'intervalDays',
  );
  @override
  late final GeneratedColumn<int> intervalDays = GeneratedColumn<int>(
    'interval_days',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _nextDueAtMeta = const VerificationMeta(
    'nextDueAt',
  );
  @override
  late final GeneratedColumn<DateTime> nextDueAt = GeneratedColumn<DateTime>(
    'next_due_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _confidenceMeta = const VerificationMeta(
    'confidence',
  );
  @override
  late final GeneratedColumn<int> confidence = GeneratedColumn<int>(
    'confidence',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(2),
  );
  @override
  List<GeneratedColumn> get $columns => [
    newsId,
    questionIndex,
    question,
    answer,
    intervalDays,
    nextDueAt,
    confidence,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'revision_cards';
  @override
  VerificationContext validateIntegrity(
    Insertable<RevisionCard> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('news_id')) {
      context.handle(
        _newsIdMeta,
        newsId.isAcceptableOrUnknown(data['news_id']!, _newsIdMeta),
      );
    } else if (isInserting) {
      context.missing(_newsIdMeta);
    }
    if (data.containsKey('question_index')) {
      context.handle(
        _questionIndexMeta,
        questionIndex.isAcceptableOrUnknown(
          data['question_index']!,
          _questionIndexMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_questionIndexMeta);
    }
    if (data.containsKey('question')) {
      context.handle(
        _questionMeta,
        question.isAcceptableOrUnknown(data['question']!, _questionMeta),
      );
    } else if (isInserting) {
      context.missing(_questionMeta);
    }
    if (data.containsKey('answer')) {
      context.handle(
        _answerMeta,
        answer.isAcceptableOrUnknown(data['answer']!, _answerMeta),
      );
    } else if (isInserting) {
      context.missing(_answerMeta);
    }
    if (data.containsKey('interval_days')) {
      context.handle(
        _intervalDaysMeta,
        intervalDays.isAcceptableOrUnknown(
          data['interval_days']!,
          _intervalDaysMeta,
        ),
      );
    }
    if (data.containsKey('next_due_at')) {
      context.handle(
        _nextDueAtMeta,
        nextDueAt.isAcceptableOrUnknown(data['next_due_at']!, _nextDueAtMeta),
      );
    } else if (isInserting) {
      context.missing(_nextDueAtMeta);
    }
    if (data.containsKey('confidence')) {
      context.handle(
        _confidenceMeta,
        confidence.isAcceptableOrUnknown(data['confidence']!, _confidenceMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {newsId, questionIndex};
  @override
  RevisionCard map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RevisionCard(
      newsId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}news_id'],
      )!,
      questionIndex: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}question_index'],
      )!,
      question: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}question'],
      )!,
      answer: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}answer'],
      )!,
      intervalDays: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}interval_days'],
      )!,
      nextDueAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}next_due_at'],
      )!,
      confidence: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}confidence'],
      )!,
    );
  }

  @override
  $RevisionCardsTable createAlias(String alias) {
    return $RevisionCardsTable(attachedDatabase, alias);
  }
}

class RevisionCard extends DataClass implements Insertable<RevisionCard> {
  final String newsId;
  final int questionIndex;
  final String question;
  final String answer;
  final int intervalDays;
  final DateTime nextDueAt;
  final int confidence;
  const RevisionCard({
    required this.newsId,
    required this.questionIndex,
    required this.question,
    required this.answer,
    required this.intervalDays,
    required this.nextDueAt,
    required this.confidence,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['news_id'] = Variable<String>(newsId);
    map['question_index'] = Variable<int>(questionIndex);
    map['question'] = Variable<String>(question);
    map['answer'] = Variable<String>(answer);
    map['interval_days'] = Variable<int>(intervalDays);
    map['next_due_at'] = Variable<DateTime>(nextDueAt);
    map['confidence'] = Variable<int>(confidence);
    return map;
  }

  RevisionCardsCompanion toCompanion(bool nullToAbsent) {
    return RevisionCardsCompanion(
      newsId: Value(newsId),
      questionIndex: Value(questionIndex),
      question: Value(question),
      answer: Value(answer),
      intervalDays: Value(intervalDays),
      nextDueAt: Value(nextDueAt),
      confidence: Value(confidence),
    );
  }

  factory RevisionCard.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RevisionCard(
      newsId: serializer.fromJson<String>(json['newsId']),
      questionIndex: serializer.fromJson<int>(json['questionIndex']),
      question: serializer.fromJson<String>(json['question']),
      answer: serializer.fromJson<String>(json['answer']),
      intervalDays: serializer.fromJson<int>(json['intervalDays']),
      nextDueAt: serializer.fromJson<DateTime>(json['nextDueAt']),
      confidence: serializer.fromJson<int>(json['confidence']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'newsId': serializer.toJson<String>(newsId),
      'questionIndex': serializer.toJson<int>(questionIndex),
      'question': serializer.toJson<String>(question),
      'answer': serializer.toJson<String>(answer),
      'intervalDays': serializer.toJson<int>(intervalDays),
      'nextDueAt': serializer.toJson<DateTime>(nextDueAt),
      'confidence': serializer.toJson<int>(confidence),
    };
  }

  RevisionCard copyWith({
    String? newsId,
    int? questionIndex,
    String? question,
    String? answer,
    int? intervalDays,
    DateTime? nextDueAt,
    int? confidence,
  }) => RevisionCard(
    newsId: newsId ?? this.newsId,
    questionIndex: questionIndex ?? this.questionIndex,
    question: question ?? this.question,
    answer: answer ?? this.answer,
    intervalDays: intervalDays ?? this.intervalDays,
    nextDueAt: nextDueAt ?? this.nextDueAt,
    confidence: confidence ?? this.confidence,
  );
  RevisionCard copyWithCompanion(RevisionCardsCompanion data) {
    return RevisionCard(
      newsId: data.newsId.present ? data.newsId.value : this.newsId,
      questionIndex: data.questionIndex.present
          ? data.questionIndex.value
          : this.questionIndex,
      question: data.question.present ? data.question.value : this.question,
      answer: data.answer.present ? data.answer.value : this.answer,
      intervalDays: data.intervalDays.present
          ? data.intervalDays.value
          : this.intervalDays,
      nextDueAt: data.nextDueAt.present ? data.nextDueAt.value : this.nextDueAt,
      confidence: data.confidence.present
          ? data.confidence.value
          : this.confidence,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RevisionCard(')
          ..write('newsId: $newsId, ')
          ..write('questionIndex: $questionIndex, ')
          ..write('question: $question, ')
          ..write('answer: $answer, ')
          ..write('intervalDays: $intervalDays, ')
          ..write('nextDueAt: $nextDueAt, ')
          ..write('confidence: $confidence')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    newsId,
    questionIndex,
    question,
    answer,
    intervalDays,
    nextDueAt,
    confidence,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RevisionCard &&
          other.newsId == this.newsId &&
          other.questionIndex == this.questionIndex &&
          other.question == this.question &&
          other.answer == this.answer &&
          other.intervalDays == this.intervalDays &&
          other.nextDueAt == this.nextDueAt &&
          other.confidence == this.confidence);
}

class RevisionCardsCompanion extends UpdateCompanion<RevisionCard> {
  final Value<String> newsId;
  final Value<int> questionIndex;
  final Value<String> question;
  final Value<String> answer;
  final Value<int> intervalDays;
  final Value<DateTime> nextDueAt;
  final Value<int> confidence;
  final Value<int> rowid;
  const RevisionCardsCompanion({
    this.newsId = const Value.absent(),
    this.questionIndex = const Value.absent(),
    this.question = const Value.absent(),
    this.answer = const Value.absent(),
    this.intervalDays = const Value.absent(),
    this.nextDueAt = const Value.absent(),
    this.confidence = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  RevisionCardsCompanion.insert({
    required String newsId,
    required int questionIndex,
    required String question,
    required String answer,
    this.intervalDays = const Value.absent(),
    required DateTime nextDueAt,
    this.confidence = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : newsId = Value(newsId),
       questionIndex = Value(questionIndex),
       question = Value(question),
       answer = Value(answer),
       nextDueAt = Value(nextDueAt);
  static Insertable<RevisionCard> custom({
    Expression<String>? newsId,
    Expression<int>? questionIndex,
    Expression<String>? question,
    Expression<String>? answer,
    Expression<int>? intervalDays,
    Expression<DateTime>? nextDueAt,
    Expression<int>? confidence,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (newsId != null) 'news_id': newsId,
      if (questionIndex != null) 'question_index': questionIndex,
      if (question != null) 'question': question,
      if (answer != null) 'answer': answer,
      if (intervalDays != null) 'interval_days': intervalDays,
      if (nextDueAt != null) 'next_due_at': nextDueAt,
      if (confidence != null) 'confidence': confidence,
      if (rowid != null) 'rowid': rowid,
    });
  }

  RevisionCardsCompanion copyWith({
    Value<String>? newsId,
    Value<int>? questionIndex,
    Value<String>? question,
    Value<String>? answer,
    Value<int>? intervalDays,
    Value<DateTime>? nextDueAt,
    Value<int>? confidence,
    Value<int>? rowid,
  }) {
    return RevisionCardsCompanion(
      newsId: newsId ?? this.newsId,
      questionIndex: questionIndex ?? this.questionIndex,
      question: question ?? this.question,
      answer: answer ?? this.answer,
      intervalDays: intervalDays ?? this.intervalDays,
      nextDueAt: nextDueAt ?? this.nextDueAt,
      confidence: confidence ?? this.confidence,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (newsId.present) {
      map['news_id'] = Variable<String>(newsId.value);
    }
    if (questionIndex.present) {
      map['question_index'] = Variable<int>(questionIndex.value);
    }
    if (question.present) {
      map['question'] = Variable<String>(question.value);
    }
    if (answer.present) {
      map['answer'] = Variable<String>(answer.value);
    }
    if (intervalDays.present) {
      map['interval_days'] = Variable<int>(intervalDays.value);
    }
    if (nextDueAt.present) {
      map['next_due_at'] = Variable<DateTime>(nextDueAt.value);
    }
    if (confidence.present) {
      map['confidence'] = Variable<int>(confidence.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RevisionCardsCompanion(')
          ..write('newsId: $newsId, ')
          ..write('questionIndex: $questionIndex, ')
          ..write('question: $question, ')
          ..write('answer: $answer, ')
          ..write('intervalDays: $intervalDays, ')
          ..write('nextDueAt: $nextDueAt, ')
          ..write('confidence: $confidence, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $CachedNewsItemsTable cachedNewsItems = $CachedNewsItemsTable(
    this,
  );
  late final $RevisionCardsTable revisionCards = $RevisionCardsTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    cachedNewsItems,
    revisionCards,
  ];
}

typedef $$CachedNewsItemsTableCreateCompanionBuilder =
    CachedNewsItemsCompanion Function({
      required String id,
      required String lang,
      required String sourceId,
      required String sourceUrl,
      required DateTime publishedAt,
      required String exam,
      required String subject,
      required String paper,
      required String questionType,
      required bool maharashtraFlag,
      required String priority,
      required String title,
      required String summary,
      required String whyItMatters,
      required String questionsJson,
      Value<String?> imageUrl,
      Value<String?> imageCredit,
      Value<bool> isCorrection,
      Value<String?> correctionNote,
      Value<bool> isRead,
      Value<DateTime?> readAt,
      Value<int> rowid,
    });
typedef $$CachedNewsItemsTableUpdateCompanionBuilder =
    CachedNewsItemsCompanion Function({
      Value<String> id,
      Value<String> lang,
      Value<String> sourceId,
      Value<String> sourceUrl,
      Value<DateTime> publishedAt,
      Value<String> exam,
      Value<String> subject,
      Value<String> paper,
      Value<String> questionType,
      Value<bool> maharashtraFlag,
      Value<String> priority,
      Value<String> title,
      Value<String> summary,
      Value<String> whyItMatters,
      Value<String> questionsJson,
      Value<String?> imageUrl,
      Value<String?> imageCredit,
      Value<bool> isCorrection,
      Value<String?> correctionNote,
      Value<bool> isRead,
      Value<DateTime?> readAt,
      Value<int> rowid,
    });

class $$CachedNewsItemsTableFilterComposer
    extends Composer<_$AppDatabase, $CachedNewsItemsTable> {
  $$CachedNewsItemsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lang => $composableBuilder(
    column: $table.lang,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourceId => $composableBuilder(
    column: $table.sourceId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourceUrl => $composableBuilder(
    column: $table.sourceUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get publishedAt => $composableBuilder(
    column: $table.publishedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get exam => $composableBuilder(
    column: $table.exam,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get subject => $composableBuilder(
    column: $table.subject,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get paper => $composableBuilder(
    column: $table.paper,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get questionType => $composableBuilder(
    column: $table.questionType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get maharashtraFlag => $composableBuilder(
    column: $table.maharashtraFlag,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get priority => $composableBuilder(
    column: $table.priority,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get summary => $composableBuilder(
    column: $table.summary,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get whyItMatters => $composableBuilder(
    column: $table.whyItMatters,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get questionsJson => $composableBuilder(
    column: $table.questionsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get imageUrl => $composableBuilder(
    column: $table.imageUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get imageCredit => $composableBuilder(
    column: $table.imageCredit,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isCorrection => $composableBuilder(
    column: $table.isCorrection,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get correctionNote => $composableBuilder(
    column: $table.correctionNote,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isRead => $composableBuilder(
    column: $table.isRead,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get readAt => $composableBuilder(
    column: $table.readAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CachedNewsItemsTableOrderingComposer
    extends Composer<_$AppDatabase, $CachedNewsItemsTable> {
  $$CachedNewsItemsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lang => $composableBuilder(
    column: $table.lang,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceId => $composableBuilder(
    column: $table.sourceId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceUrl => $composableBuilder(
    column: $table.sourceUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get publishedAt => $composableBuilder(
    column: $table.publishedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get exam => $composableBuilder(
    column: $table.exam,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get subject => $composableBuilder(
    column: $table.subject,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get paper => $composableBuilder(
    column: $table.paper,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get questionType => $composableBuilder(
    column: $table.questionType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get maharashtraFlag => $composableBuilder(
    column: $table.maharashtraFlag,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get priority => $composableBuilder(
    column: $table.priority,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get summary => $composableBuilder(
    column: $table.summary,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get whyItMatters => $composableBuilder(
    column: $table.whyItMatters,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get questionsJson => $composableBuilder(
    column: $table.questionsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get imageUrl => $composableBuilder(
    column: $table.imageUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get imageCredit => $composableBuilder(
    column: $table.imageCredit,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isCorrection => $composableBuilder(
    column: $table.isCorrection,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get correctionNote => $composableBuilder(
    column: $table.correctionNote,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isRead => $composableBuilder(
    column: $table.isRead,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get readAt => $composableBuilder(
    column: $table.readAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CachedNewsItemsTableAnnotationComposer
    extends Composer<_$AppDatabase, $CachedNewsItemsTable> {
  $$CachedNewsItemsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get lang =>
      $composableBuilder(column: $table.lang, builder: (column) => column);

  GeneratedColumn<String> get sourceId =>
      $composableBuilder(column: $table.sourceId, builder: (column) => column);

  GeneratedColumn<String> get sourceUrl =>
      $composableBuilder(column: $table.sourceUrl, builder: (column) => column);

  GeneratedColumn<DateTime> get publishedAt => $composableBuilder(
    column: $table.publishedAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get exam =>
      $composableBuilder(column: $table.exam, builder: (column) => column);

  GeneratedColumn<String> get subject =>
      $composableBuilder(column: $table.subject, builder: (column) => column);

  GeneratedColumn<String> get paper =>
      $composableBuilder(column: $table.paper, builder: (column) => column);

  GeneratedColumn<String> get questionType => $composableBuilder(
    column: $table.questionType,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get maharashtraFlag => $composableBuilder(
    column: $table.maharashtraFlag,
    builder: (column) => column,
  );

  GeneratedColumn<String> get priority =>
      $composableBuilder(column: $table.priority, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get summary =>
      $composableBuilder(column: $table.summary, builder: (column) => column);

  GeneratedColumn<String> get whyItMatters => $composableBuilder(
    column: $table.whyItMatters,
    builder: (column) => column,
  );

  GeneratedColumn<String> get questionsJson => $composableBuilder(
    column: $table.questionsJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get imageUrl =>
      $composableBuilder(column: $table.imageUrl, builder: (column) => column);

  GeneratedColumn<String> get imageCredit => $composableBuilder(
    column: $table.imageCredit,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isCorrection => $composableBuilder(
    column: $table.isCorrection,
    builder: (column) => column,
  );

  GeneratedColumn<String> get correctionNote => $composableBuilder(
    column: $table.correctionNote,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isRead =>
      $composableBuilder(column: $table.isRead, builder: (column) => column);

  GeneratedColumn<DateTime> get readAt =>
      $composableBuilder(column: $table.readAt, builder: (column) => column);
}

class $$CachedNewsItemsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CachedNewsItemsTable,
          CachedNewsItem,
          $$CachedNewsItemsTableFilterComposer,
          $$CachedNewsItemsTableOrderingComposer,
          $$CachedNewsItemsTableAnnotationComposer,
          $$CachedNewsItemsTableCreateCompanionBuilder,
          $$CachedNewsItemsTableUpdateCompanionBuilder,
          (
            CachedNewsItem,
            BaseReferences<
              _$AppDatabase,
              $CachedNewsItemsTable,
              CachedNewsItem
            >,
          ),
          CachedNewsItem,
          PrefetchHooks Function()
        > {
  $$CachedNewsItemsTableTableManager(
    _$AppDatabase db,
    $CachedNewsItemsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CachedNewsItemsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CachedNewsItemsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CachedNewsItemsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> lang = const Value.absent(),
                Value<String> sourceId = const Value.absent(),
                Value<String> sourceUrl = const Value.absent(),
                Value<DateTime> publishedAt = const Value.absent(),
                Value<String> exam = const Value.absent(),
                Value<String> subject = const Value.absent(),
                Value<String> paper = const Value.absent(),
                Value<String> questionType = const Value.absent(),
                Value<bool> maharashtraFlag = const Value.absent(),
                Value<String> priority = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> summary = const Value.absent(),
                Value<String> whyItMatters = const Value.absent(),
                Value<String> questionsJson = const Value.absent(),
                Value<String?> imageUrl = const Value.absent(),
                Value<String?> imageCredit = const Value.absent(),
                Value<bool> isCorrection = const Value.absent(),
                Value<String?> correctionNote = const Value.absent(),
                Value<bool> isRead = const Value.absent(),
                Value<DateTime?> readAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CachedNewsItemsCompanion(
                id: id,
                lang: lang,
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
                questionsJson: questionsJson,
                imageUrl: imageUrl,
                imageCredit: imageCredit,
                isCorrection: isCorrection,
                correctionNote: correctionNote,
                isRead: isRead,
                readAt: readAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String lang,
                required String sourceId,
                required String sourceUrl,
                required DateTime publishedAt,
                required String exam,
                required String subject,
                required String paper,
                required String questionType,
                required bool maharashtraFlag,
                required String priority,
                required String title,
                required String summary,
                required String whyItMatters,
                required String questionsJson,
                Value<String?> imageUrl = const Value.absent(),
                Value<String?> imageCredit = const Value.absent(),
                Value<bool> isCorrection = const Value.absent(),
                Value<String?> correctionNote = const Value.absent(),
                Value<bool> isRead = const Value.absent(),
                Value<DateTime?> readAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CachedNewsItemsCompanion.insert(
                id: id,
                lang: lang,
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
                questionsJson: questionsJson,
                imageUrl: imageUrl,
                imageCredit: imageCredit,
                isCorrection: isCorrection,
                correctionNote: correctionNote,
                isRead: isRead,
                readAt: readAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CachedNewsItemsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CachedNewsItemsTable,
      CachedNewsItem,
      $$CachedNewsItemsTableFilterComposer,
      $$CachedNewsItemsTableOrderingComposer,
      $$CachedNewsItemsTableAnnotationComposer,
      $$CachedNewsItemsTableCreateCompanionBuilder,
      $$CachedNewsItemsTableUpdateCompanionBuilder,
      (
        CachedNewsItem,
        BaseReferences<_$AppDatabase, $CachedNewsItemsTable, CachedNewsItem>,
      ),
      CachedNewsItem,
      PrefetchHooks Function()
    >;
typedef $$RevisionCardsTableCreateCompanionBuilder =
    RevisionCardsCompanion Function({
      required String newsId,
      required int questionIndex,
      required String question,
      required String answer,
      Value<int> intervalDays,
      required DateTime nextDueAt,
      Value<int> confidence,
      Value<int> rowid,
    });
typedef $$RevisionCardsTableUpdateCompanionBuilder =
    RevisionCardsCompanion Function({
      Value<String> newsId,
      Value<int> questionIndex,
      Value<String> question,
      Value<String> answer,
      Value<int> intervalDays,
      Value<DateTime> nextDueAt,
      Value<int> confidence,
      Value<int> rowid,
    });

class $$RevisionCardsTableFilterComposer
    extends Composer<_$AppDatabase, $RevisionCardsTable> {
  $$RevisionCardsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get newsId => $composableBuilder(
    column: $table.newsId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get questionIndex => $composableBuilder(
    column: $table.questionIndex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get question => $composableBuilder(
    column: $table.question,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get answer => $composableBuilder(
    column: $table.answer,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get intervalDays => $composableBuilder(
    column: $table.intervalDays,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get nextDueAt => $composableBuilder(
    column: $table.nextDueAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get confidence => $composableBuilder(
    column: $table.confidence,
    builder: (column) => ColumnFilters(column),
  );
}

class $$RevisionCardsTableOrderingComposer
    extends Composer<_$AppDatabase, $RevisionCardsTable> {
  $$RevisionCardsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get newsId => $composableBuilder(
    column: $table.newsId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get questionIndex => $composableBuilder(
    column: $table.questionIndex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get question => $composableBuilder(
    column: $table.question,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get answer => $composableBuilder(
    column: $table.answer,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get intervalDays => $composableBuilder(
    column: $table.intervalDays,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get nextDueAt => $composableBuilder(
    column: $table.nextDueAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get confidence => $composableBuilder(
    column: $table.confidence,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$RevisionCardsTableAnnotationComposer
    extends Composer<_$AppDatabase, $RevisionCardsTable> {
  $$RevisionCardsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get newsId =>
      $composableBuilder(column: $table.newsId, builder: (column) => column);

  GeneratedColumn<int> get questionIndex => $composableBuilder(
    column: $table.questionIndex,
    builder: (column) => column,
  );

  GeneratedColumn<String> get question =>
      $composableBuilder(column: $table.question, builder: (column) => column);

  GeneratedColumn<String> get answer =>
      $composableBuilder(column: $table.answer, builder: (column) => column);

  GeneratedColumn<int> get intervalDays => $composableBuilder(
    column: $table.intervalDays,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get nextDueAt =>
      $composableBuilder(column: $table.nextDueAt, builder: (column) => column);

  GeneratedColumn<int> get confidence => $composableBuilder(
    column: $table.confidence,
    builder: (column) => column,
  );
}

class $$RevisionCardsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $RevisionCardsTable,
          RevisionCard,
          $$RevisionCardsTableFilterComposer,
          $$RevisionCardsTableOrderingComposer,
          $$RevisionCardsTableAnnotationComposer,
          $$RevisionCardsTableCreateCompanionBuilder,
          $$RevisionCardsTableUpdateCompanionBuilder,
          (
            RevisionCard,
            BaseReferences<_$AppDatabase, $RevisionCardsTable, RevisionCard>,
          ),
          RevisionCard,
          PrefetchHooks Function()
        > {
  $$RevisionCardsTableTableManager(_$AppDatabase db, $RevisionCardsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RevisionCardsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RevisionCardsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RevisionCardsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> newsId = const Value.absent(),
                Value<int> questionIndex = const Value.absent(),
                Value<String> question = const Value.absent(),
                Value<String> answer = const Value.absent(),
                Value<int> intervalDays = const Value.absent(),
                Value<DateTime> nextDueAt = const Value.absent(),
                Value<int> confidence = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RevisionCardsCompanion(
                newsId: newsId,
                questionIndex: questionIndex,
                question: question,
                answer: answer,
                intervalDays: intervalDays,
                nextDueAt: nextDueAt,
                confidence: confidence,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String newsId,
                required int questionIndex,
                required String question,
                required String answer,
                Value<int> intervalDays = const Value.absent(),
                required DateTime nextDueAt,
                Value<int> confidence = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RevisionCardsCompanion.insert(
                newsId: newsId,
                questionIndex: questionIndex,
                question: question,
                answer: answer,
                intervalDays: intervalDays,
                nextDueAt: nextDueAt,
                confidence: confidence,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$RevisionCardsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $RevisionCardsTable,
      RevisionCard,
      $$RevisionCardsTableFilterComposer,
      $$RevisionCardsTableOrderingComposer,
      $$RevisionCardsTableAnnotationComposer,
      $$RevisionCardsTableCreateCompanionBuilder,
      $$RevisionCardsTableUpdateCompanionBuilder,
      (
        RevisionCard,
        BaseReferences<_$AppDatabase, $RevisionCardsTable, RevisionCard>,
      ),
      RevisionCard,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$CachedNewsItemsTableTableManager get cachedNewsItems =>
      $$CachedNewsItemsTableTableManager(_db, _db.cachedNewsItems);
  $$RevisionCardsTableTableManager get revisionCards =>
      $$RevisionCardsTableTableManager(_db, _db.revisionCards);
}
