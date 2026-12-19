import 'dart:math';

import 'package:flutter/foundation.dart';

/// Question format in the question bank.
enum QuestionType {
  multipleChoice,
  trueFalse;

  static QuestionType fromJson(String value) {
    switch (value) {
      case 'multiple_choice':
        return QuestionType.multipleChoice;
      case 'true_false':
        return QuestionType.trueFalse;
      default:
        throw ArgumentError.value(value, 'type', 'Unknown QuestionType');
    }
  }
}

/// Geographic/governmental scope of a question.
enum Scope {
  national,
  provincial,
  municipal;

  static Scope fromJson(String value) {
    switch (value) {
      case 'national':
        return Scope.national;
      case 'provincial':
        return Scope.provincial;
      case 'municipal':
        return Scope.municipal;
      default:
        throw ArgumentError.value(value, 'scope', 'Unknown Scope');
    }
  }
}

/// Canonical list of all 13 Canadian provinces and territories
/// matching the `province` field in `data/questions_merged.json`.
const List<String> kCanadianProvinces = [
  'Alberta',
  'British Columbia',
  'Manitoba',
  'New Brunswick',
  'Newfoundland and Labrador',
  'Northwest Territories',
  'Nova Scotia',
  'Nunavut',
  'Ontario',
  'Prince Edward Island',
  'Quebec',
  'Saskatchewan',
  'Yukon',
];

/// Canonical list of question themes in `data/questions_merged.json`.
const List<String> kQuestionThemes = [
  'histoire',
  'gouvernement',
  'droits',
  'justice',
  'geographie',
  'symboles',
  'economie',
  'identite',
  'province',
];

/// Immutable citizenship exam question.
@immutable
class Question {
  const Question({
    required this.id,
    required this.type,
    required this.theme,
    required this.province,
    required this.scope,
    required this.questionFr,
    required this.questionEn,
    required this.optionsFr,
    required this.optionsEn,
    required this.correctIndex,
    required this.explanationFr,
    required this.explanationEn,
    required this.timeSensitive,
  });

  factory Question.fromJson(Map<String, dynamic> json) {
    final rawExpFr = json['explanation_fr'] as String?;
    final rawExpEn = json['explanation_en'] as String?;
    return Question(
      id: (json['id'] as num).toInt(),
      type: QuestionType.fromJson(json['type'] as String),
      theme: json['theme'] as String,
      province: json['province'] as String?,
      scope: Scope.fromJson(json['scope'] as String),
      questionFr: json['question_fr'] as String,
      questionEn: json['question_en'] as String,
      optionsFr: List<String>.unmodifiable(
        (json['options_fr'] as List<dynamic>).cast<String>(),
      ),
      optionsEn: List<String>.unmodifiable(
        (json['options_en'] as List<dynamic>).cast<String>(),
      ),
      correctIndex: (json['correct_index'] as num).toInt(),
      explanationFr: (rawExpFr == null || rawExpFr.trim().isEmpty)
          ? null
          : rawExpFr.trim(),
      explanationEn: (rawExpEn == null || rawExpEn.trim().isEmpty)
          ? null
          : rawExpEn.trim(),
      timeSensitive: json['time_sensitive'] as bool? ?? false,
    );
  }

  final int id;
  final QuestionType type;
  final String theme;
  final String? province;
  final Scope scope;
  final String questionFr;
  final String questionEn;
  final List<String> optionsFr;
  final List<String> optionsEn;
  final int correctIndex;
  final String? explanationFr;
  final String? explanationEn;
  final bool timeSensitive;

  bool _isEnglish(String lang) => lang.toLowerCase().startsWith('en');

  /// Question prompt in the requested language (`'fr'` or `'en'`).
  String text(String lang) => _isEnglish(lang) ? questionEn : questionFr;

  /// Answer options in the requested language (`'fr'` or `'en'`).
  List<String> options(String lang) => _isEnglish(lang) ? optionsEn : optionsFr;

  /// Optional explanation in the requested language, or `null` if unavailable.
  String? explanation(String lang) =>
      _isEnglish(lang) ? explanationEn : explanationFr;
}

/// A [Question] prepared for display with an option ordering (possibly shuffled)
/// and its remapped [correctIndex].
@immutable
class PresentedQuestion {
  const PresentedQuestion({
    required this.question,
    required this.optionOrder,
    required this.correctIndex,
  });

  /// Creates a [PresentedQuestion] keeping the original option order.
  factory PresentedQuestion.unshuffled(Question question) {
    final count = question.optionsFr.length;
    return PresentedQuestion(
      question: question,
      optionOrder: List<int>.unmodifiable(List<int>.generate(count, (i) => i)),
      correctIndex: question.correctIndex,
    );
  }

  /// Creates a [PresentedQuestion] with shuffled option order and remapped
  /// [correctIndex].
  factory PresentedQuestion.shuffled(Question question, [Random? random]) {
    final count = question.optionsFr.length;
    final order = List<int>.generate(count, (i) => i)..shuffle(random);
    final remappedCorrect = order.indexOf(question.correctIndex);
    return PresentedQuestion(
      question: question,
      optionOrder: List<int>.unmodifiable(order),
      correctIndex: remappedCorrect,
    );
  }

  final Question question;

  /// Maps displayed option index -> original index in [Question.options].
  final List<int> optionOrder;

  /// Index of the correct answer in the displayed [options] list.
  final int correctIndex;

  int get id => question.id;
  bool get timeSensitive => question.timeSensitive;
  String text(String lang) => question.text(lang);
  String? explanation(String lang) => question.explanation(lang);

  /// Displayed options in the requested language, ordered by [optionOrder].
  List<String> options(String lang) {
    final source = question.options(lang);
    return List<String>.unmodifiable([
      for (final idx in optionOrder) source[idx],
    ]);
  }
}
