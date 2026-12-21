
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:contacts_manager/models/contact.dart';
import 'package:contacts_manager/providers/contact_provider.dart';
import 'package:contacts_manager/screens/contact_screen.dart';

void main() {
  final testContacts = [
    const Contact(
      id: 1,
      firstName: 'John',
      lastName: 'Doe',
      email: 'john@example.com',
      phone: '1234567890',
      image: '',
    ),
  ];

  Widget createTestWidget() {
    return ProviderScope(
      overrides: [
        contactListProvider.overrideWith(
          () => FakeContactListNotifier(testContacts),
        ),
      ],
      child: const MaterialApp(
        home: ContactScreen(),
      ),
    );
  }

  testWidgets('Contact screen displays app title', (tester) async {
    await tester.pumpWidget(createTestWidget());

    expect(find.text('My Contacts'), findsOneWidget);
  });

  testWidgets('Contact screen displays search field', (tester) async {
    await tester.pumpWidget(createTestWidget());

    expect(find.byType(TextField), findsOneWidget);
    expect(find.text('Search name or email'), findsOneWidget);
  });

  testWidgets('Contact screen displays add contact button',
      (tester) async {
    await tester.pumpWidget(createTestWidget());

    expect(find.text('Add Contact'), findsOneWidget);
  });

  testWidgets('Contact screen displays contact name', (tester) async {
    await tester.pumpWidget(createTestWidget());

    expect(find.text('John Doe'), findsOneWidget);
  });
}

class FakeContactListNotifier extends ContactListNotifier {
  final List<Contact> contacts;

  FakeContactListNotifier(this.contacts);

  @override
  Future<List<Contact>> build() async {
    return contacts;
  }
}
