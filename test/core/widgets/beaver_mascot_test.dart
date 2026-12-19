import 'dart:async';

import 'package:gocitcan/app.dart';
import 'package:gocitcan/core/data/question_repository.dart';
import 'package:gocitcan/core/progress/progress_provider.dart';
import 'package:gocitcan/core/settings/settings_provider.dart';
import 'package:gocitcan/core/widgets/beaver_mascot.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rive/rive.dart' as rive;
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('BeaverController', () {
    test('clamps streak and notifies listeners only on changes', () {
      final controller = BeaverController(initialStreak: -3);
      expect(controller.streak, 0);

      var notifications = 0;
      controller.addListener(() => notifications++);

      controller.setStreak(0);
      expect(notifications, 0);

      controller.setStreak(5);
      expect(controller.streak, 5);
      expect(notifications, 1);

      controller.setStreak(5);
      expect(notifications, 1);

      controller.setStreak(-1);
      expect(controller.streak, 0);
      expect(notifications, 2);

      controller.dispose();
    });

    test('dispatches all beaver action methods', () {
      final controller = BeaverController();
      final actions = <BeaverAction?>[];
      controller.addListener(() => actions.add(controller.lastAction));

      controller.jump();
      controller.point();
      controller.think();
      controller.wait();
      controller.win();
      controller.dab();

      expect(actions, const [
        BeaverAction.jump,
        BeaverAction.point,
        BeaverAction.think,
        BeaverAction.wait,
        BeaverAction.win,
        BeaverAction.dab,
      ]);

      controller.dispose();
    });
  });

  group('BeaverMascot', () {
    testWidgets('mounts without crashing and settles cleanly', (tester) async {
      final controller = BeaverController(initialStreak: 4);
      addTearDown(controller.dispose);

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: BeaverMascot(
                controller: controller,
                size: 110,
                semanticLabel: 'Mascotte castor',
              ),
            ),
          ),
        ),
      );

      // Reserves exact size immediately before async load completes.
      expect(tester.getSize(find.byType(BeaverMascot)), const Size(110, 110));

      controller.jump();
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
    });

    testWidgets(
      'reserves size while loading and collapses cleanly on failure',
      (tester) async {
        final completer = Completer<rive.File?>();

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: Center(
                child: BeaverMascot(
                  size: 96,
                  fileLoaderOverride: () => completer.future,
                ),
              ),
            ),
          ),
        );

        // While loading, exact dimensions are reserved (no layout jump).
        expect(tester.getSize(find.byType(BeaverMascot)), const Size(96, 96));

        // Simulate native runtime unavailable / decode failure.
        completer.complete(null);
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(tester.getSize(find.byType(BeaverMascot)), Size.zero);
      },
    );

    testWidgets('handles loader exceptions without crashing', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: BeaverMascot(
                size: 80,
                fileLoaderOverride: () async =>
                    throw StateError('Rive native runtime unavailable'),
              ),
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(tester.getSize(find.byType(BeaverMascot)), Size.zero);
    });

    testWidgets('respects disableAnimations and exposes semantics label', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();

      await tester.pumpWidget(
        MaterialApp(
          home: MediaQuery(
            data: const MediaQueryData(disableAnimations: true),
            child: Scaffold(
              body: Center(
                child: BeaverMascot(
                  size: 100,
                  semanticLabel: 'Beaver mascot',
                  fileLoaderOverride: () => Completer<rive.File?>().future,
                ),
              ),
            ),
          ),
        ),
      );

      expect(find.bySemanticsLabel('Beaver mascot'), findsOneWidget);
      expect(tester.takeException(), isNull);
      handle.dispose();
    });

    testWidgets('HomeScreen displays beaver mascot with localized streak', (
      tester,
    ) async {
      final today = DateTime(2026, 12, 17);
      SharedPreferences.setMockInitialValues({
        'settings_onboarding_completed': true,
        'progress_activity_v1': ['2026-12-15', '2026-12-16', '2026-12-17'],
      });
      final prefs = await SharedPreferences.getInstance();
      final repo = QuestionRepository.fromQuestions(const []);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
            questionRepositoryProvider.overrideWith((ref) async => repo),
            progressClockProvider.overrideWithValue(() => today),
          ],
          child: const CitizenshipApp(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('home_beaver_streak')), findsOneWidget);
      expect(find.byType(BeaverMascot), findsOneWidget);
      expect(find.text('3 jours de suite'), findsOneWidget);

      final mascot = tester.widget<BeaverMascot>(find.byType(BeaverMascot));
      expect(mascot.controller?.streak, 3);
      expect(mascot.controller?.lastAction, BeaverAction.jump);
      expect(mascot.interactive, isFalse);
    });
  });
}
