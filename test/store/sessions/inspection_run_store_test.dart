import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:aaa/api/session_api.dart';
import 'package:aaa/constants/app_enums.dart';
import 'package:aaa/model/session/inspection_progress.dart';
import 'package:aaa/model/session/session_detail.dart';
import 'package:aaa/model/session/session_requests.dart';
import 'package:aaa/store/sessions/inspection_run_store.dart';
import 'package:aaa/utils/app_exception.dart';

class _FakeSessionApi extends SessionApi {
  _FakeSessionApi() : super(Dio());

  InspectionProgress? startProgress;
  InspectionProgress? currentProgress;
  InspectionProgress? submitProgress;
  AppException? startError;
  AppException? submitError;

  final List<String> startedSessionIds = <String>[];
  final List<String> reloadedSessionIds = <String>[];
  final List<SubmitResultRequest> submissions = <SubmitResultRequest>[];

  @override
  Future<InspectionProgress> startRun(String sessionId) async {
    startedSessionIds.add(sessionId);
    if (startError != null) {
      throw startError!;
    }
    return startProgress!;
  }

  @override
  Future<InspectionProgress> fetchCurrentSample(String sessionId) async {
    reloadedSessionIds.add(sessionId);
    if (startError != null) {
      throw startError!;
    }
    return currentProgress!;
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

InspectionProgress _progress({
  SessionSample? currentSample,
  bool complete = false,
}) {
  return InspectionProgress(
    session: const InspectionProgressSession(
      id: 'uuid-session',
      token: 'SES-2026-0001',
      status: SessionStatus.inProgress,
      responseTimeLimitMs: 90000,
    ),
    participant: InspectionParticipantProgress(
      answeredCount: complete ? 2 : 1,
      samplesCount: 2,
      isComplete: complete,
    ),
    currentSample: currentSample,
  );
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

SubmitResultRequest _answer(int sampleId) {
  return SubmitResultRequest(
    sessionSampleId: sampleId,
    outcome: SessionOutcome.answered,
    verdict: Verdict.good,
    responseTimeMs: 1500,
    answeredAt: DateTime.utc(2026, 11, 12, 8, 15, 12),
  );
}

void main() {
  group('InspectionRunStore', () {
    test('startRun exposes the current sample as ready', () async {
      final api = _FakeSessionApi()
        ..startProgress = _progress(currentSample: _sample41);
      final store = InspectionRunStore(api: api);

      await store.startRun('uuid-session');

      expect(api.startedSessionIds, <String>['uuid-session']);
      expect(store.status, InspectionRunStatus.ready);
      expect(store.sessionId, 'uuid-session');
      expect(store.currentSample?.id, 41);
      expect(store.responseTimeLimitMs, 90000);
      expect(store.loadError, isNull);
    });

    test('startRun surfaces the load error and can be retried', () async {
      final api = _FakeSessionApi()
        ..startError = const AppException(
          kind: AppExceptionKind.forbidden,
          code: ErrorCode.forbidden,
        );
      final store = InspectionRunStore(api: api);

      await store.startRun('uuid-session');

      expect(store.status, InspectionRunStatus.error);
      expect(store.loadError?.code, ErrorCode.forbidden);
      expect(store.currentSample, isNull);

      api
        ..startError = null
        ..startProgress = _progress(currentSample: _sample41);
      await store.startRun('uuid-session');

      expect(store.status, InspectionRunStatus.ready);
      expect(store.loadError, isNull);
      expect(api.startedSessionIds, hasLength(2));
    });

    test('reloadCurrentSample uses the current-sample endpoint', () async {
      final api = _FakeSessionApi()
        ..startProgress = _progress(currentSample: _sample41)
        ..currentProgress = _progress(currentSample: _sample42);
      final store = InspectionRunStore(api: api);
      await store.startRun('uuid-session');

      await store.reloadCurrentSample('uuid-session');

      expect(api.reloadedSessionIds, <String>['uuid-session']);
      expect(store.currentSample?.id, 42);
      expect(store.status, InspectionRunStatus.ready);
    });

    test('submit advances to the next sample the backend returns', () async {
      final api = _FakeSessionApi()
        ..startProgress = _progress(currentSample: _sample41)
        ..submitProgress = _progress(currentSample: _sample42);
      final store = InspectionRunStore(api: api);
      await store.startRun('uuid-session');

      await store.submit(_answer(41));

      expect(api.submissions, hasLength(1));
      expect(store.currentSample?.id, 42);
      expect(store.status, InspectionRunStatus.ready);
      expect(store.submitError, isNull);
      expect(store.pendingSubmission, isNull);
    });

    test('a finished submission moves to the finished state', () async {
      final api = _FakeSessionApi()
        ..startProgress = _progress(currentSample: _sample41)
        ..submitProgress = _progress(complete: true);
      final store = InspectionRunStore(api: api);
      await store.startRun('uuid-session');

      await store.submit(_answer(41));

      expect(store.status, InspectionRunStatus.finished);
      expect(store.currentSample, isNull);
      expect(store.progress?.participant?.isComplete, isTrue);
    });

    test(
      'a failed submission keeps the sample and retries the same payload',
      () async {
        final api = _FakeSessionApi()
          ..startProgress = _progress(currentSample: _sample41)
          ..submitError = const AppException(
            kind: AppExceptionKind.network,
            code: ErrorCode.httpError,
          );
        final store = InspectionRunStore(api: api);
        await store.startRun('uuid-session');

        final request = _answer(41);
        await store.submit(request);

        expect(store.status, InspectionRunStatus.ready);
        expect(store.currentSample?.id, 41);
        expect(store.submitError?.code, ErrorCode.httpError);
        expect(store.pendingSubmission, same(request));

        api
          ..submitError = null
          ..submitProgress = _progress(currentSample: _sample42);
        await store.retrySubmission();

        expect(api.submissions, hasLength(2));
        expect(api.submissions.last, same(request));
        expect(store.currentSample?.id, 42);
        expect(store.submitError, isNull);
        expect(store.pendingSubmission, isNull);
      },
    );

    test('submit is ignored when there is no current sample', () async {
      final api = _FakeSessionApi()..startProgress = _progress(complete: true);
      final store = InspectionRunStore(api: api);
      await store.startRun('uuid-session');

      await store.submit(_answer(41));

      expect(store.status, InspectionRunStatus.finished);
      expect(api.submissions, isEmpty);
    });

    test('clear resets every piece of state', () async {
      final api = _FakeSessionApi()
        ..startProgress = _progress(currentSample: _sample41);
      final store = InspectionRunStore(api: api);
      await store.startRun('uuid-session');

      store.clear();

      expect(store.status, InspectionRunStatus.idle);
      expect(store.sessionId, isNull);
      expect(store.currentSample, isNull);
      expect(store.progress, isNull);
      expect(store.loadError, isNull);
      expect(store.submitError, isNull);
      expect(store.pendingSubmission, isNull);
    });
  });
}
