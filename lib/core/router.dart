import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/exam/exam_result_screen.dart';
import '../features/exam/exam_screen.dart';
import '../features/home/home_screen.dart';
import '../features/practice/practice_beaver.dart';
import '../features/practice/practice_quiz_screen.dart';
import '../features/practice/practice_screen.dart';
import '../features/settings/settings_screen.dart';
import '../features/stats/review_screen.dart';
import '../features/stats/stats_screen.dart';

final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/',
    routes: [
      GoRoute(path: '/', builder: (context, state) => const HomeScreen()),
      GoRoute(
        path: '/practice',
        builder: (context, state) => const PracticeScreen(),
        routes: [
          GoRoute(
            path: 'quiz',
            builder: (context, state) =>
                const PracticeQuizScreen(mascotBuilder: buildPracticeBeaver),
          ),
        ],
      ),
      GoRoute(
        path: '/exam',
        builder: (context, state) => const ExamScreen(),
        routes: [
          GoRoute(
            path: 'result',
            builder: (context, state) => const ExamResultScreen(),
          ),
        ],
      ),
      GoRoute(path: '/stats', builder: (context, state) => const StatsScreen()),
      GoRoute(
        path: '/review',
        builder: (context, state) => const ReviewScreen(),
      ),
      GoRoute(
        path: '/settings',
        builder: (context, state) => const SettingsScreen(),
      ),
    ],
  );
});
