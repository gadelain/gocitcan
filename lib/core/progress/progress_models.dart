import 'package:flutter/foundation.dart';

/// Per-question answer statistics.
@immutable
class QuestionStat {
  const QuestionStat({
    required this.questionId,
    required this.seenCount,
    required this.correctCount,
    required this.lastCorrect,
  });

  factory QuestionStat.fromJson(Map<String, dynamic> json) {
    return QuestionStat(
      questionId: (json['questionId'] as num).toInt(),
      seenCount: (json['seenCount'] as num).toInt(),
      correctCount: (json['correctCount'] as num).toInt(),
      lastCorrect: json['lastCorrect'] as bool,
    );
  }

  final int questionId;
  final int seenCount;
  final int correctCount;
  final bool lastCorrect;

  Map<String, dynamic> toJson() => {
    'questionId': questionId,
    'seenCount': seenCount,
    'correctCount': correctCount,
    'lastCorrect': lastCorrect,
  };
}

/// Summary of a completed mock exam.
@immutable
class ExamResult {
  const ExamResult({
    required this.date,
    required this.score,
    required this.total,
    required this.duration,
    required this.wrongQuestionIds,
  });

  factory ExamResult.fromJson(Map<String, dynamic> json) {
    return ExamResult(
      date: DateTime.parse(json['date'] as String),
      score: (json['score'] as num).toInt(),
      total: (json['total'] as num).toInt(),
      duration: Duration(seconds: (json['durationSeconds'] as num).toInt()),
      wrongQuestionIds: List<int>.unmodifiable(
        (json['wrongQuestionIds'] as List<dynamic>).map(
          (e) => (e as num).toInt(),
        ),
      ),
    );
  }

  final DateTime date;
  final int score;
  final int total;
  final Duration duration;
  final List<int> wrongQuestionIds;

  /// Official citizenship exam pass threshold is 75% (15/20).
  bool get passed => total > 0 && (score / total) >= 0.75;

  Map<String, dynamic> toJson() => {
    'date': date.toIso8601String(),
    'score': score,
    'total': total,
    'durationSeconds': duration.inSeconds,
    'wrongQuestionIds': wrongQuestionIds,
  };
}

/// Aggregated user progress state.
@immutable
class ProgressState {
  const ProgressState({
    this.stats = const {},
    this.examHistory = const [],
    this.activityDays = const [],
  });

  /// Formats [date] as the `yyyy-MM-dd` key stored in [activityDays].
  static String dayKey(DateTime date) {
    String two(int v) => v.toString().padLeft(2, '0');
    return '${date.year}-${two(date.month)}-${two(date.day)}';
  }

  /// Per-question statistics keyed by question ID.
  final Map<int, QuestionStat> stats;

  /// Completed mock exams, most recent first.
  final List<ExamResult> examHistory;

  /// Days (`yyyy-MM-dd`, ascending) on which at least one answer was recorded.
  final List<String> activityDays;

  /// Number of consecutive active days ending [today] (or yesterday, so the
  /// streak is not lost before the user had a chance to practice today).
  int currentStreak(DateTime today) {
    if (activityDays.isEmpty) return 0;
    final days = activityDays.toSet();
    var cursor = DateTime(today.year, today.month, today.day);
    if (!days.contains(dayKey(cursor))) {
      cursor = cursor.subtract(const Duration(days: 1));
      if (!days.contains(dayKey(cursor))) return 0;
    }
    var streak = 0;
    while (days.contains(dayKey(cursor))) {
      streak++;
      cursor = DateTime(cursor.year, cursor.month, cursor.day - 1);
    }
    return streak;
  }

  /// IDs of questions whose most recent answer was incorrect.
  List<int> get wrongQuestionIds => List<int>.unmodifiable([
    for (final entry in stats.values)
      if (!entry.lastCorrect) entry.questionId,
  ]);

  int get totalAnswered => stats.values.fold(0, (sum, s) => sum + s.seenCount);

  int get totalCorrect =>
      stats.values.fold(0, (sum, s) => sum + s.correctCount);

  double get accuracy =>
      totalAnswered == 0 ? 0.0 : totalCorrect / totalAnswered;
}
