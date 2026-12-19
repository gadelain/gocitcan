import 'package:gocitcan/app.dart';
import 'package:gocitcan/core/data/question_repository.dart';
import 'package:gocitcan/core/settings/settings_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('CitizenshipApp renders home screen', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          questionRepositoryProvider.overrideWith(
            (ref) async => QuestionRepository.fromQuestions(const []),
          ),
        ],
        child: const CitizenshipApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Bienvenue !'), findsOneWidget);
    expect(find.text('Pratique par thème'), findsOneWidget);
    expect(find.text('Examen blanc'), findsOneWidget);
  });
}
