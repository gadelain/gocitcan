import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/data/question_repository.dart';
import '../../core/models/question.dart';
import '../../core/progress/progress_models.dart';
import '../../core/progress/progress_provider.dart';

/// Official Canadian citizenship mock exam constants.
const int kExamQuestionCount = 20;
const Duration kExamDuration = Duration(minutes: 45);
const Duration kExamLowTimeThreshold = Duration(minutes: 5);
const int kExamPassScore = 15;

/// Clock signature injected for deterministic time-based testing.
typedef ExamClock = DateTime Function();

/// Provides the current timestamp. Override in tests to simulate time passing.
final examClockProvider = Provider<ExamClock>((ref) => DateTime.now);

/// Optional [Random] instance for deterministic question drawing in tests.
final examRandomProvider = Provider<Random?>((ref) => null);

/// Formats [duration] as `mm:ss`, clamping negative values to `00:00`.
String formatExamDuration(Duration duration) {
  final clamped = duration.isNegative ? Duration.zero : duration;
  final totalSeconds = clamped.inSeconds;
  final minutes = totalSeconds ~/ 60;
  final seconds = totalSeconds % 60;
  final mm = minutes.toString().padLeft(2, '0');
  final ss = seconds.toString().padLeft(2, '0');
  return '$mm:$ss';
}

/// Lifecycle phase of a mock exam session.
enum ExamPhase { intro, inProgress, finished }

/// Immutable state for the timed mock exam flow.
@immutable
class ExamState {
  const ExamState({
    this.phase = ExamPhase.intro,
    this.questions = const [],
    this.currentIndex = 0,
    this.answers = const {},
    this.flagged = const {},
    this.startedAt,
    this.finishedAt,
    this.duration = kExamDuration,
    this.remaining = kExamDuration,
    this.result,
    this.timedOut = false,
  });

  final ExamPhase phase;
  final List<PresentedQuestion> questions;
  final int currentIndex;

  /// Map of question index (0..N-1) -> selected displayed option index.
  final Map<int, int> answers;

  /// Set of question indices flagged for review before finishing.
  final Set<int> flagged;

  final DateTime? startedAt;
  final DateTime? finishedAt;
  final Duration duration;
  final Duration remaining;
  final ExamResult? result;
  final bool timedOut;

  int get totalQuestions => questions.length;
  int get answeredCount => answers.length;
  int get unansweredCount => questions.length - answers.length;

  PresentedQuestion? get currentQuestion =>
      (currentIndex >= 0 && currentIndex < questions.length)
      ? questions[currentIndex]
      : null;

  int? get selectedAnswerForCurrent => answers[currentIndex];
  bool get isCurrentFlagged => flagged.contains(currentIndex);

  bool get isLowTime =>
      phase == ExamPhase.inProgress && remaining <= kExamLowTimeThreshold;

  Duration get elapsed {
    if (result != null) return result!.duration;
    final used = duration - remaining;
    if (used.isNegative) return Duration.zero;
    if (used > duration) return duration;
    return used;
  }

  ExamState copyWith({
    ExamPhase? phase,
    List<PresentedQuestion>? questions,
    int? currentIndex,
    Map<int, int>? answers,
    Set<int>? flagged,
    DateTime? startedAt,
    DateTime? finishedAt,
    Duration? duration,
    Duration? remaining,
    ExamResult? result,
    bool? timedOut,
  }) {
    return ExamState(
      phase: phase ?? this.phase,
      questions: questions ?? this.questions,
      currentIndex: currentIndex ?? this.currentIndex,
      answers: answers ?? this.answers,
      flagged: flagged ?? this.flagged,
      startedAt: startedAt ?? this.startedAt,
      finishedAt: finishedAt ?? this.finishedAt,
      duration: duration ?? this.duration,
      remaining: remaining ?? this.remaining,
      result: result ?? this.result,
      timedOut: timedOut ?? this.timedOut,
    );
  }
}

/// Manages mock exam drawing, navigation, flagging, wall-clock countdown,
/// scoring, and persistence to [progressProvider].
class ExamController extends Notifier<ExamState> {
  Timer? _timer;

  @override
  ExamState build() {
    ref.onDispose(_cancelTimer);
    return const ExamState();
  }

  void _cancelTimer() {
    _timer?.cancel();
    _timer = null;
  }

  /// Starts a new mock exam drawn from the active question pool (or
  /// [poolOverride] if provided). Returns `false` if no questions are available.
  bool startExam({
    List<Question>? poolOverride,
    Duration duration = kExamDuration,
    int questionCount = kExamQuestionCount,
    bool startTimer = true,
  }) {
    final pool = poolOverride ?? ref.read(questionPoolProvider).valueOrNull;
    if (pool == null || pool.isEmpty) {
      return false;
    }

    final repo =
        ref.read(questionRepositoryProvider).valueOrNull ??
        QuestionRepository.fromQuestions(pool);
    final random = ref.read(examRandomProvider);
    final drawn = repo.drawExam(pool, n: questionCount, random: random);
    if (drawn.isEmpty) {
      return false;
    }

    _cancelTimer();
    final now = ref.read(examClockProvider)();
    state = ExamState(
      phase: ExamPhase.inProgress,
      questions: drawn,
      currentIndex: 0,
      answers: const {},
      flagged: const {},
      startedAt: now,
      duration: duration,
      remaining: duration,
    );

    if (startTimer) {
      _timer = Timer.periodic(const Duration(seconds: 1), (_) => syncClock());
    }
    return true;
  }

