import 'dart:math';

import 'package:gocitcan/core/data/question_repository.dart';
import 'package:gocitcan/core/models/question.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late QuestionRepository repo;

  setUpAll(() async {
    repo = await QuestionRepository.load();
  });

  test('loads all 918 questions from data/questions_merged.json', () {
    expect(repo.all.length, 918);

    final first = repo.all.first;
    expect(first.id, 1);
    expect(first.text('fr'), isNotEmpty);
    expect(first.text('en'), isNotEmpty);
    expect(first.options('fr').length, 4);
    expect(first.options('en').length, 4);
    expect(first.explanation('fr'), isNotNull);
    expect(first.explanation('en'), isNotNull);
  });

  test('pool excludes provincial and municipal when province is null', () {
    final pool = repo.pool(province: null);

    expect(pool, isNotEmpty);
    expect(pool.every((q) => q.scope == Scope.national), isTrue);
    expect(pool.any((q) => q.scope == Scope.provincial), isFalse);
    expect(pool.any((q) => q.scope == Scope.municipal), isFalse);
  });

  test(
    'pool includes national and matching province only, excluding municipal',
    () {
      final pool = repo.pool(province: 'Quebec');

      expect(pool.any((q) => q.scope == Scope.national), isTrue);
      expect(
        pool.any((q) => q.scope == Scope.provincial && q.province == 'Quebec'),
        isTrue,
      );
      expect(
        pool.any((q) => q.scope == Scope.provincial && q.province != 'Quebec'),
        isFalse,
      );
      expect(pool.any((q) => q.scope == Scope.municipal), isFalse);
    },
  );

  test('pool includes municipal for matching province only when enabled', () {
    final pool = repo.pool(province: 'Ontario', includeMunicipal: true);

    expect(
      pool.any((q) => q.scope == Scope.municipal && q.province == 'Ontario'),
      isTrue,
    );
    expect(
      pool.any((q) => q.scope == Scope.municipal && q.province != 'Ontario'),
      isFalse,
    );
  });

  test('byTheme and byIds return expected subsets', () {
    final history = repo.byTheme('histoire', province: null);
    expect(history, isNotEmpty);
    expect(history.every((q) => q.theme == 'histoire'), isTrue);

    final byIds = repo.byIds([3, 1, 999999]);
    expect(byIds.map((q) => q.id).toList(), [3, 1]);
  });

  test('drawExam returns 20 distinct questions with remapped correctIndex', () {
    final pool = repo.pool(province: 'Quebec');
    final exam = repo.drawExam(pool, n: 20, random: Random(42));

    expect(exam.length, 20);
    expect(exam.map((q) => q.id).toSet().length, 20);

    for (final presented in exam) {
      final q = presented.question;
      final expectedFr = q.options('fr')[q.correctIndex];
      final expectedEn = q.options('en')[q.correctIndex];
      expect(presented.options('fr')[presented.correctIndex], expectedFr);
      expect(presented.options('en')[presented.correctIndex], expectedEn);
    }
  });
}
