import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:grr/api/session_api.dart';
import 'package:grr/constants/app_enums.dart';
import 'package:grr/generated/localization/app_localizations.dart';
import 'package:grr/model/session/inspection_progress.dart';
import 'package:grr/model/session/session_detail.dart';
import 'package:grr/model/session/session_requests.dart';
import 'package:grr/pages/sessions/inspection_run_page.dart';
import 'package:grr/store/sessions/inspection_run_store.dart';
import 'package:grr/theme/app_theme.dart';
import 'package:grr/utils/app_exception.dart';
import 'package:provider/provider.dart';

class _FakeSessionApi extends SessionApi {
  _FakeSessionApi() : super(Dio());

  InspectionProgress? startProgress;
  InspectionProgress? submitProgress;
  AppException? startError;
  AppException? submitError;

  final List<SubmitResultRequest> submissions = <SubmitResultRequest>[];

  @override
  Future<InspectionProgress> startRun(String sessionId) async {
    if (startError != null) {
      throw startError!;
    }
    return startProgress!;
  }

  @override
  Future<InspectionProgress> fetchCurrentSample(String sessionId) async {
    if (startError != null) {
      throw startError!;
    }
    return startProgress!;
  }

  @override
  Future<InspectionProgress> submitResult(
    String sessionId,
    SubmitResultRequest request,
  ) async {
    submissions.add(request);
    if (submitError != null) {
      throw submitError!;
    }
    return submitProgress!;
  }
}

const _sample41 = SessionSample(
  id: 41,
  sampleId: 5,
  code: 'SMP-0001',
  position: 1,
);

const _sample42 = SessionSample(
  id: 42,
  sampleId: 6,
  code: 'SMP-0002',
  position: 2,
);

InspectionProgress _progress({
  SessionSample? currentSample,
  bool complete = false,
  int limitMs = 90000,
}) {
  return InspectionProgress(
    session: InspectionProgressSession(
      id: 'uuid-session',
      token: 'SES-2026-0001',
      status: SessionStatus.inProgress,
      responseTimeLimitMs: limitMs,
    ),
    participant: InspectionParticipantProgress(
      answeredCount: complete ? 2 : 1,
      samplesCount: 2,
      isComplete: complete,
    ),
    currentSample: currentSample,
  );
}

Widget _app(InspectionRunStore store) {
  return ChangeNotifierProvider<InspectionRunStore>.value(
    value: store,
    child: MaterialApp(
      theme: AppTheme.light(),
      locale: const Locale('id'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: const InspectionRunPage(sessionId: 'uuid-session'),
    ),
  );
}

/// Pumps the initial `start-run` request without settling the periodic ticker.
Future<void> _start(WidgetTester tester, InspectionRunStore store) async {
  await tester.pumpWidget(_app(store));
  await tester.pump();
  await tester.pump();
}

/// Disposes the page so the periodic stopwatch timer is cancelled.
Future<void> _stop(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
}

void main() {
  testWidgets('shows the current sample and the answer control', (
    tester,
  ) async {
    final api = _FakeSessionApi()
      ..startProgress = _progress(currentSample: _sample41);
    final store = InspectionRunStore(api: api);

    await _start(tester, store);

    expect(find.text('SMP-0001'), findsOneWidget);
    expect(find.text('1 dari 2 sampel dijawab'), findsOneWidget);
    expect(find.text('Baik'), findsOneWidget);
    expect(find.text('Cacat'), findsOneWidget);
    // The run flow never receives or shows an answer key.
    expect(find.textContaining('Kunci jawaban'), findsNothing);

    await _stop(tester);
  });

  testWidgets('submits the selected verdict and advances', (tester) async {
    final api = _FakeSessionApi()
      ..startProgress = _progress(currentSample: _sample41)
      ..submitProgress = _progress(currentSample: _sample42);
    final store = InspectionRunStore(api: api);

    await _start(tester, store);
    await tester.tap(find.text('Baik'));
    await tester.pump();
    await tester.pump();

    final request = api.submissions.single;
    expect(request.sessionSampleId, 41);
    expect(request.outcome, SessionOutcome.answered);
    expect(request.verdict, Verdict.good);
    expect(find.text('SMP-0002'), findsOneWidget);

    await _stop(tester);
  });

  testWidgets('records a timeout when the limit is reached', (tester) async {
    final api = _FakeSessionApi()
      ..startProgress = _progress(currentSample: _sample41, limitMs: 1)
      ..submitProgress = _progress(complete: true);
    final store = InspectionRunStore(api: api);

    await _start(tester, store);
    // The stopwatch reads the real monotonic clock, so advance real time.
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 20)),
    );
    await tester.pump(const Duration(milliseconds: 200));
    await tester.pump();

    final request = api.submissions.single;
    expect(request.outcome, SessionOutcome.timedOut);
    expect(request.verdict, isNull);
    expect(request.responseTimeMs, 1);
    expect(find.text('Inspeksi selesai'), findsOneWidget);

    await _stop(tester);
  });

  testWidgets('keeps the sample and retries the identical payload', (
    tester,
  ) async {
    final api = _FakeSessionApi()
      ..startProgress = _progress(currentSample: _sample41)
      ..submitError = const AppException(
        kind: AppExceptionKind.network,
        code: ErrorCode.httpError,
      );
    final store = InspectionRunStore(api: api);

    await _start(tester, store);
    await tester.tap(find.text('Baik'));
    await tester.pump();
    await tester.pump();

    expect(api.submissions, hasLength(1));
    expect(find.textContaining('Jawaban belum tersimpan'), findsOneWidget);
    expect(find.text('SMP-0001'), findsOneWidget);

    api
      ..submitError = null
      ..submitProgress = _progress(currentSample: _sample42);
    await tester.tap(find.text('Kirim ulang'));
    await tester.pump();
    await tester.pump();

    expect(api.submissions, hasLength(2));
    expect(identical(api.submissions[0], api.submissions[1]), isTrue);
    expect(find.text('SMP-0002'), findsOneWidget);

    await _stop(tester);
  });

  testWidgets('shows the finished state with the results action', (
    tester,
  ) async {
    final api = _FakeSessionApi()..startProgress = _progress(complete: true);
    final store = InspectionRunStore(api: api);

    await _start(tester, store);

    expect(find.text('Inspeksi selesai'), findsOneWidget);
    expect(find.text('Lihat hasil saya'), findsOneWidget);
    expect(find.text('Baik'), findsNothing);

    await _stop(tester);
  });

  testWidgets('shows the load error and a retry action', (tester) async {
    final api = _FakeSessionApi()
      ..startError = const AppException(
        kind: AppExceptionKind.forbidden,
        code: ErrorCode.forbidden,
      );
    final store = InspectionRunStore(api: api);

    await _start(tester, store);

    expect(find.text('Inspeksi tidak dapat dimuat'), findsOneWidget);
    expect(find.text('Coba lagi'), findsOneWidget);
    expect(store.status, InspectionRunStatus.error);

    await _stop(tester);
  });
}
