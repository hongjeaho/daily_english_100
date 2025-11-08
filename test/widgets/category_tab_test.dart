import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:daily_english_100/widgets/category_tab.dart';
import 'package:daily_english_100/providers/word_provider.dart';
import 'package:daily_english_100/services/category_service.dart';
import 'package:daily_english_100/services/progress_service.dart';
import 'package:daily_english_100/repositories/word_repository.dart';
import 'package:daily_english_100/services/search_service.dart';
import 'package:daily_english_100/services/favorite_service.dart';
import 'package:daily_english_100/models/word.dart';

import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';

import 'category_tab_test.mocks.dart';

// Generate mocks for the classes we need to mock
@GenerateMocks([
  CategoryService,
  ProgressService,
  WordRepository,
  SearchService,
  FavoriteService,
])

// Simple mock for testing
class TestWordProvider extends ChangeNotifier implements WordProvider {
  String? _selectedCategory;
  final List<String> _categories = [
    '일상생활',
    '비즈니스/업무',
    '여행/관광',
    '쇼핑/식사',
    '감정/상태',
    '기타',
  ];

  final CategoryService categoryService;
  final ProgressService progressService;
  final WordRepository repository;
  final SearchService searchService;

  TestWordProvider({
    required this.categoryService,
    required this.progressService,
    required this.repository,
    required this.searchService,
    required FavoriteService favoriteService,
  }) : favoriteService = favoriteService;

  @override
  String? get selectedCategory => _selectedCategory;

  @override
  Future<List<String>> getAvailableCategories() async {
    return List.from(_categories);
  }

  @override
  Future<double> getCategoryProgress(String category) async {
    return 50.0; // Default progress
  }

  @override
  Future<void> setCategory(String? category) async {
    _selectedCategory = category;
    notifyListeners();
  }

  @override
  bool isValidCategory(String category) {
    return _categories.contains(category);
  }

  // Mock implementations for other methods
  @override
  List<Word> get words => [];
  @override
  List<Word> get filteredWords => [];
  @override
  bool get isLoading => false;
  @override
  String? get searchQuery => null;
  @override
  int get memorizedCount => 0;
  @override
  double get progressPercentage => 0.0;
  @override
  Set<String> get memorizedWords => {};
  @override
  Set<String> get favoriteWordIds => {};
  @override
  int get favoriteCount => 0;
  @override
  List<Word> get favoriteWords => [];
  @override
  final FavoriteService favoriteService;

  @override
  Future<void> loadWords() async {}
  @override
  Future<void> toggleMemorized(String wordId) async {}
  @override
  Future<void> searchWords(String query) async {}
  @override
  void filterByPartOfSpeech(String? partOfSpeech) {}

  @override
  Future<bool> toggleFavorite(String wordId) async {
    return true;
  }

  @override
  Future<bool> isFavorite(String wordId) async {
    return false;
  }

  @override
  Future<void> waitForInitialization() async {
    // 테스트용 mock - 즉시 완료
  }
}

void main() {
  group('CategoryTab Widget', () {
    late TestWordProvider testProvider;
    late MockCategoryService mockCategoryService;
    late MockProgressService mockProgressService;
    late MockWordRepository mockWordRepository;
    late MockSearchService mockSearchService;
    late MockFavoriteService mockFavoriteService;

    setUp(() {
      mockCategoryService = MockCategoryService();
      mockProgressService = MockProgressService();
      mockWordRepository = MockWordRepository();
      mockSearchService = MockSearchService();
      mockFavoriteService = MockFavoriteService();

      testProvider = TestWordProvider(
        categoryService: mockCategoryService,
        progressService: mockProgressService,
        repository: mockWordRepository,
        searchService: mockSearchService,
        favoriteService: mockFavoriteService,
      );
    });

    Widget createWidgetUnderTest() {
      return MaterialApp(
        home: Scaffold(
          body: ChangeNotifierProvider<WordProvider>.value(
            value: testProvider,
            child: const CategoryTab(),
          ),
        ),
      );
    }

    testWidgets('should display 6 category tabs', (WidgetTester tester) async {
      // Arrange
      await tester.pumpWidget(createWidgetUnderTest());
      await tester.pumpAndSettle();

      // Assert
      expect(find.text('일상생활'), findsOneWidget);
      expect(find.text('비즈니스/업무'), findsOneWidget);
      expect(find.text('여행/관광'), findsOneWidget);
      expect(find.text('쇼핑/식사'), findsOneWidget);
      expect(find.text('감정/상태'), findsOneWidget);
      expect(find.text('기타'), findsOneWidget);
    });

    testWidgets('should highlight selected category', (WidgetTester tester) async {
      // Arrange
      testProvider._selectedCategory = '일상생활';

      await tester.pumpWidget(createWidgetUnderTest());
      await tester.pumpAndSettle();

      // Assert
      final selectedChip = tester.widget<FilterChip>(
        find.ancestor(
          of: find.text('일상생활'),
          matching: find.byType(FilterChip),
        ),
      );
      expect(selectedChip.selected, isTrue);
    });

    testWidgets('should display progress for each category', (WidgetTester tester) async {
      // Arrange
      await tester.pumpWidget(createWidgetUnderTest());
      await tester.pumpAndSettle();

      // Assert - Should display 50% for each category (default progress)
      expect(find.text('50%'), findsWidgets);
    });

    testWidgets('should call setCategory when category tab is tapped', (WidgetTester tester) async {
      // Arrange
      await tester.pumpWidget(createWidgetUnderTest());
      await tester.pumpAndSettle();

      // Act
      await tester.tap(find.text('일상생활'));
      await tester.pumpAndSettle();

      // Assert
      expect(testProvider.selectedCategory, equals('일상생활'));
    });

    testWidgets('should work with Provider state changes', (WidgetTester tester) async {
      // Arrange
      await tester.pumpWidget(createWidgetUnderTest());
      await tester.pumpAndSettle();

      // Act
      testProvider._selectedCategory = '비즈니스/업무';
      testProvider.notifyListeners();
      await tester.pumpAndSettle();

      // Assert
      final selectedChip = tester.widget<FilterChip>(
        find.ancestor(
          of: find.text('비즈니스/업무'),
          matching: find.byType(FilterChip),
        ),
      );
      expect(selectedChip.selected, isTrue);
    });
  });
}