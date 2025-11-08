import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:daily_english_100/providers/word_provider.dart';
import 'package:daily_english_100/providers/flashcard_settings_provider.dart';
import 'package:daily_english_100/providers/tab_provider.dart';
import 'package:daily_english_100/providers/flashcard_provider.dart';
import 'package:daily_english_100/providers/quiz_provider.dart';
import 'package:daily_english_100/repositories/word_repository.dart';
import 'package:daily_english_100/services/progress_service.dart';
import 'package:daily_english_100/services/search_service.dart';
import 'package:daily_english_100/services/category_service.dart';
import 'package:daily_english_100/services/favorite_service.dart';
import 'package:daily_english_100/services/flashcard_settings_service.dart';
import 'package:daily_english_100/services/flashcard_service.dart';
import 'package:daily_english_100/services/quiz_service.dart';
import 'package:daily_english_100/services/quiz_database_service.dart';
import 'package:daily_english_100/services/quiz_history_service.dart';
import 'package:daily_english_100/services/statistics_service.dart';
import 'package:daily_english_100/widgets/main_navigation.dart';

void main() {
  group('MainNavigation 위젯 통합 테스트', () {
    late TabProvider tabProvider;
    late SharedPreferences prefs;

    setUpAll(() async {
      SharedPreferences.setMockInitialValues({});
      prefs = await SharedPreferences.getInstance();
    });

    setUp(() {
      tabProvider = TabProvider();
    });

    testWidgets('MainNavigation이 전체 Provider 설정과 함께 렌더링되어야 함', (WidgetTester tester) async {
      // Arrange - 모든 필요한 Provider 설정
      final repository = WordRepository();

      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider(
              create: (context) => WordProvider(
                repository: repository,
                progressService: ProgressService(prefs),
                searchService: SearchService(repository: repository),
                categoryService: CategoryService(repository, ProgressService(prefs)),
                favoriteService: FavoriteService(prefs: prefs),
              ),
            ),
            ChangeNotifierProvider(
              create: (context) => FlashcardProvider(
                flashcardService: FlashcardService(
                  repository: repository,
                  progressService: ProgressService(prefs),
                ),
              ),
            ),
            ChangeNotifierProvider(
              create: (context) => FlashcardSettingsProvider(
                FlashcardSettingsService(prefs),
              ),
            ),
            ChangeNotifierProvider(
              create: (context) => tabProvider,
            ),
            ChangeNotifierProvider(
              create: (context) => QuizProvider(
                quizService: QuizService(wordRepository: repository),
                databaseService: QuizDatabaseService(),
              ),
            ),
            Provider(
              create: (context) => QuizHistoryService(QuizDatabaseService()),
            ),
            Provider(
              create: (context) => StatisticsService(
                progressService: ProgressService(prefs),
                quizHistoryService: QuizHistoryService(QuizDatabaseService()),
              ),
            ),
          ],
          child: MaterialApp(
            home: const MainNavigation(),
          ),
        ),
      );

      // Act - 초기 렌더링 대기
      await tester.pumpAndSettle();

      // Assert - 기본 구조 확인
      expect(find.byType(MainNavigation), findsOneWidget);
      expect(find.byType(BottomNavigationBar), findsOneWidget);
    });

    testWidgets('TabProvider 초기 상태가 올바르게 설정되어야 함', (WidgetTester tester) async {
      // Arrange
      final repository = WordRepository();

      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider(
              create: (context) => WordProvider(
                repository: repository,
                progressService: ProgressService(prefs),
                searchService: SearchService(repository: repository),
                categoryService: CategoryService(repository, ProgressService(prefs)),
                favoriteService: FavoriteService(prefs: prefs),
              ),
            ),
            ChangeNotifierProvider(
              create: (context) => FlashcardProvider(
                flashcardService: FlashcardService(
                  repository: repository,
                  progressService: ProgressService(prefs),
                ),
              ),
            ),
            ChangeNotifierProvider(
              create: (context) => FlashcardSettingsProvider(
                FlashcardSettingsService(prefs),
              ),
            ),
            ChangeNotifierProvider(
              create: (context) => tabProvider,
            ),
            ChangeNotifierProvider(
              create: (context) => QuizProvider(
                quizService: QuizService(wordRepository: repository),
                databaseService: QuizDatabaseService(),
              ),
            ),
            Provider(
              create: (context) => QuizHistoryService(QuizDatabaseService()),
            ),
            Provider(
              create: (context) => StatisticsService(
                progressService: ProgressService(prefs),
                quizHistoryService: QuizHistoryService(QuizDatabaseService()),
              ),
            ),
          ],
          child: MaterialApp(
            home: const MainNavigation(),
          ),
        ),
      );

      // Act
      await tester.pumpAndSettle();

      // Assert - 초기 상태 확인
      expect(tabProvider.currentIndex, 0);
    });

    testWidgets('BottomNavigationBar에 5개 탭이 표시되어야 함', (WidgetTester tester) async {
      // Arrange
      final repository = WordRepository();

      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider(
              create: (context) => WordProvider(
                repository: repository,
                progressService: ProgressService(prefs),
                searchService: SearchService(repository: repository),
                categoryService: CategoryService(repository, ProgressService(prefs)),
                favoriteService: FavoriteService(prefs: prefs),
              ),
            ),
            ChangeNotifierProvider(
              create: (context) => FlashcardProvider(
                flashcardService: FlashcardService(
                  repository: repository,
                  progressService: ProgressService(prefs),
                ),
              ),
            ),
            ChangeNotifierProvider(
              create: (context) => FlashcardSettingsProvider(
                FlashcardSettingsService(prefs),
              ),
            ),
            ChangeNotifierProvider(
              create: (context) => tabProvider,
            ),
            ChangeNotifierProvider(
              create: (context) => QuizProvider(
                quizService: QuizService(wordRepository: repository),
                databaseService: QuizDatabaseService(),
              ),
            ),
            Provider(
              create: (context) => QuizHistoryService(QuizDatabaseService()),
            ),
            Provider(
              create: (context) => StatisticsService(
                progressService: ProgressService(prefs),
                quizHistoryService: QuizHistoryService(QuizDatabaseService()),
              ),
            ),
          ],
          child: MaterialApp(
            home: const MainNavigation(),
          ),
        ),
      );

      // Act
      await tester.pumpAndSettle();

      // Assert - 탭 개수 확인 (BottomNavigationBarItem을 직접 찾는 대신 텍스트로 확인)
      expect(find.text('단어장'), findsOneWidget);
      expect(find.text('학습 카드'), findsOneWidget);
      expect(find.text('퀴즈'), findsOneWidget);
      expect(find.text('통계'), findsOneWidget);
      expect(find.text('설정'), findsOneWidget);
    });

    testWidgets('TabProvider 상태 변경이 UI에 반영되어야 함', (WidgetTester tester) async {
      // Arrange
      final repository = WordRepository();

      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider(
              create: (context) => WordProvider(
                repository: repository,
                progressService: ProgressService(prefs),
                searchService: SearchService(repository: repository),
                categoryService: CategoryService(repository, ProgressService(prefs)),
                favoriteService: FavoriteService(prefs: prefs),
              ),
            ),
            ChangeNotifierProvider(
              create: (context) => FlashcardProvider(
                flashcardService: FlashcardService(
                  repository: repository,
                  progressService: ProgressService(prefs),
                ),
              ),
            ),
            ChangeNotifierProvider(
              create: (context) => FlashcardSettingsProvider(
                FlashcardSettingsService(prefs),
              ),
            ),
            ChangeNotifierProvider(
              create: (context) => tabProvider,
            ),
            ChangeNotifierProvider(
              create: (context) => QuizProvider(
                quizService: QuizService(wordRepository: repository),
                databaseService: QuizDatabaseService(),
              ),
            ),
            Provider(
              create: (context) => QuizHistoryService(QuizDatabaseService()),
            ),
            Provider(
              create: (context) => StatisticsService(
                progressService: ProgressService(prefs),
                quizHistoryService: QuizHistoryService(QuizDatabaseService()),
              ),
            ),
          ],
          child: MaterialApp(
            home: const MainNavigation(),
          ),
        ),
      );

      // Act - TabProvider 상태 변경
      await tester.pumpAndSettle();
      tabProvider.updateTabIndex(3); // 통계 탭으로 변경
      await tester.pump();

      // Assert - 상태 변경 확인
      expect(tabProvider.currentIndex, 3);
    });
  });
}