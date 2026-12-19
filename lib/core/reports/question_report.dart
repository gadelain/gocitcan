import 'dart:math';

import 'package:flutter/foundation.dart';

/// Kind of problem reported on a question (wire values match the Worker).
enum ReportCategory {
  wrongAnswer('wrong_answer'),
  wrongExplanation('wrong_explanation'),
  typoTranslation('typo_translation'),
  outdated('outdated'),
  other('other');

  const ReportCategory(this.wireValue);

  final String wireValue;
}

/// A question report, queued locally until the relay accepts it.
@immutable
class QuestionReport {
  const QuestionReport({
    required this.reportId,
    required this.questionId,
    required this.category,
    required this.language,
    this.comment,
    this.questionText,
    this.selectedAnswer,
    this.correctAnswer,
    this.province,
    this.appVersion,
    this.platform = 'other',
  });

  /// Random id used by the relay to ignore duplicate deliveries.
  final String reportId;
  final int questionId;
  final ReportCategory category;
  final String language;
  final String? comment;
  final String? questionText;
  final String? selectedAnswer;
  final String? correctAnswer;
  final String? province;
  final String? appVersion;
  final String platform;

  static String newReportId([Random? random]) {
    final rng = random ?? Random.secure();
    const alphabet =
        'abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';
    return List.generate(
      20,
      (_) => alphabet[rng.nextInt(alphabet.length)],
    ).join();
  }

  Map<String, Object?> toJson() => {
    'reportId': reportId,
    'questionId': questionId,
    'category': category.wireValue,
    'language': language,
    'comment': comment,
    'questionText': questionText,
    'selectedAnswer': selectedAnswer,
    'correctAnswer': correctAnswer,
    'province': province,
    'appVersion': appVersion,
    'platform': platform,
  };

  static QuestionReport? fromJson(Map<String, dynamic> json) {
    final category = ReportCategory.values
        .where((c) => c.wireValue == json['category'])
        .firstOrNull;
    final id = json['questionId'];
    final reportId = json['reportId'];
    final language = json['language'];
    if (category == null ||
        id is! int ||
        reportId is! String ||
        language is! String) {
      return null;
    }
    return QuestionReport(
      reportId: reportId,
      questionId: id,
      category: category,
      language: language,
      comment: json['comment'] as String?,
      questionText: json['questionText'] as String?,
      selectedAnswer: json['selectedAnswer'] as String?,
      correctAnswer: json['correctAnswer'] as String?,
      province: json['province'] as String?,
      appVersion: json['appVersion'] as String?,
      platform: json['platform'] as String? ?? 'other',
    );
  }
}
