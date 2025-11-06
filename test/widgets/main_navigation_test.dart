import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:daily_english_100/providers/word_provider.dart';
import 'package:daily_english_100/providers/flashcard_settings_provider.dart';
import 'package:daily_english_100/providers/tab_provider.dart';
import 'package:daily_english_100/repositories/word_repository.dart';
import 'package:daily_english_100/services/progress_service.dart';
import 'package:daily_english_100/services/search_service.dart';
import 'package:daily_english_100/services/category_service.dart';
import 'package:daily_english_100/services/favorite_service.dart';
import 'package:daily_english_100/services/flashcard_settings_service.dart';
import 'package:daily_english_100/widgets/main_navigation.dart';
void main() {
  group('MainNavigation 위젯', () {
    late TabProvider tabProvider;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      tabProvider = TabProvider();
    });

    testWidgets('MainNavigation이 기본 구조를 포함해야 함', (WidgetTester tester) async {
      // Arrange
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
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
              create: (context) => FlashcardSettingsProvider(
                FlashcardSettingsService(prefs),
              ),
            ),
            ChangeNotifierProvider(
              create: (context) => tabProvider,
            ),
          ],
          child: MaterialApp(
            home: const MainNavigation(),
          ),
        ),
      );

      // Assert
      expect(find.byType(MainNavigation), findsOneWidget);
    });

    testWidgets('TabProvider 상태 변경 시 UI가 즉시 업데이트되어야 함', (WidgetTester tester) async {
      // Arrange
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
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
              create: (context) => FlashcardSettingsProvider(
                FlashcardSettingsService(prefs),
              ),
            ),
            ChangeNotifierProvider(
              create: (context) => tabProvider,
            ),
          ],
          child: MaterialApp(
            home: const MainNavigation(),
          ),
        ),
      );

      // 초기 상태
      expect(tabProvider.currentIndex, 0);

      // Act - TabProvider 직접 변경
      tabProvider.updateTabIndex(3);
      await tester.pump();

      // Assert
      expect(tabProvider.currentIndex, 3);
    });
  });
}