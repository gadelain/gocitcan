import 'package:gocitcan/core/progress/progress_models.dart';
import 'package:gocitcan/core/progress/progress_provider.dart';
import 'package:gocitcan/core/settings/settings_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test(
    'ProgressNotifier records answers, exams, persists, and resets',
    () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();

      final container = ProviderContainer(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      );
      addTearDown(container.dispose);

      final notifier = container.read(progressProvider.notifier);

      await notifier.recordAnswer(10, false);
      await notifier.recordAnswer(10, true);
      await notifier.recordAnswer(20, false);

      final state = container.read(progressProvider);
      expect(state.stats[10]?.seenCount, 2);
      expect(state.stats[10]?.correctCount, 1);
      expect(state.stats[10]?.lastCorrect, isTrue);
      expect(state.wrongQuestionIds, [20]);

      final exam = ExamResult(
        date: DateTime.utc(2026, 12, 17, 20, 0),
        score: 16,
        total: 20,
        duration: const Duration(minutes: 12),
        wrongQuestionIds: const [20, 30, 40, 50],
      );
      expect(exam.passed, isTrue);
      await notifier.recordExam(exam);

      // Reload from the same SharedPreferences in a new container.
      final reloadedContainer = ProviderContainer(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      );
      addTearDown(reloadedContainer.dispose);

      final reloaded = reloadedContainer.read(progressProvider);
      expect(reloaded.stats[10]?.seenCount, 2);
      expect(reloaded.wrongQuestionIds, [20]);
      expect(reloaded.examHistory.length, 1);
      expect(reloaded.examHistory.first.score, 16);
      expect(reloaded.examHistory.first.duration, const Duration(minutes: 12));

      await reloadedContainer.read(progressProvider.notifier).reset();
      final afterReset = reloadedContainer.read(progressProvider);
      expect(afterReset.stats, isEmpty);
      expect(afterReset.examHistory, isEmpty);
      expect(afterReset.wrongQuestionIds, isEmpty);
    },
  );

  test(
    'currentStreak counts consecutive active days ending today or yesterday',
    () {
      const state = ProgressState(
        activityDays: ['2026-12-10', '2026-12-14', '2026-12-15', '2026-12-16'],
      );
      expect(state.currentStreak(DateTime(2026, 12, 16)), 3);
      // Not practised yet today: yesterday's streak still counts.
      expect(state.currentStreak(DateTime(2026, 12, 17)), 3);
      // A full missed day breaks the streak.
      expect(state.currentStreak(DateTime(2026, 12, 18)), 0);
      expect(const ProgressState().currentStreak(DateTime(2026, 12, 16)), 0);
    },
  );

  test('recordAnswer logs the activity day once and reset clears it', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    var now = DateTime(2026, 12, 31, 23, 50);
    final container = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        progressClockProvider.overrideWithValue(() => now),
      ],
    );
    addTearDown(container.dispose);
    final notifier = container.read(progressProvider.notifier);

    await notifier.recordAnswer(1, true);
    await notifier.recordAnswer(2, false);
    now = DateTime(2027, 1, 1, 0, 10);
    await notifier.recordAnswer(3, true);

    final state = container.read(progressProvider);
    expect(state.activityDays, ['2026-12-31', '2027-01-01']);
    expect(state.currentStreak(now), 2);
    expect(prefs.getStringList('progress_activity_v1'), state.activityDays);

    await notifier.reset();
    expect(container.read(progressProvider).activityDays, isEmpty);
    expect(prefs.getStringList('progress_activity_v1'), isNull);
  });
}
