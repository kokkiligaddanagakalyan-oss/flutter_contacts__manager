
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:contacts_manager/models/contact.dart';
import 'package:contacts_manager/providers/contact_provider.dart';
import 'package:contacts_manager/screens/contact_screen.dart';

void main() {
  Widget createTestWidget() {
    return ProviderScope(
      overrides: [
        contactListProvider.overrideWith(
          () => FakeContactListNotifier(),
        ),
      ],
      child: const MaterialApp(
        home: ContactScreen(),
      ),
    );
  }

  testWidgets('Contact screen displays successfully', (tester) async {
    await tester.pumpWidget(createTestWidget());

    expect(find.byType(ContactScreen), findsOneWidget);
    expect(find.byType(Scaffold), findsOneWidget);
  });

  testWidgets('Contact screen displays search field', (tester) async {
    await tester.pumpWidget(createTestWidget());

    expect(find.byType(TextField), findsOneWidget);
    expect(find.text('Search name or email...'), findsOneWidget);
  });

  testWidgets('Contact screen displays add contact button',
      (tester) async {
    await tester.pumpWidget(createTestWidget());

    expect(find.text('Add Contact'), findsOneWidget);
  });
}

class FakeContactListNotifier extends ContactListNotifier {
  @override
  Future<List<Contact>> build() async {
    return [];
  }
}
