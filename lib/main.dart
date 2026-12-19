import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'core/reports/report_service.dart';
import 'core/settings/settings_provider.dart';
import 'core/widgets/beaver_mascot.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  await BeaverMascot.ensureRiveInitialized();

  final container = ProviderContainer(
    overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
  );
  // Sends question reports left pending (e.g. made offline).
  unawaited(container.read(reportedQuestionIdsProvider.notifier).flush());

  runApp(
    UncontrolledProviderScope(
      container: container,
      child: const CitizenshipApp(),
    ),
  );
}
