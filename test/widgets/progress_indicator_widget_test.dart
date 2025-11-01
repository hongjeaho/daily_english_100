import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:daily_english_100/widgets/progress_indicator_widget.dart';
import 'package:daily_english_100/providers/word_provider.dart';
import 'package:daily_english_100/models/word.dart';

void main() {
  group('ProgressIndicatorWidget', () {
    testWidgets('should display loading indicator when provider is loading', (WidgetTester tester) async {
      // Arrange - Create a mock provider that shows loading state
      final mockProvider = _MockWordProvider()..setLoading(true);

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ChangeNotifierProvider<WordProvider>.value(
              value: mockProvider,
              child: const ProgressIndicatorWidget(),
            ),
          ),
        ),
      );

      // Assert - Should show loading indicator
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.byType(LinearProgressIndicator), findsNothing);
    });

    testWidgets('should display progress when not loading', (WidgetTester tester) async {
      // Arrange - Create a mock provider with loaded data
      final mockProvider = _MockWordProvider();
      mockProvider.setWords([
        Word(id: 1, english: 'test1', pronunciation: '/test1/', meanings: ['테스트1'], partOfSpeech: 'noun', examples: [], synonyms: [], antonyms: []),
        Word(id: 2, english: 'test2', pronunciation: '/test2/', meanings: ['테스트2'], partOfSpeech: 'noun', examples: [], synonyms: [], antonyms: []),
        Word(id: 3, english: 'test3', pronunciation: '/test3/', meanings: ['테스트3'], partOfSpeech: 'noun', examples: [], synonyms: [], antonyms: []),
      ]);
      mockProvider.setMemorizedWords({'1', '2'});

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ChangeNotifierProvider<WordProvider>.value(
              value: mockProvider,
              child: const ProgressIndicatorWidget(),
            ),
          ),
        ),
      );

      // Wait for animations to complete
      await tester.pumpAndSettle();
      await tester.pump(const Duration(milliseconds: 800)); // Wait for TweenAnimationBuilder

      // Assert - Should show progress text and linear progress indicator
      expect(find.text('2개 단어 암기 완료 (전체 3개)'), findsOneWidget);
      expect(find.byType(LinearProgressIndicator), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsNothing);
    });

    testWidgets('should display 0% when no words are memorized', (WidgetTester tester) async {
      // Arrange
      final mockProvider = _MockWordProvider();
      mockProvider.setWords([
        Word(id: 1, english: 'test1', pronunciation: '/test1/', meanings: ['테스트1'], partOfSpeech: 'noun', examples: [], synonyms: [], antonyms: []),
        Word(id: 2, english: 'test2', pronunciation: '/test2/', meanings: ['테스트2'], partOfSpeech: 'noun', examples: [], synonyms: [], antonyms: []),
      ]);
      mockProvider.setMemorizedWords({});

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ChangeNotifierProvider<WordProvider>.value(
              value: mockProvider,
              child: const ProgressIndicatorWidget(),
            ),
          ),
        ),
      );

      // Wait for animations to complete
      await tester.pumpAndSettle();
      await tester.pump(const Duration(milliseconds: 800));

      // Assert
      expect(find.text('0개 단어 암기 완료 (전체 2개)'), findsOneWidget);
    });

    testWidgets('should display 100% when all words are memorized', (WidgetTester tester) async {
      // Arrange
      final mockProvider = _MockWordProvider();
      mockProvider.setWords([
        Word(id: 1, english: 'test1', pronunciation: '/test1/', meanings: ['테스트1'], partOfSpeech: 'noun', examples: [], synonyms: [], antonyms: []),
        Word(id: 2, english: 'test2', pronunciation: '/test2/', meanings: ['테스트2'], partOfSpeech: 'noun', examples: [], synonyms: [], antonyms: []),
      ]);
      mockProvider.setMemorizedWords({'1', '2'});

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ChangeNotifierProvider<WordProvider>.value(
              value: mockProvider,
              child: const ProgressIndicatorWidget(),
            ),
          ),
        ),
      );

      // Wait for animations to complete
      await tester.pumpAndSettle();
      await tester.pump(const Duration(milliseconds: 800));

      // Assert
      expect(find.text('2개 단어 암기 완료 (전체 2개)'), findsOneWidget);
    });

    testWidgets('should have correct progress value', (WidgetTester tester) async {
      // Arrange
      final mockProvider = _MockWordProvider();
      mockProvider.setWords([
        Word(id: 1, english: 'test1', pronunciation: '/test1/', meanings: ['테스트1'], partOfSpeech: 'noun', examples: [], synonyms: [], antonyms: []),
        Word(id: 2, english: 'test2', pronunciation: '/test2/', meanings: ['테스트2'], partOfSpeech: 'noun', examples: [], synonyms: [], antonyms: []),
        Word(id: 3, english: 'test3', pronunciation: '/test3/', meanings: ['테스트3'], partOfSpeech: 'noun', examples: [], synonyms: [], antonyms: []),
        Word(id: 4, english: 'test4', pronunciation: '/test4/', meanings: ['테스트4'], partOfSpeech: 'noun', examples: [], synonyms: [], antonyms: []),
      ]);
      mockProvider.setMemorizedWords({'1', '2'});

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ChangeNotifierProvider<WordProvider>.value(
              value: mockProvider,
              child: const ProgressIndicatorWidget(),
            ),
          ),
        ),
      );

      // Wait for animations to complete
      await tester.pumpAndSettle();
      await tester.pump(const Duration(milliseconds: 800));

      // Assert
      final progressIndicator = tester.widget<LinearProgressIndicator>(find.byType(LinearProgressIndicator));
      expect(progressIndicator.value, equals(0.5));
    });
  });
}

// Mock WordProvider for testing
class _MockWordProvider extends ChangeNotifier implements WordProvider {
  // Mock state
  bool _mockIsLoading = false;
  List<Word> _mockWords = [];
  Set<String> _mockMemorizedIds = {};

  // Override getters to return mock state
  @override
  bool get isLoading => _mockIsLoading;

  @override
  List<Word> get words => List.unmodifiable(_mockWords);

  @override
  List<Word> get filteredWords => List.unmodifiable(_mockWords);

  @override
  String? get searchQuery => null;

  @override
  String? get selectedCategory => null;

  @override
  int get memorizedCount => _mockMemorizedIds.length;

  @override
  double get progressPercentage {
    if (_mockWords.isEmpty) return 0.0;
    return (_mockMemorizedIds.length / _mockWords.length) * 100;
  }

  // Test helper methods
  void setLoading(bool loading) {
    _mockIsLoading = loading;
    notifyListeners();
  }

  void setWords(List<Word> words) {
    _mockWords = words;
    notifyListeners();
  }

  void setMemorizedWords(Set<String> memorizedIds) {
    _mockMemorizedIds = memorizedIds;
    notifyListeners();
  }

  // Use noSuchMethod to handle undefined members
  @override
  dynamic noSuchMethod(Invocation invocation) {
    return super.noSuchMethod(invocation);
  }

  // Implement required methods with empty implementations
  @override
  Future<void> loadWords() async {}

  @override
  Future<void> toggleMemorized(String wordId) async {}

  @override
  Future<void> searchWords(String query) async {}

  @override
  void filterByPartOfSpeech(String? partOfSpeech) {}
}