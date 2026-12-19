import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../settings/settings_provider.dart';
import 'progress_models.dart';

/// Clock used to date practice activity (overridable in tests).
final progressClockProvider = Provider<DateTime Function()>(
  (ref) => DateTime.now,
);

class ProgressNotifier extends Notifier<ProgressState> {
  static const _keyStats = 'progress_stats_v1';
  static const _keyExams = 'progress_exams_v1';
  static const _keyActivity = 'progress_activity_v1';

  /// Keeps roughly a year of activity days, enough for any realistic streak.
  static const _maxActivityDays = 400;

  SharedPreferences get _prefs => ref.read(sharedPreferencesProvider);

  @override
  ProgressState build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    final stats = _loadStats(prefs);
    final exams = _loadExams(prefs);
    final activity = prefs.getStringList(_keyActivity) ?? const <String>[];
    return ProgressState(
      stats: stats,
      examHistory: exams,
      activityDays: List<String>.unmodifiable(activity),
    );
  }

  Map<int, QuestionStat> _loadStats(SharedPreferences prefs) {
    final raw = prefs.getString(_keyStats);
    if (raw == null || raw.isEmpty) return const {};
    final decoded = jsonDecode(raw) as Map<String, dynamic>;
    return Map<int, QuestionStat>.unmodifiable({
      for (final entry in decoded.entries)
        int.parse(entry.key): QuestionStat.fromJson(
          entry.value as Map<String, dynamic>,
        ),
    });
  }

  List<ExamResult> _loadExams(SharedPreferences prefs) {
    final raw = prefs.getString(_keyExams);
    if (raw == null || raw.isEmpty) return const [];
    final decoded = jsonDecode(raw) as List<dynamic>;
    return List<ExamResult>.unmodifiable([
      for (final item in decoded)
        ExamResult.fromJson(item as Map<String, dynamic>),
    ]);
  }

  Map<int, QuestionStat> get stats => state.stats;
  List<int> get wrongQuestionIds => state.wrongQuestionIds;
  List<ExamResult> get examHistory => state.examHistory;

  /// Records a single answered question and persists updated stats.
  Future<void> recordAnswer(int id, bool correct) async {
    final current = state.stats[id];
    final updated = QuestionStat(
      questionId: id,
      seenCount: (current?.seenCount ?? 0) + 1,
      correctCount: (current?.correctCount ?? 0) + (correct ? 1 : 0),
      lastCorrect: correct,
    );
    final nextStats = Map<int, QuestionStat>.of(state.stats)..[id] = updated;
    final today = ProgressState.dayKey(ref.read(progressClockProvider)());
    final activityChanged = !state.activityDays.contains(today);
    var nextActivity = state.activityDays;
    if (activityChanged) {
      final sorted = [...state.activityDays, today]..sort();
      final start = sorted.length > _maxActivityDays
          ? sorted.length - _maxActivityDays
          : 0;
      nextActivity = List<String>.unmodifiable(sorted.sublist(start));
    }
    state = ProgressState(
      stats: Map<int, QuestionStat>.unmodifiable(nextStats),
      examHistory: state.examHistory,
      activityDays: nextActivity,
    );
    await _persistStats(nextStats);
    if (activityChanged) {
      await _prefs.setStringList(_keyActivity, nextActivity);
    }
  }

  /// Records a completed mock exam (prepended so most recent is first).
  Future<void> recordExam(ExamResult result) async {
    final nextExams = List<ExamResult>.unmodifiable([
      result,
      ...state.examHistory,
    ]);
    state = ProgressState(
      stats: state.stats,
      examHistory: nextExams,
      activityDays: state.activityDays,
    );
    await _persistExams(nextExams);
  }

  /// Clears all saved question stats and exam history.
  Future<void> reset() async {
    state = const ProgressState();
    await _prefs.remove(_keyStats);
    await _prefs.remove(_keyExams);
    await _prefs.remove(_keyActivity);
  }

  Future<void> _persistStats(Map<int, QuestionStat> stats) async {
    final encoded = jsonEncode({
      for (final entry in stats.entries)
        entry.key.toString(): entry.value.toJson(),
    });
    await _prefs.setString(_keyStats, encoded);
  }

  Future<void> _persistExams(List<ExamResult> exams) async {
    final encoded = jsonEncode([for (final e in exams) e.toJson()]);
    await _prefs.setString(_keyExams, encoded);
  }
}

final progressProvider = NotifierProvider<ProgressNotifier, ProgressState>(
  ProgressNotifier.new,
);
