import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:daily_english_100/models/word.dart';
import 'package:daily_english_100/widgets/word_list_item.dart';
import 'package:daily_english_100/providers/word_provider.dart';

void main() {
  group('WordListItem Widget Tests', () {
    late Word testWord;
    late VoidCallback mockOnTap;
    late _MockWordProvider mockProvider;

    setUp(() {
      mockProvider = _MockWordProvider();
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
      await tester.pumpWidget(
        MaterialApp(
          home: ChangeNotifierProvider<WordProvider>.value(
            value: mockProvider,
            child: Scaffold(body: widget),
          ),
        ),
      );

      await tester.pumpAndSettle();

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
      await tester.pumpWidget(
        MaterialApp(
          home: ChangeNotifierProvider<WordProvider>.value(
            value: mockProvider,
            child: Scaffold(body: widget),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Assert
      expect(find.byIcon(Icons.check_circle_outline), findsOneWidget);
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
      await tester.pumpWidget(
        MaterialApp(
          home: ChangeNotifierProvider<WordProvider>.value(
            value: mockProvider,
            child: Scaffold(body: widget),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Assert
      expect(find.byIcon(Icons.check_circle), findsOneWidget);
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
      await tester.pumpWidget(
        MaterialApp(
          home: ChangeNotifierProvider<WordProvider>.value(
            value: mockProvider,
            child: Scaffold(body: widget),
          ),
        ),
      );

      await tester.pumpAndSettle();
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
      await tester.pumpWidget(
        MaterialApp(
          home: ChangeNotifierProvider<WordProvider>.value(
            value: mockProvider,
            child: Scaffold(body: widget),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Assert
      final textFinder = find.text('hello');
      final textWidget = tester.widget<Text>(textFinder);
      expect(textWidget.style?.fontSize, equals(16.0));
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
      await tester.pumpWidget(
        MaterialApp(
          home: ChangeNotifierProvider<WordProvider>.value(
            value: mockProvider,
            child: Scaffold(body: widget),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Assert
      final textFinder = find.text('안녕, 여보세요');
      final textWidget = tester.widget<Text>(textFinder);
      expect(textWidget.style?.fontSize, equals(13.0));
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
      await tester.pumpWidget(
        MaterialApp(
          home: ChangeNotifierProvider<WordProvider>.value(
            value: mockProvider,
            child: Scaffold(body: widget),
          ),
        ),
      );

      await tester.pumpAndSettle();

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
      await tester.pumpWidget(
        MaterialApp(
          home: ChangeNotifierProvider<WordProvider>.value(
            value: mockProvider,
            child: Scaffold(body: widget),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Assert
      final textFinder = find.text('42');
      final textWidget = tester.widget<Text>(textFinder);
      expect(textWidget.style?.fontSize, equals(16.0));
      expect(textWidget.style?.fontWeight, equals(FontWeight.w500));
    });
  });

  group('WordListItem Favorite Icon Tests', () {
    late Word testWord;
    late _MockWordProvider mockProvider;

    setUp(() {
      mockProvider = _MockWordProvider();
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
    });

    testWidgets('should display favorite_border icon when word is not favorited', (WidgetTester tester) async {
      // Arrange
      mockProvider._mockFavoriteWordIds.clear(); // 즐겨찾기 아님

      // Act
      await tester.pumpWidget(
        MaterialApp(
          home: ChangeNotifierProvider<WordProvider>.value(
            value: mockProvider,
            child: Scaffold(
              body: WordListItem(
                wordNumber: 1,
                word: testWord,
                isMemorized: false,
                onTap: null,
              ),
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Assert
      expect(find.byIcon(Icons.favorite_border), findsOneWidget);
      expect(find.byIcon(Icons.favorite), findsNothing);
    });

    testWidgets('should display favorite icon when word is favorited', (WidgetTester tester) async {
      // Arrange
      mockProvider._mockFavoriteWordIds.add('1'); // 즐겨찾기 추가

      // Act
      await tester.pumpWidget(
        MaterialApp(
          home: ChangeNotifierProvider<WordProvider>.value(
            value: mockProvider,
            child: Scaffold(
              body: WordListItem(
                wordNumber: 1,
                word: testWord,
                isMemorized: false,
                onTap: null,
              ),
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Assert
      expect(find.byIcon(Icons.favorite), findsOneWidget);
      expect(find.byIcon(Icons.favorite_border), findsNothing);
    });

    testWidgets('should call toggleFavorite when favorite icon is tapped', (WidgetTester tester) async {
      // Arrange
      mockProvider._mockFavoriteWordIds.clear(); // 초기 상태: 즐겨찾기 아님

      // Act
      await tester.pumpWidget(
        MaterialApp(
          home: ChangeNotifierProvider<WordProvider>.value(
            value: mockProvider,
            child: Scaffold(
              body: WordListItem(
                wordNumber: 1,
                word: testWord,
                isMemorized: false,
                onTap: null,
              ),
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // 즐겨찾기 아이콘 찾기 및 탭
      final favoriteIconFinder = find.byIcon(Icons.favorite_border);
      expect(favoriteIconFinder, findsOneWidget);

      await tester.tap(favoriteIconFinder);
      await tester.pump();

      // Assert
      expect(mockProvider.toggleFavoriteCalled, isTrue);
      expect(mockProvider.lastToggledFavoriteWordId, equals('1'));
    });

    testWidgets('should display both memorized and favorite icons', (WidgetTester tester) async {
      // Arrange
      mockProvider._mockFavoriteWordIds.add('1'); // 즐겨찾기 상태

      // Act
      await tester.pumpWidget(
        MaterialApp(
          home: ChangeNotifierProvider<WordProvider>.value(
            value: mockProvider,
            child: Scaffold(
              body: WordListItem(
                wordNumber: 1,
                word: testWord,
                isMemorized: true, // 암기 상태
                onTap: null,
              ),
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Assert
      expect(find.byIcon(Icons.check_circle), findsOneWidget); // 암기 아이콘
      expect(find.byIcon(Icons.favorite), findsOneWidget); // 즐겨찾기 아이콘
    });
  });
}

// Mock WordProvider for testing
class _MockWordProvider extends ChangeNotifier implements WordProvider {
  // Mock state
  bool _mockIsLoading = false;
  List<Word> _mockWords = [];
  Set<String> _mockMemorizedIds = {};
  Set<String> _mockFavoriteWordIds = {};

  // Test tracking variables
  bool toggleMemorizedCalled = false;
  String? lastToggledWordId;
  bool toggleFavoriteCalled = false;
  String? lastToggledFavoriteWordId;

  // Override getters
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
  double get progressPercentage => _mockWords.isEmpty ? 0.0 : (_mockMemorizedIds.length / _mockWords.length) * 100;

  @override
  Set<String> get memorizedWords => Set.unmodifiable(_mockMemorizedIds);

  @override
  Set<String> get favoriteWordIds => Set.unmodifiable(_mockFavoriteWordIds);

  @override
  int get favoriteCount => _mockFavoriteWordIds.length;

  @override
  List<Word> get favoriteWords => _mockWords
      .where((word) => _mockFavoriteWordIds.contains(word.id.toString()))
      .toList();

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

  // Override methods with implementations
  @override
  Future<void> loadWords() async {}

  @override
  Future<void> toggleMemorized(String wordId) async {
    toggleMemorizedCalled = true;
    lastToggledWordId = wordId;

    if (_mockMemorizedIds.contains(wordId)) {
      _mockMemorizedIds.remove(wordId);
    } else {
      _mockMemorizedIds.add(wordId);
    }
    notifyListeners();
  }

  @override
  Future<void> searchWords(String query) async {}

  @override
  void filterByPartOfSpeech(String? partOfSpeech) {}

  @override
  Future<bool> toggleFavorite(String wordId) async {
    toggleFavoriteCalled = true;
    lastToggledFavoriteWordId = wordId;

    if (_mockFavoriteWordIds.contains(wordId)) {
      _mockFavoriteWordIds.remove(wordId);
      return false;
    } else {
      _mockFavoriteWordIds.add(wordId);
      return true;
    }
  }

  @override
  Future<bool> isFavorite(String wordId) async {
    return _mockFavoriteWordIds.contains(wordId);
  }

  // Use noSuchMethod to handle undefined members
  @override
  dynamic noSuchMethod(Invocation invocation) {
    return super.noSuchMethod(invocation);
  }
}