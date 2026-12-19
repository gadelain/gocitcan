import 'dart:convert';

import 'package:gocitcan/core/models/question.dart';
import 'package:gocitcan/core/reports/question_report.dart';
import 'package:gocitcan/core/reports/report_service.dart';
import 'package:gocitcan/core/reports/report_sheet.dart';
import 'package:gocitcan/core/settings/settings_provider.dart';
import 'package:gocitcan/l10n/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

final _endpoint = Uri.parse('https://relay.test/report');

const _question = Question(
  id: 42,
  type: QuestionType.multipleChoice,
  theme: 'histoire',
  province: null,
  scope: Scope.national,
  questionFr: 'En quelle année ?',
  questionEn: 'What year?',
  optionsFr: ['1867', '1876', '1901'],
  optionsEn: ['1867', '1876', '1901'],
  correctIndex: 0,
  explanationFr: null,
  explanationEn: null,
  timeSensitive: false,
);

QuestionReport _report(String id, {int questionId = 42}) => QuestionReport(
  reportId: id,
  questionId: questionId,
  category: ReportCategory.wrongAnswer,
  language: 'fr',
);

Future<(ProviderContainer, SharedPreferences)> _container(
  http.Client client, {
  Uri? endpoint,
  bool withEndpoint = true,
}) async {
  SharedPreferences.setMockInitialValues({});
  final prefs = await SharedPreferences.getInstance();
  final container = ProviderContainer(
    overrides: [
      sharedPreferencesProvider.overrideWithValue(prefs),
      reportHttpClientProvider.overrideWithValue(client),
      reportEndpointProvider.overrideWithValue(
        withEndpoint ? (endpoint ?? _endpoint) : null,
      ),
      appVersionProvider.overrideWith((ref) async => '1.1.0+2'),
    ],
  );
  addTearDown(container.dispose);
  return (container, prefs);
}

