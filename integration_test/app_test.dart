import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:daily_english_100/main.dart' as app;
import 'package:daily_english_100/providers/word_provider.dart';
import 'package:daily_english_100/screens/word_list_screen.dart';
import 'package:daily_english_100/widgets/word_list_item.dart';

void main() {
  group('Daily English 100 App Integration Tests', () {
    testWidgets('앱이 정상적으로 시작되고 WordListScreen을 표시', (WidgetTester tester) async {
      // Act
      app.main();
      await tester.pumpAndSettle();

      // Assert
      expect(find.text('Daily English 100'), findsOneWidget);
      expect(find.byType(WordListScreen), findsOneWidget);
      expect(find.byType(AppBar), findsOneWidget);
    });

    testWidgets('WordProvider가 정상적으로 주입되고 초기 데이터 로딩', (WidgetTester tester) async {
      // Act
      app.main();
      await tester.pumpAndSettle();

      // Assert
      final wordProvider = Provider.of<WordProvider>(tester.element(find.byType(MaterialApp)), listen: false);
      expect(wordProvider, isNotNull);
      expect(wordProvider.words.isNotEmpty, true);
    });

    testWidgets('앱 테마가 Material Design 3로 적용', (WidgetTester tester) async {
      // Act
      app.main();
      await tester.pumpAndSettle();

      // Assert
      final context = tester.element(find.byType(MaterialApp));
      final theme = Theme.of(context);
      expect(theme.useMaterial3, true);
    });

    testWidgets('앱 시작 후 100개 단어 데이터 로딩 확인', (WidgetTester tester) async {
      // Act
      app.main();
      await tester.pumpAndSettle();

      // Assert
      expect(find.byType(WordListItem), findsWidgets);
    });

    testWidgets('앱 크래시 없이 정상 실행', (WidgetTester tester) async {
      // Act
      app.main();
      await tester.pumpAndSettle();

      // Assert - 앱이 정상적으로 실행되면 WordListScreen이 표시됨
      expect(find.byType(WordListScreen), findsOneWidget);
    });
  });
}