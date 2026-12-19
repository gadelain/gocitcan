import 'dart:math';

import 'package:gocitcan/core/data/question_repository.dart';
import 'package:gocitcan/core/models/question.dart';
import 'package:gocitcan/core/progress/progress_provider.dart';
import 'package:gocitcan/core/settings/settings_provider.dart';
import 'package:gocitcan/features/exam/exam_controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

List<Question> _buildSampleQuestions(int count) {
  return [
    for (var i = 1; i <= count; i++)
      Question(
        id: i,
        type: QuestionType.multipleChoice,
        theme: 'histoire',
        province: null,
        scope: Scope.national,
        questionFr: 'Question FR $i ?',
        questionEn: 'Question EN $i?',
        optionsFr: ['Option A $i', 'Option B $i', 'Option C $i', 'Option D $i'],
        optionsEn: ['Option A $i', 'Option B $i', 'Option C $i', 'Option D $i'],
        correctIndex: 0,
        explanationFr: 'Explication FR $i',
        explanationEn: 'Explanation EN $i',
        timeSensitive: false,
      ),
  ];
}

Future<ProviderContainer> _createContainer({
  required List<Question> questions,
  required DateTime Function() clock,
  int seed = 42,
}) async {
  SharedPreferences.setMockInitialValues({});
  final prefs = await SharedPreferences.getInstance();
  final repo = QuestionRepository.fromQuestions(questions);

  final container = ProviderContainer(
    overrides: [
      sharedPreferencesProvider.overrideWithValue(prefs),
      questionRepositoryProvider.overrideWith((ref) async => repo),
      examClockProvider.overrideWithValue(clock),
      examRandomProvider.overrideWithValue(Random(seed)),
    ],
  );
  // Ensure repository FutureProvider resolves so questionPoolProvider has data.
  await container.read(questionRepositoryProvider.future);
  return container;
}

