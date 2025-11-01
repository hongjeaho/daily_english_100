import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:daily_english_100/models/word.dart';
import 'package:daily_english_100/widgets/word_list_item.dart';

void main() {
  group('WordListItem Widget Tests', () {
    late Word testWord;
    late VoidCallback mockOnTap;

    setUp(() {
      testWord = Word(
        id: 1,
        english: 'hello',
        pronunciation: '/həˈloʊ/',
        partOfSpeech: 'interjection',
        meanings: ['안녕', '여보세요'],
        examples: [
          {
            'english': 'Hello, how are you?',
            'korean': '안녕하세요, 어떻게 지내세요?',
            'difficulty': 1,
          },
        ],
        synonyms: ['hi'],
        antonyms: ['goodbye'],
      );
      mockOnTap = () {};
    });

    testWidgets('should display word information correctly', (WidgetTester tester) async {
      // Arrange
      final widget = WordListItem(
        wordNumber: 1,
        word: testWord,
        isMemorized: false,
        onTap: null,
      );

      // Act
      await tester.pumpWidget(MaterialApp(home: Scaffold(body: widget)));

      // Assert
      expect(find.text('1'), findsOneWidget);
      expect(find.text('hello'), findsOneWidget);
      expect(find.text('안녕, 여보세요'), findsOneWidget);
    });

    testWidgets('should display empty checkbox when word is not memorized', (WidgetTester tester) async {
      // Arrange
      final widget = WordListItem(
        wordNumber: 1,
        word: testWord,
        isMemorized: false,
        onTap: null,
      );

      // Act
      await tester.pumpWidget(MaterialApp(home: Scaffold(body: widget)));

      // Assert
      expect(find.byIcon(Icons.check_box_outline_blank), findsOneWidget);
    });

    testWidgets('should display filled checkbox when word is memorized', (WidgetTester tester) async {
      // Arrange
      final widget = WordListItem(
        wordNumber: 1,
        word: testWord,
        isMemorized: true,
        onTap: null,
      );

      // Act
      await tester.pumpWidget(MaterialApp(home: Scaffold(body: widget)));

      // Assert
      expect(find.byIcon(Icons.check_box), findsOneWidget);
    });

    testWidgets('should call onTap callback when tapped', (WidgetTester tester) async {
      // Arrange
      bool wasTapped = false;
      VoidCallback onTap = () => wasTapped = true;

      final widget = WordListItem(
        wordNumber: 1,
        word: testWord,
        isMemorized: false,
        onTap: onTap,
      );

      // Act
      await tester.pumpWidget(MaterialApp(home: Scaffold(body: widget)));
      await tester.tap(find.byType(Card));
      await tester.pump();

      // Assert
      expect(wasTapped, isTrue);
    });

    testWidgets('should apply correct styling to word text', (WidgetTester tester) async {
      // Arrange
      final widget = WordListItem(
        wordNumber: 1,
        word: testWord,
        isMemorized: false,
        onTap: null,
      );

      // Act
      await tester.pumpWidget(MaterialApp(home: Scaffold(body: widget)));

      // Assert
      final textFinder = find.text('hello');
      final textWidget = tester.widget<Text>(textFinder);
      expect(textWidget.style?.fontSize, equals(18.0));
      expect(textWidget.style?.fontWeight, equals(FontWeight.bold));
    });

    testWidgets('should apply correct styling to korean meanings', (WidgetTester tester) async {
      // Arrange
      final widget = WordListItem(
        wordNumber: 1,
        word: testWord,
        isMemorized: false,
        onTap: null,
      );

      // Act
      await tester.pumpWidget(MaterialApp(home: Scaffold(body: widget)));

      // Assert
      final textFinder = find.text('안녕, 여보세요');
      final textWidget = tester.widget<Text>(textFinder);
      expect(textWidget.style?.fontSize, equals(14.0));
    });

    testWidgets('should have correct Card styling', (WidgetTester tester) async {
      // Arrange
      final widget = WordListItem(
        wordNumber: 1,
        word: testWord,
        isMemorized: false,
        onTap: null,
      );

      // Act
      await tester.pumpWidget(MaterialApp(home: Scaffold(body: widget)));

      // Assert
      final cardFinder = find.byType(Card);
      final cardWidget = tester.widget<Card>(cardFinder);
      expect(cardWidget.margin, equals(const EdgeInsets.symmetric(horizontal: 16.0, vertical: 4.0)));
      expect(cardWidget.elevation, equals(2.0));
    });

    testWidgets('should display word number with correct styling', (WidgetTester tester) async {
      // Arrange
      final widget = WordListItem(
        wordNumber: 42,
        word: testWord,
        isMemorized: false,
        onTap: null,
      );

      // Act
      await tester.pumpWidget(MaterialApp(home: Scaffold(body: widget)));

      // Assert
      final textFinder = find.text('42');
      final textWidget = tester.widget<Text>(textFinder);
      expect(textWidget.style?.fontSize, equals(16.0));
      expect(textWidget.style?.fontWeight, equals(FontWeight.w500));
    });
  });
}