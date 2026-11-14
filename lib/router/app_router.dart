import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../constants/app_enums.dart';
import '../pages/auth/change_password_page.dart';
import '../pages/auth/login_page.dart';
import '../pages/auth/register_page.dart';
import '../pages/component_demo/components_page.dart';
import '../pages/dashboard/dashboard_page.dart';
import '../pages/reports/session_evaluation_page.dart';
import '../pages/sessions/session_create_page.dart';
import '../pages/sessions/session_detail_page.dart';
import '../pages/settings/settings_page.dart';
import '../pages/users/users_page.dart';
import '../store/auth/auth_store.dart';
import 'app_routes.dart';

/// Builds the application route table.
///
/// A single instance is created during bootstrap; pages must navigate with
/// `Navigator.pushNamed` instead of creating routers.
class AppRouter {
  const AppRouter();

  Route<dynamic>? onGenerateRoute(RouteSettings settings) {
    final sessionDetailId = _sessionDetailId(settings.name);
    if (sessionDetailId != null) {
      return MaterialPageRoute<void>(
        settings: settings,
        builder: (_) => SessionDetailPage(sessionId: sessionDetailId),
      );
    }

    final builder = _builderFor(settings.name);
    if (builder == null) {
      return null;
    }
    return MaterialPageRoute<void>(settings: settings, builder: builder);
  }

  static final RegExp _sessionDetailRoute = RegExp(r'^/sessions/([^/]+)/$');

  static String? _sessionDetailId(String? name) {
    if (name == null) {
      return null;
    }
    final match = _sessionDetailRoute.firstMatch(name);
    if (match == null) {
      return null;
    }
    return Uri.decodeComponent(match.group(1)!);
  }

  Route<dynamic> onUnknownRoute(RouteSettings settings) {
    return MaterialPageRoute<void>(
      settings: const RouteSettings(name: AppRoutes.root),
      builder: (_) => const AuthGate(),
    );
  }

  WidgetBuilder? _builderFor(String? name) {
    final sessionEvaluationId = _sessionEvaluationId(name);
    if (sessionEvaluationId != null) {
      final sessionId = sessionEvaluationId;
      return (_) => SessionEvaluationPage(sessionId: sessionId);
    }

    return switch (name) {
      AppRoutes.root => (_) => const AuthGate(),
      AppRoutes.login => (_) => const LoginPage(),
      AppRoutes.register => (_) => const RegisterPage(),
      AppRoutes.dashboard => (_) => const DashboardPage(),
      AppRoutes.changePassword => (_) => const ChangePasswordPage(),
      AppRoutes.componentDemo => (_) => const ComponentsPage(),
      AppRoutes.settings => (_) => const SettingsPage(),
      AppRoutes.users => (_) => const UsersPage(),
      AppRoutes.sessionCreate => (_) => const SessionCreatePage(),
      _ => null,
    };
  }

  static final RegExp _sessionEvaluationRoute = RegExp(
    r'^/sessions/([^/]+)/evaluation\$',
  );

  static String? _sessionEvaluationId(String? name) {
    if (name == null) {
      return null;
    }
    final match = _sessionEvaluationRoute.firstMatch(name);
    if (match == null) {
      return null;
    }
    return Uri.decodeComponent(match.group(1)!);
  }
}

/// Chooses the top-level screen for the current authentication state.
///
/// This is a usability redirect only. The backend still authorizes every
/// request.
class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    final store = context.watch<AuthStore>();

    return switch (store.status) {
      AuthStatus.unknown => const _StartupPage(),
      AuthStatus.authenticated =>
        store.mustChangePassword
            ? const ChangePasswordPage(forced: true)
            : const DashboardPage(),
      AuthStatus.unauthenticated => const LoginPage(),
    };
  }
}

class _StartupPage extends StatelessWidget {
  const _StartupPage();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(body: Center(child: CircularProgressIndicator()));
  }
}
