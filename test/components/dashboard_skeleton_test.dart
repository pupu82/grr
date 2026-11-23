import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:grr/components/common/app_skeleton.dart';
import 'package:grr/components/dashboard/dashboard_skeleton.dart';
import 'package:grr/theme/app_theme.dart';

Widget _app(Widget child) {
  return MaterialApp(
    theme: AppTheme.light(),
    home: Scaffold(body: SingleChildScrollView(child: child)),
  );
}

void main() {
  testWidgets('overview placeholder is announced and contains no spinner', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(const DashboardSkeleton.overview(semanticLabel: 'Memuat sesi…')),
    );

    expect(find.bySemanticsLabel('Memuat sesi…'), findsOneWidget);
    expect(find.byType(AppSkeleton), findsAtLeastNWidgets(1));
    expect(find.byType(CircularProgressIndicator), findsNothing);
  });

  testWidgets('evaluation placeholder is announced', (tester) async {
    await tester.pumpWidget(
      _app(
        const DashboardSkeleton.evaluation(semanticLabel: 'Memuat evaluasi…'),
      ),
    );

    expect(find.bySemanticsLabel('Memuat evaluasi…'), findsOneWidget);
    expect(find.byType(AppSkeleton), findsAtLeastNWidgets(1));
  });

  testWidgets('list placeholder is announced', (tester) async {
    await tester.pumpWidget(
      _app(const DashboardSkeleton.list(semanticLabel: 'Memuat sesi…')),
    );

    expect(find.bySemanticsLabel('Memuat sesi…'), findsOneWidget);
    expect(find.byType(AppSkeleton), findsAtLeastNWidgets(1));
  });
}
