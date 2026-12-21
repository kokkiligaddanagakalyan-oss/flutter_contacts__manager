
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:contacts_manager/screens/contact_screen.dart';

void main() {
  group('Contact Screen Widget Tests', () {
    testWidgets('Contact screen should display app UI', (tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: ContactScreen(),
          ),
        ),
      );

      await tester.pump();

      expect(find.byType(ContactScreen), findsOneWidget);
      expect(find.byType(Scaffold), findsOneWidget);
    });

    testWidgets('Contact screen should display search field', (tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: ContactScreen(),
          ),
        ),
      );

      await tester.pump();

      expect(find.byType(TextField), findsOneWidget);
    });

    testWidgets('Contact screen should display add contact button',
        (tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: ContactScreen(),
          ),
        ),
      );

      await tester.pump();

      expect(find.byType(FloatingActionButton), findsOneWidget);
    });
  });
}
