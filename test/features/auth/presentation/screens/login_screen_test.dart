import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gympal/features/auth/presentation/screens/login_screen.dart';

void main() {
  testWidgets('LoginScreen shows email and password fields', (WidgetTester tester) async {
    // Scaffold test for widget UI
    
    await tester.pumpWidget(const MaterialApp(home: LoginScreen()));

    // Verify email field is present
    expect(find.byType(TextFormField), findsNWidgets(2));
    expect(find.text('Login'), findsWidgets);
  });
}
