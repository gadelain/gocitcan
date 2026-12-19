import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:package_info_plus/package_info_plus.dart';

import '../settings/settings_provider.dart';
import 'question_report.dart';

/// Relay endpoint (Cloudflare Worker, see `feedback_worker/`).
///
/// Can be overridden at build time with
/// `--dart-define=REPORT_ENDPOINT=https://…/report`. An empty value keeps
/// reports queued on the device.
const String kReportEndpoint = String.fromEnvironment(
  'REPORT_ENDPOINT',
  defaultValue: 'https://gocitcan-feedback.northpush.ca/report',
);

final reportHttpClientProvider = Provider<http.Client>((ref) {
  final client = http.Client();
  ref.onDispose(client.close);
  return client;
});

final reportEndpointProvider = Provider<Uri?>(
  (ref) => kReportEndpoint.isEmpty ? null : Uri.parse(kReportEndpoint),
);

/// App version shown in reports (e.g. `1.1.0+2`).
final appVersionProvider = FutureProvider<String?>((ref) async {
  try {
    final info = await PackageInfo.fromPlatform();
    return '${info.version}+${info.buildNumber}';
  } catch (_) {
    return null;
  }
});

/// Outcome of [ReportService.submit].
enum ReportDelivery { sent, queued }

/// Ids of the questions already reported from this device.
final reportedQuestionIdsProvider = NotifierProvider<ReportService, Set<int>>(
  ReportService.new,
);

/// Stores question reports in a local queue and delivers them to the relay.
///
/// Reports survive restarts and network loss: they leave the queue only once
/// the relay accepts them (2xx) or rejects them as invalid (4xx other than
/// 408/429). Network errors, 408, 429 and 5xx keep them for a later attempt.
class ReportService extends Notifier<Set<int>> {
  static const keyQueue = 'question_reports_queue_v1';
  static const keyReportedIds = 'question_reports_ids_v1';
  static const _timeout = Duration(seconds: 12);

  Future<int>? _flushing;

  @override
  Set<int> build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    return {
      for (final raw in prefs.getStringList(keyReportedIds) ?? const [])
        ?int.tryParse(raw),
    };
  }

  List<String> get _queue =>
      ref.read(sharedPreferencesProvider).getStringList(keyQueue) ?? const [];

  /// Number of reports waiting to be delivered.
  int get pendingCount => _queue.length;

  /// Queues [report], marks its question as reported and tries to send it.
  Future<ReportDelivery> submit(QuestionReport report) async {
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.setStringList(keyQueue, [
      ..._queue,
      jsonEncode(report.toJson()),
    ]);
    final ids = {...state, report.questionId};
    await prefs.setStringList(keyReportedIds, [for (final id in ids) '$id']);
    state = ids;

    // A flush already running (e.g. at startup) does not include this report.
    final wasFlushing = _flushing != null;
    await flush();
    if (wasFlushing) await flush();
    final stillQueued = _queue.any(
      (raw) => raw.contains('"reportId":"${report.reportId}"'),
    );
    return stillQueued ? ReportDelivery.queued : ReportDelivery.sent;
  }

  /// Sends every queued report; returns how many are still pending.
  Future<int> flush() => _flushing ??= _flush().whenComplete(() {
    _flushing = null;
  });

  Future<int> _flush() async {
    final endpoint = ref.read(reportEndpointProvider);
    final prefs = ref.read(sharedPreferencesProvider);
    if (endpoint == null || _queue.isEmpty) return _queue.length;

    final client = ref.read(reportHttpClientProvider);
    final batch = _queue;
    final remaining = <String>[];
    var stop = false;
    for (final raw in batch) {
      if (stop) {
        remaining.add(raw);
        continue;
      }
      try {
        final response = await client
            .post(
              endpoint,
              headers: const {'Content-Type': 'application/json'},
              body: raw,
            )
            .timeout(_timeout);
        final code = response.statusCode;
        if (code == 408 || code == 429 || code >= 500) {
          remaining.add(raw);
          // Rate-limited or relay down: try the rest later.
          stop = true;
        }
      } catch (e) {
        debugPrint('Report delivery failed: $e');
        remaining.add(raw);
        stop = true;
      }
    }
    // Keep reports queued while this flush was running.
    final addedMeanwhile = (prefs.getStringList(keyQueue) ?? const <String>[])
        .where((raw) => !batch.contains(raw));
    await prefs.setStringList(keyQueue, [...remaining, ...addedMeanwhile]);
    return remaining.length;
  }
}
