// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:genealogy_app/features/tree/providers/tree_provider.dart';
import 'package:genealogy_app/features/tree/tree_screen.dart';

void main() {
  testWidgets('Empty shared tree falls back to searchable bundled records',
      (tester) async {
    await tester.pumpWidget(ProviderScope(
      overrides: [familyTreeProvider.overrideWith((ref) => Stream.value([]))],
      child: const MaterialApp(home: TreeScreen()),
    ));
    await tester.pumpAndSettle();
    expect(find.text('Bundled family records'), findsOneWidget);
    expect(find.text('Gaibi Sab'), findsNothing);
    await tester.tap(find.text('Abdul Rahman'));
    await tester.pumpAndSettle();
    expect(find.text('Gaibi Sab'), findsOneWidget);
    await tester.tap(find.text('Abdul Rahman'));
    await tester.pumpAndSettle();
    expect(find.text('Gaibi Sab'), findsNothing);
    await tester.tap(find.byTooltip('Search family'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'moinuddin');
    await tester.pumpAndSettle();
    expect(find.widgetWithText(ListTile, 'Moinuddin'), findsOneWidget);
  });
}
