import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pmccapp2/core/theme/pmcc_theme.dart';
import 'package:pmccapp2/features/home/presentation/home_screen.dart';

void main() {
  Widget createTestWidget() {
    return MaterialApp(
      theme: PMCCTheme.lightTheme,
      home: const ProviderScope(
        child: HomeScreen(),
      ),
    );
  }

  testWidgets('HomeScreen renders Hero banner and Welcome text', (WidgetTester tester) async {
    await tester.pumpWidget(createTestWidget());
    await tester.pump();

    expect(find.text('WELCOME TO'), findsOneWidget);
    expect(find.text('PMCC', skipOffstage: false), findsWidgets);
    expect(find.text('A Place of Prayer, Miracles, Healing and Deliverance.'), findsOneWidget);
    expect(find.text('Watch Live'), findsOneWidget);
  });

  testWidgets('HomeScreen renders Quick Access grid (6 items)', (WidgetTester tester) async {
    await tester.pumpWidget(createTestWidget());
    await tester.pump();

    expect(find.text('Quick Access'), findsOneWidget);
    expect(find.text('Sermons'), findsWidgets);
    expect(find.text('Devotions'), findsWidgets);
    expect(find.text('Prayer'), findsWidgets);
    expect(find.text('Live TV'), findsOneWidget);
    expect(find.text('Web Radio'), findsOneWidget);
    expect(find.text('Events'), findsOneWidget);
  });

  testWidgets('HomeScreen renders Latest Sermon section', (WidgetTester tester) async {
    await tester.pumpWidget(createTestWidget());
    await tester.pump();

    expect(find.text('LATEST SERMON'), findsOneWidget);
    expect(find.text('View All'), findsWidgets);
  });
}
