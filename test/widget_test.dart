import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:iub_cgpa_calculator/main.dart';

void main() {
  testWidgets('CGPA App loads main screen', (WidgetTester tester) async {
    // Build the app
    await tester.pumpWidget(CGPAApp());

    // Check for header text
    expect(find.text('IUB CGPA Calculator'), findsOneWidget);

    // Check for CGPA text
    expect(find.textContaining('Your CGPA'), findsOneWidget);

    // Check for Courses card
    expect(find.text('Courses'), findsOneWidget);

    // Check for Retakes card
    expect(find.text('Retakes'), findsOneWidget);

    // Check for footer text
    expect(find.textContaining('Md Abdullah Ibna Al Kader Maruf'), findsOneWidget);
  });
}
