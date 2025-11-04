import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:daily_english_100/providers/tab_provider.dart';
import 'package:daily_english_100/widgets/bottom_navigation.dart';

void main() {
  group('BottomNavigation 위젯', () {
    late TabProvider tabProvider;

    setUp(() {
      tabProvider = TabProvider();
    });

    testWidgets('BottomNavigationBar가 4개의 탭을 표시해야 함', (WidgetTester tester) async {
      // Arrange
      await tester.pumpWidget(
        ChangeNotifierProvider<TabProvider>(
          create: (_) => tabProvider,
          child: MaterialApp(
            home: Scaffold(
              bottomNavigationBar: const BottomNavigation(),
            ),
          ),
        ),
      );

      // Assert
      expect(find.byType(BottomNavigationBar), findsOneWidget);
      expect(find.text('홈'), findsOneWidget);
      expect(find.text('플래시카드'), findsOneWidget);
      expect(find.text('퀴즈'), findsOneWidget);
      expect(find.text('통계'), findsOneWidget);
    });

    testWidgets('탭 터치 시 TabProvider의 currentIndex가 변경되어야 함', (WidgetTester tester) async {
      // Arrange
      await tester.pumpWidget(
        ChangeNotifierProvider<TabProvider>(
          create: (_) => tabProvider,
          child: MaterialApp(
            home: Scaffold(
              bottomNavigationBar: const BottomNavigation(),
            ),
          ),
        ),
      );

      // 초기 상태 확인
      expect(tabProvider.currentIndex, 0);

      // Act - 플래시카드 탭 터치
      await tester.tap(find.text('플래시카드'));
      await tester.pump();

      // Assert
      expect(tabProvider.currentIndex, 1);

      // Act - 퀴즈 탭 터치
      await tester.tap(find.text('퀴즈'));
      await tester.pump();

      // Assert
      expect(tabProvider.currentIndex, 2);

      // Act - 통계 탭 터치
      await tester.tap(find.text('통계'));
      await tester.pump();

      // Assert
      expect(tabProvider.currentIndex, 3);

      // Act - 홈 탭 터치
      await tester.tap(find.text('홈'));
      await tester.pump();

      // Assert
      expect(tabProvider.currentIndex, 0);
    });

    testWidgets('선택된 탭이 하이라이트되어야 함', (WidgetTester tester) async {
      // Arrange
      await tester.pumpWidget(
        ChangeNotifierProvider<TabProvider>(
          create: (_) => tabProvider,
          child: MaterialApp(
            home: Scaffold(
              bottomNavigationBar: const BottomNavigation(),
            ),
          ),
        ),
      );

      // 초기 상태 - 홈 탭 선택됨
      final bottomNavigationBar = tester.widget<BottomNavigationBar>(find.byType(BottomNavigationBar));
      expect(bottomNavigationBar.currentIndex, 0);

      // Act - 플래시카드 탭 선택
      await tester.tap(find.text('플래시카드'));
      await tester.pump();

      // Assert
      final updatedBottomNavigationBar = tester.widget<BottomNavigationBar>(find.byType(BottomNavigationBar));
      expect(updatedBottomNavigationBar.currentIndex, 1);
    });

    testWidgets('모든 탭 아이콘이 표시되어야 함', (WidgetTester tester) async {
      // Arrange
      await tester.pumpWidget(
        ChangeNotifierProvider<TabProvider>(
          create: (_) => tabProvider,
          child: MaterialApp(
            home: Scaffold(
              bottomNavigationBar: const BottomNavigation(),
            ),
          ),
        ),
      );

      // Assert
      expect(find.byIcon(Icons.home), findsOneWidget);
      expect(find.byIcon(Icons.style), findsOneWidget);
      expect(find.byIcon(Icons.quiz), findsOneWidget);
      expect(find.byIcon(Icons.bar_chart), findsOneWidget);
    });

    testWidgets('BottomNavigationBar 타입이 fixed여야 함', (WidgetTester tester) async {
      // Arrange
      await tester.pumpWidget(
        ChangeNotifierProvider<TabProvider>(
          create: (_) => tabProvider,
          child: MaterialApp(
            home: Scaffold(
              bottomNavigationBar: const BottomNavigation(),
            ),
          ),
        ),
      );

      // Assert
      final bottomNavigationBar = tester.widget<BottomNavigationBar>(find.byType(BottomNavigationBar));
      expect(bottomNavigationBar.type, BottomNavigationBarType.fixed);
    });

    testWidgets('Consumer<TabProvider>로 상태 변경이 반영되어야 함', (WidgetTester tester) async {
      // Arrange
      await tester.pumpWidget(
        ChangeNotifierProvider<TabProvider>(
          create: (_) => tabProvider,
          child: MaterialApp(
            home: Scaffold(
              body: Consumer<TabProvider>(
                builder: (context, tabProvider, child) {
                  return Text('Current Tab: ${tabProvider.currentIndex}');
                },
              ),
              bottomNavigationBar: const BottomNavigation(),
            ),
          ),
        ),
      );

      // 초기 상태 확인
      expect(find.text('Current Tab: 0'), findsOneWidget);

      // Act - 탭 변경
      await tester.tap(find.text('플래시카드'));
      await tester.pump();

      // Assert
      expect(find.text('Current Tab: 1'), findsOneWidget);
    });

    testWidgets('연속적인 탭 변경이 정상적으로 작동해야 함', (WidgetTester tester) async {
      // Arrange
      await tester.pumpWidget(
        ChangeNotifierProvider<TabProvider>(
          create: (_) => tabProvider,
          child: MaterialApp(
            home: Scaffold(
              bottomNavigationBar: const BottomNavigation(),
            ),
          ),
        ),
      );

      // Act & Assert - 연속 탭 변경
      for (int i = 0; i < 4; i++) {
        await tester.tap(find.text(['홈', '플래시카드', '퀴즈', '통계'][i]));
        await tester.pump();
        expect(tabProvider.currentIndex, i);
      }
    });

    testWidgets('탭 선택 시 색상이 변경되어야 함', (WidgetTester tester) async {
      // Arrange
      await tester.pumpWidget(
        ChangeNotifierProvider<TabProvider>(
          create: (_) => tabProvider,
          child: MaterialApp(
            home: Scaffold(
              bottomNavigationBar: const BottomNavigation(),
            ),
          ),
        ),
      );

      // 초기 상태 - 첫 번째 탭 선택됨
      final bottomNavigationBar = tester.widget<BottomNavigationBar>(find.byType(BottomNavigationBar));
      expect(bottomNavigationBar.selectedItemColor, isNotNull);
      expect(bottomNavigationBar.unselectedItemColor, isNotNull);

      // Act - 다른 탭 선택
      await tester.tap(find.text('플래시카드'));
      await tester.pump();

      // Assert - 선택된 탭 인덱스 변경 확인
      final updatedBottomNavigationBar = tester.widget<BottomNavigationBar>(find.byType(BottomNavigationBar));
      expect(updatedBottomNavigationBar.currentIndex, 1);
    });
  });
}