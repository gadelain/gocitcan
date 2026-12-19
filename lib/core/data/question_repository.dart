import 'dart:convert';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/question.dart';
import '../settings/settings_provider.dart';

const String kQuestionsAssetPath = 'data/questions_merged.json';

List<Question> _parseQuestionsJson(String rawJson) {
  final decoded = jsonDecode(rawJson) as List<dynamic>;
  return List<Question>.unmodifiable([
    for (final item in decoded) Question.fromJson(item as Map<String, dynamic>),
  ]);
}

/// Loads and queries the local citizenship question bank.
class QuestionRepository {
  QuestionRepository._(List<Question> questions)
    : all = List<Question>.unmodifiable(questions),
      _byId = {for (final q in questions) q.id: q};

  /// Constructs a repository directly from an in-memory list (useful for tests).
  factory QuestionRepository.fromQuestions(List<Question> questions) {
    return QuestionRepository._(questions);
  }

  /// Parses questions from a JSON string.
  factory QuestionRepository.fromJsonString(String rawJson) {
    return QuestionRepository._(_parseQuestionsJson(rawJson));
  }

  /// Loads and parses [kQuestionsAssetPath] once using [compute].
  static Future<QuestionRepository> load([AssetBundle? bundle]) async {
    final assetBundle = bundle ?? rootBundle;
    final rawJson = await assetBundle.loadString(kQuestionsAssetPath);
    final questions = await compute(_parseQuestionsJson, rawJson);
    return QuestionRepository._(questions);
  }

  /// All questions in the bank.
  final List<Question> all;
  final Map<int, Question> _byId;

  /// Returns the eligible question pool for [province] and [includeMunicipal].
  ///
  /// Rules:
  /// - `national` questions are always included.
  /// - `provincial` questions are included only if [province] is non-null and
  ///   matches `question.province`.
  /// - `municipal` questions are excluded unless [includeMunicipal] is `true`
  ///   (and if [province] is set, `question.province` matches or is null).
  List<Question> pool({
    required String? province,
    bool includeMunicipal = false,
  }) {
    return List<Question>.unmodifiable([
      for (final q in all)
        if (_isEligible(
          q,
          province: province,
          includeMunicipal: includeMunicipal,
        ))
          q,
    ]);
  }

  bool _isEligible(
    Question q, {
    required String? province,
    required bool includeMunicipal,
  }) {
    switch (q.scope) {
      case Scope.national:
        return true;
      case Scope.provincial:
        return province != null && q.province == province;
      case Scope.municipal:
        if (!includeMunicipal) return false;
        return q.province == null ||
            (province != null && q.province == province);
    }
  }

  /// Returns questions in [pool] matching [theme].
  List<Question> byTheme(
    String theme, {
    required String? province,
    bool includeMunicipal = false,
  }) {
    return List<Question>.unmodifiable([
      for (final q in pool(
        province: province,
        includeMunicipal: includeMunicipal,
      ))
        if (q.theme == theme) q,
    ]);
  }

  /// Returns questions matching [ids], preserving order and skipping unknown IDs.
  List<Question> byIds(Iterable<int> ids) {
    return List<Question>.unmodifiable([
      for (final id in ids)
        if (_byId.containsKey(id)) _byId[id]!,
    ]);
  }

  /// Looks up a single question by [id], or `null` if not found.
  Question? byId(int id) => _byId[id];

  /// Draws up to [n] distinct questions at random from [pool] and shuffles each
  /// question's option order with remapped `correctIndex`.
  List<PresentedQuestion> drawExam(
    List<Question> pool, {
    int n = 20,
    Random? random,
  }) {
    if (pool.isEmpty || n <= 0) return const [];
    final rng = random ?? Random();
    final copy = List<Question>.of(pool)..shuffle(rng);
    final count = min(n, copy.length);
    return List<PresentedQuestion>.unmodifiable([
      for (var i = 0; i < count; i++) PresentedQuestion.shuffled(copy[i], rng),
    ]);
  }
}

/// Loads the [QuestionRepository] once and caches it for the app lifetime.
final questionRepositoryProvider = FutureProvider<QuestionRepository>((ref) {
  return QuestionRepository.load();
});

/// Reactive question pool filtered by the user's current province and
/// municipal-question setting.
final questionPoolProvider = Provider<AsyncValue<List<Question>>>((ref) {
  final repoAsync = ref.watch(questionRepositoryProvider);
  final settings = ref.watch(settingsProvider);
  return repoAsync.whenData(
    (repo) => repo.pool(
      province: settings.province,
      includeMunicipal: settings.includeMunicipal,
    ),
  );
});
