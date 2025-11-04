import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:daily_english_100/providers/tab_provider.dart';
import 'package:daily_english_100/widgets/main_navigation.dart';
import 'package:daily_english_100/screens/word_list_screen.dart';
import 'package:daily_english_100/screens/flashcard_screen.dart';
import 'package:daily_english_100/screens/quiz_screen.dart';
import 'package:daily_english_100/screens/stats_screen.dart';

void main() {
  group('MainNavigation 위젯', () {
    late TabProvider tabProvider;

    setUp(() {
      tabProvider = TabProvider();
    });

    testWidgets('MainNavigation이 모든 화면을 포함해야 함', (WidgetTester tester) async {
      // Arrange
      await tester.pumpWidget(
        ChangeNotifierProvider<TabProvider>(
          create: (_) => tabProvider,
          child: MaterialApp(
            home: const MainNavigation(),
          ),
        ),
      );

      // Assert
      expect(find.byType(WordListScreen), findsOneWidget);
      expect(find.byType(FlashcardScreen), findsOneWidget);
      expect(find.byType(QuizScreen), findsOneWidget);
      expect(find.byType(StatsScreen), findsOneWidget);
      expect(find.byType(BottomNavigationBar), findsOneWidget);
    });

    testWidgets('초기 상태에서 WordListScreen이 보여야 함', (WidgetTester tester) async {
      // Arrange
      await tester.pumpWidget(
        ChangeNotifierProvider<TabProvider>(
          create: (_) => tabProvider,
          child: MaterialApp(
            home: const MainNavigation(),
          ),
        ),
      );

      // Assert
      expect(tabProvider.currentIndex, 0);
      expect(find.byType(WordListScreen), findsOneWidget);
    });

    testWidgets('탭 변경 시 해당 화면으로 전환되어야 함', (WidgetTester tester) async {
      // Arrange
      await tester.pumpWidget(
        ChangeNotifierProvider<TabProvider>(
          create: (_) => tabProvider,
          child: MaterialApp(
            home: const MainNavigation(),
          ),
        ),
      );

      // Act - 플래시카드 탭으로 변경
      tabProvider.updateTabIndex(1);
      await tester.pump();

      // Assert
      expect(tabProvider.currentIndex, 1);
      expect(find.byType(FlashcardScreen), findsOneWidget);
    });

    testWidgets('하단 네비게이션 탭 터치 시 화면이 전환되어야 함', (WidgetTester tester) async {
      // Arrange
      await tester.pumpWidget(
        ChangeNotifierProvider<TabProvider>(
          create: (_) => tabProvider,
          child: MaterialApp(
            home: const MainNavigation(),
          ),
        ),
      );

      // 초기 상태 확인
      expect(find.byType(WordListScreen), findsOneWidget);

      // Act - 퀴즈 탭 터치
      await tester.tap(find.text('퀴즈'));
      await tester.pump();

      // Assert
      expect(tabProvider.currentIndex, 2);
      expect(find.byType(QuizScreen), findsOneWidget);
    });

    testWidgets('IndexedStack이 화면들을 유지해야 함', (WidgetTester tester) async {
      // Arrange
      await tester.pumpWidget(
        ChangeNotifierProvider<TabProvider>(
          create: (_) => tabProvider,
          child: MaterialApp(
            home: const MainNavigation(),
          ),
        ),
      );

      // 모든 화면이 존재하는지 확인 (IndexedStack은 모든 자식을 유지)
      expect(find.byType(WordListScreen), findsOneWidget);
      expect(find.byType(FlashcardScreen), findsOneWidget);
      expect(find.byType(QuizScreen), findsOneWidget);
      expect(find.byType(StatsScreen), findsOneWidget);

      // Act - 탭 변경
      await tester.tap(find.text('플래시카드'));
      await tester.pump();

      // Assert - 모든 화면이 여전히 존재해야 함
      expect(find.byType(WordListScreen), findsOneWidget);
      expect(find.byType(FlashcardScreen), findsOneWidget);
      expect(find.byType(QuizScreen), findsOneWidget);
      expect(find.byType(StatsScreen), findsOneWidget);
    });

    testWidgets('Consumer<TabProvider>가 상태 변경을 감지해야 함', (WidgetTester tester) async {
      // Arrange
      await tester.pumpWidget(
        ChangeNotifierProvider<TabProvider>(
          create: (_) => tabProvider,
          child: MaterialApp(
            home: Scaffold(
              body: Consumer<TabProvider>(
                builder: (context, tabProvider, child) {
                  return Text('Tab: ${tabProvider.currentIndex}');
                },
              ),
              bottomNavigationBar: Consumer<TabProvider>(
                builder: (context, tabProvider, child) {
                  return BottomNavigationBar(
                    currentIndex: tabProvider.currentIndex,
                    onTap: (index) => tabProvider.updateTabIndex(index),
                    items: const [
                      BottomNavigationBarItem(
                        icon: Icon(Icons.home),
                        label: '홈',
                      ),
                      BottomNavigationBarItem(
                        icon: Icon(Icons.style),
                        label: '플래시카드',
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      );

      // 초기 상태 확인
      expect(find.text('Tab: 0'), findsOneWidget);

      // Act - 탭 변경
      await tester.tap(find.text('플래시카드'));
      await tester.pump();

      // Assert
      expect(find.text('Tab: 1'), findsOneWidget);
    });

    testWidgets('모든 탭으로의 전환이 순서대로 작동해야 함', (WidgetTester tester) async {
      // Arrange
      await tester.pumpWidget(
        ChangeNotifierProvider<TabProvider>(
          create: (_) => tabProvider,
          child: MaterialApp(
            home: const MainNavigation(),
          ),
        ),
      );

      final tabTexts = ['홈', '플래시카드', '퀴즈', '통계'];
      final expectedScreens = [
        WordListScreen,
        FlashcardScreen,
        QuizScreen,
        StatsScreen,
      ];

      // Act & Assert - 각 탭으로 순서대로 전환
      for (int i = 0; i < tabTexts.length; i++) {
        await tester.tap(find.text(tabTexts[i]));
        await tester.pump();

        expect(tabProvider.currentIndex, i);
        expect(find.byType(expectedScreens[i]), findsOneWidget);
      }
    });

    testWidgets('Scaffold 구조를 유지해야 함', (WidgetTester tester) async {
      // Arrange
      await tester.pumpWidget(
        ChangeNotifierProvider<TabProvider>(
          create: (_) => tabProvider,
          child: MaterialApp(
            home: const MainNavigation(),
          ),
        ),
      );

      // Assert
      expect(find.byType(Scaffold), findsOneWidget);
      expect(find.byType(BottomNavigationBar), findsOneWidget);
    });

    testWidgets('TabProvider 상태 변경 시 UI가 즉시 업데이트되어야 함', (WidgetTester tester) async {
      // Arrange
      await tester.pumpWidget(
        ChangeNotifierProvider<TabProvider>(
          create: (_) => tabProvider,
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
      final bottomNavigationBar = tester.widget<BottomNavigationBar>(find.byType(BottomNavigationBar));
      expect(bottomNavigationBar.currentIndex, 3);
    });
  });
}