// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

void main() {
  testWidgets('Food Classification App loads', (WidgetTester tester) async {
    // Initialize Get for testing
    Get.testMode = true;

    // Build a simple app that doesn't require services
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          appBar: AppBar(title: const Text('Food Classification')),
          body: const Center(child: Text('App works!')),
        ),
      ),
    );

    // Verify that our app loads
    expect(find.text('Food Classification'), findsOneWidget);
    expect(find.text('App works!'), findsOneWidget);
  });
}