void main() {
  group('ReportService', () {
    test('sends the report and empties the queue on success', () async {
      final bodies = <Map<String, dynamic>>[];
      final client = MockClient((request) async {
        expect(request.url, _endpoint);
        expect(request.headers['content-type'], startsWith('application/json'));
        bodies.add(jsonDecode(request.body) as Map<String, dynamic>);
        return http.Response('{"ok":true}', 201);
      });
      final (container, prefs) = await _container(client);
      final service = container.read(reportedQuestionIdsProvider.notifier);

      final delivery = await service.submit(_report('report-0001'));

      expect(delivery, ReportDelivery.sent);
      expect(bodies.single['questionId'], 42);
      expect(bodies.single['category'], 'wrong_answer');
      expect(prefs.getStringList(ReportService.keyQueue), isEmpty);
      expect(container.read(reportedQuestionIdsProvider), {42});
      expect(prefs.getStringList(ReportService.keyReportedIds), ['42']);
    });

    test('keeps the report queued on network errors and 5xx', () async {
      var status = 0;
      final client = MockClient((request) async {
        if (status == 0) throw const SocketLikeException();
        return http.Response('', status);
      });
      final (container, prefs) = await _container(client);
      final service = container.read(reportedQuestionIdsProvider.notifier);

      expect(
        await service.submit(_report('report-0001')),
        ReportDelivery.queued,
      );
      status = 503;
      expect(await service.flush(), 1);
      status = 201;
      expect(await service.flush(), 0);
      expect(prefs.getStringList(ReportService.keyQueue), isEmpty);
    });

    test('drops a report the relay rejects as invalid (400)', () async {
      final client = MockClient((_) async => http.Response('', 400));
      final (container, prefs) = await _container(client);
      final service = container.read(reportedQuestionIdsProvider.notifier);

      await service.submit(_report('report-0001'));
      expect(prefs.getStringList(ReportService.keyQueue), isEmpty);
    });

    test('stops at 429 and keeps the rest for later', () async {
      var calls = 0;
      final client = MockClient((_) async {
        calls++;
        return http.Response('', 429);
      });
      final (container, prefs) = await _container(client);
      await prefs.setStringList(ReportService.keyQueue, [
        jsonEncode(_report('report-0001').toJson()),
        jsonEncode(_report('report-0002', questionId: 7).toJson()),
      ]);
      final service = container.read(reportedQuestionIdsProvider.notifier);

      expect(await service.flush(), 2);
      expect(calls, 1);
    });

    test('queues without sending when no endpoint is configured', () async {
      var calls = 0;
      final client = MockClient((_) async {
        calls++;
        return http.Response('', 201);
      });
      final (container, prefs) = await _container(client, withEndpoint: false);
      final service = container.read(reportedQuestionIdsProvider.notifier);

      expect(
        await service.submit(_report('report-0001')),
        ReportDelivery.queued,
      );
      expect(calls, 0);
      expect(prefs.getStringList(ReportService.keyQueue), hasLength(1));
    });
  });

  test('QuestionReport round-trips through JSON', () {
    final report = QuestionReport(
      reportId: QuestionReport.newReportId(),
      questionId: 3,
      category: ReportCategory.outdated,
      language: 'en',
      comment: 'Old',
      platform: 'android',
    );
    final parsed = QuestionReport.fromJson(
      jsonDecode(jsonEncode(report.toJson())) as Map<String, dynamic>,
    )!;
    expect(parsed.reportId, report.reportId);
    expect(parsed.category, ReportCategory.outdated);
    expect(parsed.comment, 'Old');
    expect(report.reportId, matches(RegExp(r'^[A-Za-z0-9]{20}$')));
  });

  testWidgets('flag button opens the sheet and sends the report', (
    tester,
  ) async {
    Map<String, dynamic>? sent;
    final client = MockClient((request) async {
      sent = jsonDecode(request.body) as Map<String, dynamic>;
      return http.Response('{"ok":true}', 201);
    });
    final (container, _) = await tester.runAsync(
      () => _container(client),
    ) as (ProviderContainer, SharedPreferences);
    final presented = PresentedQuestion.unshuffled(_question);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          locale: const Locale('fr'),
          localizationsDelegates: const [
            AppLocalizations.delegate,
            ...GlobalMaterialLocalizations.delegates,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: Center(
              child: QuestionReportButton(
                question: presented,
                languageCode: 'fr',
                selectedIndex: 1,
              ),
            ),
          ),
        ),
      ),
    );

    expect(find.byIcon(Icons.outlined_flag_rounded), findsOneWidget);
    await tester.tap(find.byKey(const Key('report_button_42')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('report_sheet_title')), findsOneWidget);
    expect(find.text('Question n° 42'), findsOneWidget);

    // Send is disabled until a category is chosen.
    final send = find.byKey(const Key('report_send_button'));
    expect(tester.widget<ButtonStyleButton>(send).onPressed, isNull);

    await tester.tap(find.byKey(const Key('report_category_wrong_answer')));
    await tester.enterText(
      find.byKey(const Key('report_comment_field')),
      'La réponse est 1867.',
    );
    await tester.pumpAndSettle();
    await tester.runAsync(() async {
      await tester.tap(send);
      await Future<void>.delayed(const Duration(milliseconds: 50));
    });
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('report_sheet_title')), findsNothing);
    expect(
      find.text('Merci ! Votre signalement a été envoyé.'),
      findsOneWidget,
    );
    expect(find.byIcon(Icons.flag_rounded), findsOneWidget);
    expect(sent, isNotNull);
    expect(sent!['questionId'], 42);
    expect(sent!['comment'], 'La réponse est 1867.');
    expect(sent!['selectedAnswer'], '1876');
    expect(sent!['correctAnswer'], '1867');
    expect(sent!['questionText'], 'En quelle année ?');
    expect(sent!['appVersion'], '1.1.0+2');
  });
}

class SocketLikeException implements Exception {
  const SocketLikeException();
}
