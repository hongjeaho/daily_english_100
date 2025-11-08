// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:daily_english_100/main.dart';
import 'package:daily_english_100/screens/word_list_screen.dart';
import 'package:daily_english_100/services/quiz_database_service.dart';

void main() {
  testWidgets('Daily English App smoke test', (WidgetTester tester) async {
    // Mock SharedPreferences for testing
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();

    // Create mock QuizDatabaseService for testing
    final quizDatabaseService = QuizDatabaseService();

    // Build our app and trigger a frame.
    await tester.pumpWidget(DailyEnglishApp(
      prefs: prefs,
      quizDatabaseService: quizDatabaseService,
    ));

    // Verify that the app loads with WordListScreen
    expect(find.byType(WordListScreen), findsOneWidget);
    expect(find.text('Daily English 100'), findsOneWidget);
  });
}
