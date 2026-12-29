import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:agriconnect/main.dart';

void main() {
  testWidgets('Login screen renders smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const AgriConnectApp());
    await tester.pumpAndSettle();

    expect(find.byType(TextField), findsAtLeastNWidgets(2));
  });
}