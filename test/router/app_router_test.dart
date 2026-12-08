import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:aaa/pages/activity_log/activity_log_page.dart';
import 'package:aaa/pages/auth/change_password_page.dart';
import 'package:aaa/pages/reports/session_evaluation_page.dart';
import 'package:aaa/pages/reports/session_results_page.dart';
import 'package:aaa/pages/sessions/inspection_run_page.dart';
import 'package:aaa/pages/sessions/session_create_page.dart';
import 'package:aaa/pages/sessions/session_detail_page.dart';
import 'package:aaa/router/app_router.dart';
import 'package:aaa/router/app_routes.dart';

void main() {
  const router = AppRouter();
  final context = _FakeContext();

  Widget pageFor(String name) {
    final route = router.onGenerateRoute(RouteSettings(name: name));
    expect(route, isNotNull, reason: 'No route generated for $name');
    return (route! as MaterialPageRoute<void>).builder(context);
  }

  test('resolves the Admin activity log route', () {
    expect(pageFor(AppRoutes.activityLogs), isA<ActivityLogPage>());
  });

  test('resolves the session detail route with the public uuid', () {
    final page = pageFor('/sessions/uuid-session');

    expect(page, isA<SessionDetailPage>());
    expect((page as SessionDetailPage).sessionId, 'uuid-session');
  });

  test('does not treat /sessions/create as a session detail', () {
    expect(pageFor(AppRoutes.sessionCreate), isA<SessionCreatePage>());
  });

  test('resolves the evaluation route', () {
    final page = pageFor(AppRoutes.sessionEvaluation('uuid-session'));

    expect(page, isA<SessionEvaluationPage>());
    expect((page as SessionEvaluationPage).sessionId, 'uuid-session');
  });

  test('resolves the results route', () {
    final page = pageFor(AppRoutes.sessionResults('uuid-session'));

    expect(page, isA<SessionResultsPage>());
    expect((page as SessionResultsPage).sessionId, 'uuid-session');
  });

  test('resolves the inspector run route', () {
    final page = pageFor(AppRoutes.sessionRun('uuid-session'));

    expect(page, isA<InspectionRunPage>());
    expect((page as InspectionRunPage).sessionId, 'uuid-session');
  });

  group('mandatory password change gating', () {
    final gatedRouter = AppRouter(isPasswordChangeRequired: () => true);

    test('redirects a named route to the forced change-password screen', () {
      final route = gatedRouter.onGenerateRoute(
        const RouteSettings(name: AppRoutes.dashboard),
      );

      expect(route, isNotNull);
      final page = (route! as MaterialPageRoute<void>).builder(context);
      expect(page, isA<ChangePasswordPage>());
      expect((page as ChangePasswordPage).forced, isTrue);
    });

    test('also gates dynamic session routes', () {
      final route = gatedRouter.onGenerateRoute(
        const RouteSettings(name: '/sessions/uuid-session/run'),
      );

      expect(route, isNotNull);
      final page = (route! as MaterialPageRoute<void>).builder(context);
      expect(page, isA<ChangePasswordPage>());
    });

    test('keeps the root and password routes reachable', () {
      final rootRoute = gatedRouter.onGenerateRoute(
        const RouteSettings(name: AppRoutes.root),
      );
      expect(
        (rootRoute! as MaterialPageRoute<void>).builder(context),
        isA<AuthGate>(),
      );

      final passwordRoute = gatedRouter.onGenerateRoute(
        const RouteSettings(name: AppRoutes.changePassword),
      );
      final page = (passwordRoute! as MaterialPageRoute<void>).builder(context);
      expect(page, isA<ChangePasswordPage>());
      expect((page as ChangePasswordPage).forced, isFalse);
    });
  });
}

/// The route builders only construct widgets, so the context is never used.
class _FakeContext extends Fake implements BuildContext {}
