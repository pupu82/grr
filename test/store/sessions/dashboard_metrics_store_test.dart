import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:grr/api/session_api.dart';
import 'package:grr/constants/app_enums.dart';
import 'package:grr/store/sessions/dashboard_metrics_store.dart';

import '../../helpers/stub_http_adapter.dart';

DashboardMetricsStore _store(StubHandler handler) {
  final dio = Dio(BaseOptions(baseUrl: 'https://api.test/api/v1'))
    ..httpClientAdapter = StubHttpAdapter(handler);
  return DashboardMetricsStore(api: SessionApi(dio));
}

void main() {
  group('DashboardMetricsStore', () {
    test('loads the latest evaluation agreement', () async {
      final store = _store((options) async {
        expect(options.path, '/sessions/uuid/evaluation');
        return jsonResponse(<String, dynamic>{
          'data': <String, dynamic>{
            'agreement': <String, dynamic>{
              'between_agreement': '80.00',
              'all_vs_standard': '40.00',
              'judgement': 'unacceptable',
            },
          },
        });
      });

      await store.load('uuid');

      expect(store.status, DashboardMetricsStatus.success);
      expect(store.sessionId, 'uuid');
      expect(store.result!.agreement!.allVsStandard, 40);
      expect(store.result!.agreement!.judgement, Judgement.unacceptable);
    });

    test('keeps an error state when the evaluation is forbidden', () async {
      final store = _store((options) async {
        return jsonResponse(<String, dynamic>{
          'message': 'Evaluation is not allowed.',
          'code': 'forbidden',
        }, statusCode: 403);
      });

      await store.load('uuid');

      expect(store.status, DashboardMetricsStatus.error);
      expect(store.error!.code, ErrorCode.forbidden);
      expect(store.result, isNull);
    });

    test('clears the loaded evaluation', () async {
      final store = _store((options) async {
        return jsonResponse(<String, dynamic>{'data': <String, dynamic>{}});
      });

      await store.load('uuid');
      expect(store.status, DashboardMetricsStatus.success);

      store.clear();

      expect(store.status, DashboardMetricsStatus.idle);
      expect(store.sessionId, isNull);
      expect(store.result, isNull);
    });
  });
}