void main() {
  group('formatExamDuration', () {
    test(
      'formats minutes and seconds with zero padding and clamps negatives',
      () {
        expect(formatExamDuration(const Duration(minutes: 45)), '45:00');
        expect(
          formatExamDuration(const Duration(minutes: 4, seconds: 5)),
          '04:05',
        );
        expect(formatExamDuration(Duration.zero), '00:00');
        expect(formatExamDuration(const Duration(seconds: -10)), '00:00');
      },
    );
  });

  group('ExamController', () {
    test(
      'draws 20 questions, supports navigation, answers, and flagging',
      () async {
        var now = DateTime(2026, 1, 1, 10, 0, 0);
        final container = await _createContainer(
          questions: _buildSampleQuestions(25),
          clock: () => now,
        );
        addTearDown(container.dispose);

        final controller = container.read(examControllerProvider.notifier);
        final started = controller.startExam(startTimer: false);
        expect(started, isTrue);

        var state = container.read(examControllerProvider);
        expect(state.phase, ExamPhase.inProgress);
        expect(state.totalQuestions, 20);
        expect(state.currentIndex, 0);
        expect(state.remaining, const Duration(minutes: 45));
        expect(state.unansweredCount, 20);

        // Select answer & flag question 0
        controller.selectAnswer(1);
        controller.toggleFlag();
        state = container.read(examControllerProvider);
        expect(state.answers[0], 1);
        expect(state.answeredCount, 1);
        expect(state.unansweredCount, 19);
        expect(state.isCurrentFlagged, isTrue);

        // Navigation
        controller.nextQuestion();
        expect(container.read(examControllerProvider).currentIndex, 1);
        controller.previousQuestion();
        expect(container.read(examControllerProvider).currentIndex, 0);
        controller.goToQuestion(19);
        expect(container.read(examControllerProvider).currentIndex, 19);
        // Out of bounds ignored
        controller.nextQuestion();
        expect(container.read(examControllerProvider).currentIndex, 19);

        // Unflag question 0 explicitly
        controller.toggleFlag(0);
        expect(container.read(examControllerProvider).flagged, isEmpty);
      },
    );

    test(
      'passes at 15/20 and records exam and all 20 answers in progressProvider',
      () async {
        var now = DateTime(2026, 1, 1, 10, 0, 0);
        final container = await _createContainer(
          questions: _buildSampleQuestions(25),
          clock: () => now,
        );
        addTearDown(container.dispose);

        final controller = container.read(examControllerProvider.notifier);
        controller.startExam(startTimer: false);
        final questions = container.read(examControllerProvider).questions;

        // Answer 15 correctly and 5 incorrectly
        for (var i = 0; i < 20; i++) {
          controller.goToQuestion(i);
          final correctIdx = questions[i].correctIndex;
          if (i < 15) {
            controller.selectAnswer(correctIdx);
          } else {
            controller.selectAnswer((correctIdx + 1) % 4);
          }
        }

        now = now.add(const Duration(minutes: 12, seconds: 30));
        final result = await controller.finishExam();

        expect(result, isNotNull);
        expect(result!.score, 15);
        expect(result.total, 20);
        expect(result.passed, isTrue);
        expect(result.duration, const Duration(minutes: 12, seconds: 30));
        expect(result.wrongQuestionIds.length, 5);

        final progress = container.read(progressProvider);
        expect(progress.examHistory.length, 1);
        expect(progress.examHistory.first.score, 15);
        expect(progress.stats.length, 20);
        expect(progress.totalAnswered, 20);
        expect(progress.totalCorrect, 15);
      },
    );

    test('fails at 14/20 (below 75% threshold)', () async {
      var now = DateTime(2026, 1, 1, 10, 0, 0);
      final container = await _createContainer(
        questions: _buildSampleQuestions(25),
        clock: () => now,
      );
      addTearDown(container.dispose);

      final controller = container.read(examControllerProvider.notifier);
      controller.startExam(startTimer: false);
      final questions = container.read(examControllerProvider).questions;

      // Answer 14 correctly, leave 6 unanswered
      for (var i = 0; i < 14; i++) {
        controller.goToQuestion(i);
        controller.selectAnswer(questions[i].correctIndex);
      }

      final result = await controller.finishExam();
      expect(result, isNotNull);
      expect(result!.score, 14);
      expect(result.total, 20);
      expect(result.passed, isFalse);
      expect(result.wrongQuestionIds.length, 6);
    });

    test('wall-clock countdown stays accurate across background jumps and auto-finishes at 0:00', () async {
      var now = DateTime(2026, 1, 1, 10, 0, 0);
      final container = await _createContainer(
        questions: _buildSampleQuestions(25),
        clock: () => now,
      );
      addTearDown(container.dispose);

      final controller = container.read(examControllerProvider.notifier);
      controller.startExam(startTimer: false);

      // Jump 10 minutes (simulates app backgrounded without ticks)
      now = now.add(const Duration(minutes: 10));
      controller.syncClock();
      var state = container.read(examControllerProvider);
      expect(state.remaining, const Duration(minutes: 35));
      expect(state.isLowTime, isFalse);

      // Jump to 39m59s elapsed -> 5m01s remaining (not yet low time)
      now = DateTime(2026, 1, 1, 10, 39, 59);
      controller.syncClock();
      state = container.read(examControllerProvider);
      expect(state.remaining, const Duration(minutes: 5, seconds: 1));
      expect(state.isLowTime, isFalse);

      // Jump to 40m00s elapsed -> 5m00s remaining (low time warning active)
      now = DateTime(2026, 1, 1, 10, 40, 0);
      controller.syncClock();
      state = container.read(examControllerProvider);
      expect(state.remaining, const Duration(minutes: 5));
      expect(state.isLowTime, isTrue);

      // Jump past 45m00s -> auto-finishes exam
      now = DateTime(2026, 1, 1, 10, 46, 0);
      controller.syncClock();
      state = container.read(examControllerProvider);
      expect(state.phase, ExamPhase.finished);
      expect(state.timedOut, isTrue);
      expect(state.remaining, Duration.zero);
      expect(state.result, isNotNull);
      expect(state.result!.duration, const Duration(minutes: 45));

      // Allow async progress persistence to complete
      await Future<void>.delayed(Duration.zero);
      final progress = container.read(progressProvider);
      expect(progress.examHistory.length, 1);
      expect(progress.stats.length, 20);
    });

    test('reset returns controller to intro phase', () async {
      var now = DateTime(2026, 1, 1, 10, 0, 0);
      final container = await _createContainer(
        questions: _buildSampleQuestions(25),
        clock: () => now,
      );
      addTearDown(container.dispose);

      final controller = container.read(examControllerProvider.notifier);
      controller.startExam(startTimer: false);
      expect(
        container.read(examControllerProvider).phase,
        ExamPhase.inProgress,
      );

      controller.reset();
      final state = container.read(examControllerProvider);
      expect(state.phase, ExamPhase.intro);
      expect(state.questions, isEmpty);
      expect(state.result, isNull);
    });
  });
}
