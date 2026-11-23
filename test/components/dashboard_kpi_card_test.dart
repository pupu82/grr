import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:grr/components/common/app_skeleton.dart';
import 'package:grr/components/dashboard/dashboard_kpi_card.dart';

Widget _grid({required double width}) {
  return MaterialApp(
    home: Scaffold(
      body: SizedBox(
        width: width,
        child: const DashboardKpiGrid(
          children: [
            DashboardKpiCard(
              icon: Icons.play_circle_outline,
              label: 'Active sessions',
              value: '2',
            ),
            DashboardKpiCard(
              icon: Icons.verified_outlined,
              label: 'Completed sessions',
              value: '5',
            ),
            DashboardKpiCard(
              icon: Icons.layers_outlined,
              label: 'Total sessions',
              value: '7',
            ),
          ],
        ),
      ),
    ),
  );
}

void main() {
  testWidgets('renders every KPI label and value', (tester) async {
    await tester.pumpWidget(_grid(width: 900));

    expect(find.text('Active sessions'), findsOneWidget);
    expect(find.text('Completed sessions'), findsOneWidget);
    expect(find.text('Total sessions'), findsOneWidget);
    expect(find.text('2'), findsOneWidget);
    expect(find.text('5'), findsOneWidget);
    expect(find.text('7'), findsOneWidget);
  });

  testWidgets('uses three columns on wide screens', (tester) async {
    await tester.pumpWidget(_grid(width: 900));

    final cards = find.byType(DashboardKpiCard);
    final firstTop = tester.getTopLeft(cards.at(0)).dy;

    expect(tester.getTopLeft(cards.at(1)).dy, firstTop);
    expect(tester.getTopLeft(cards.at(2)).dy, firstTop);
  });

  testWidgets('stacks the cards on narrow screens', (tester) async {
    await tester.pumpWidget(_grid(width: 360));

    final cards = find.byType(DashboardKpiCard);
    final firstTop = tester.getTopLeft(cards.at(0)).dy;

    expect(tester.getTopLeft(cards.at(1)).dy, greaterThan(firstTop));
    expect(
      tester.getTopLeft(cards.at(2)).dy,
      greaterThan(tester.getTopLeft(cards.at(1)).dy),
    );
  });

  testWidgets('uses a skeleton for the value while loading', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 360,
            child: DashboardKpiCard(
              icon: Icons.layers_outlined,
              label: 'Total sessions',
              value: '7',
              isLoading: true,
            ),
          ),
        ),
      ),
    );

    expect(find.byType(AppSkeleton), findsOneWidget);
    expect(find.text('7'), findsNothing);
  });

  testWidgets('fits a long caption and badge without overflowing', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: Center(
            child: SizedBox(
              width: 300,
              child: DashboardKpiCard(
                icon: Icons.verified_outlined,
                label: 'Kesesuaian seluruh peserta terhadap standar',
                value: 'N/A',
                caption: 'Tidak dapat diterima',
                badge: Text('Tidak dapat diterima'),
              ),
            ),
          ),
        ),
      ),
    );

    expect(tester.takeException(), isNull);
  });
}