  /// Records or changes the selected option for the current question.
  void selectAnswer(int optionIndex) {
    if (state.phase != ExamPhase.inProgress) return;
    if (state.currentQuestion == null) return;
    final nextAnswers = Map<int, int>.of(state.answers)
      ..[state.currentIndex] = optionIndex;
    state = state.copyWith(answers: Map<int, int>.unmodifiable(nextAnswers));
  }

  /// Toggles the review flag for [index] (defaults to [ExamState.currentIndex]).
  void toggleFlag([int? index]) {
    if (state.phase != ExamPhase.inProgress) return;
    final target = index ?? state.currentIndex;
    if (target < 0 || target >= state.questions.length) return;
    final nextFlagged = Set<int>.of(state.flagged);
    if (!nextFlagged.add(target)) {
      nextFlagged.remove(target);
    }
    state = state.copyWith(flagged: Set<int>.unmodifiable(nextFlagged));
  }

  /// Jumps directly to question [index].
  void goToQuestion(int index) {
    if (state.phase != ExamPhase.inProgress) return;
    if (index < 0 || index >= state.questions.length) return;
    if (index == state.currentIndex) return;
    state = state.copyWith(currentIndex: index);
  }

  /// Advances to the next question if not already at the last question.
  void nextQuestion() {
    if (state.currentIndex + 1 < state.questions.length) {
      goToQuestion(state.currentIndex + 1);
    }
  }

  /// Returns to the previous question if not already at the first question.
  void previousQuestion() {
    if (state.currentIndex > 0) {
      goToQuestion(state.currentIndex - 1);
    }
  }

  /// Recomputes remaining time from [ExamState.startedAt] and the injected
  /// clock, ensuring accuracy even if the app was backgrounded. Automatically
  /// finishes the exam when remaining time reaches zero.
  void syncClock() {
    if (state.phase != ExamPhase.inProgress || state.startedAt == null) return;
    final now = ref.read(examClockProvider)();
    var elapsed = now.difference(state.startedAt!);
    if (elapsed.isNegative) {
      elapsed = Duration.zero;
    }
    final remaining = state.duration - elapsed;
    if (remaining <= Duration.zero) {
      unawaited(finishExam(timedOut: true));
      return;
    }
    if (remaining.inSeconds != state.remaining.inSeconds) {
      state = state.copyWith(remaining: remaining);
    }
  }

  /// Finalizes the active exam, computes the score, records every question
  /// answer and the exam summary in [progressProvider], and transitions to
  /// [ExamPhase.finished].
  Future<ExamResult?> finishExam({bool timedOut = false}) async {
    if (state.phase != ExamPhase.inProgress) {
      return state.result;
    }

    _cancelTimer();
    final now = ref.read(examClockProvider)();
    Duration elapsed;
    if (timedOut) {
      elapsed = state.duration;
    } else if (state.startedAt != null) {
      elapsed = now.difference(state.startedAt!);
      if (elapsed.isNegative) {
        elapsed = Duration.zero;
      } else if (elapsed > state.duration) {
        elapsed = state.duration;
      }
    } else {
      elapsed = Duration.zero;
    }

    var score = 0;
    final wrongIds = <int>[];
    final outcomes = <({int questionId, bool correct})>[];

    for (var i = 0; i < state.questions.length; i++) {
      final presented = state.questions[i];
      final selected = state.answers[i];
      final isCorrect = selected != null && selected == presented.correctIndex;
      if (isCorrect) {
        score++;
      } else {
        wrongIds.add(presented.id);
      }
      outcomes.add((questionId: presented.id, correct: isCorrect));
    }

    final result = ExamResult(
      date: now,
      score: score,
      total: state.questions.length,
      duration: elapsed,
      wrongQuestionIds: List<int>.unmodifiable(wrongIds),
    );

    final remaining = timedOut ? Duration.zero : state.duration - elapsed;
    state = state.copyWith(
      phase: ExamPhase.finished,
      finishedAt: now,
      remaining: remaining.isNegative ? Duration.zero : remaining,
      result: result,
      timedOut: timedOut,
    );

    final progress = ref.read(progressProvider.notifier);
    for (final outcome in outcomes) {
      await progress.recordAnswer(outcome.questionId, outcome.correct);
    }
    await progress.recordExam(result);

    return result;
  }

  /// Cancels an active exam or clears a finished exam, returning to intro.
  void reset() {
    _cancelTimer();
    state = const ExamState();
  }
}

final examControllerProvider = NotifierProvider<ExamController, ExamState>(
  ExamController.new,
);
