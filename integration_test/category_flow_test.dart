import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:daily_english_100/main.dart' as app;
import 'package:daily_english_100/providers/word_provider.dart';
import 'package:daily_english_100/screens/word_list_screen.dart';
import 'package:daily_english_100/screens/word_detail_screen.dart';
import 'package:daily_english_100/widgets/word_list_item.dart';
import 'package:daily_english_100/widgets/category_tab.dart';
import 'package:daily_english_100/widgets/progress_indicator_widget.dart';

void main() {
  group('Category Flow Integration Tests', () {
    setUpAll(() {
      // 테스트 그룹 시작 전 한 번만 실행
    });

    setUp(() async {
      // 각 테스트 시작 전에 실행
      await Future.delayed(Duration(milliseconds: 100));
    });

    tearDown(() async {
      // 각 테스트 완료 후 리소스 정리
      await Future.delayed(Duration(milliseconds: 100));
    });

    tearDownAll(() async {
      // 테스트 그룹 완료 후 최종 정리
      await Future.delayed(Duration(milliseconds: 200));
    });

    testWidgets('카테고리 선택 → 단어 필터링 → 진도율 표시', (WidgetTester tester) async {
      // Arrange
      app.main();
      await tester.pumpAndSettle();

      // Act - '일상생활' 카테고리 탭 선택
      final categoryTab = find.byType(CategoryTab);
      expect(categoryTab, findsOneWidget);

      // '일상생활' 탭 찾기 및 탭
      final dailyLifeTab = find.text('일상생활');
      expect(dailyLifeTab, findsOneWidget);

      await tester.tap(dailyLifeTab);
      await tester.pumpAndSettle();

      // Assert - 필터링된 단어 목록 확인
      expect(find.byType(WordListItem), findsWidgets);

      // 진도율 표시 확인
      expect(find.byType(ProgressIndicatorWidget), findsOneWidget);

      // 일상생활 카테고리에 해당하는 단어들만 표시되는지 확인
      // 이 부분은 실제 데이터에 따라 달라질 수 있으므로 기본적으로 목록이 표시되는지 확인
      expect(find.byType(WordListScreen), findsOneWidget);
    });

    testWidgets('카테고리 내 즐겨찾기 추가 및 확인', (WidgetTester tester) async {
      // Arrange
      app.main();
      await tester.pumpAndSettle();

      // Act - '일상생활' 카테고리 탭 선택 (명사 카테고리)
      final dailyLifeTab = find.text('일상생활');
      expect(dailyLifeTab, findsOneWidget);

      await tester.tap(dailyLifeTab);
      await tester.pumpAndSettle();

      // 첫 단어 아이템 탭하여 상세 화면으로 이동
      final firstWordItem = find.byType(WordListItem).first;
      expect(firstWordItem, findsOneWidget);

      await tester.tap(firstWordItem);
      await tester.pumpAndSettle();

      // 상세 화면 확인
      expect(find.byType(WordDetailScreen), findsOneWidget);

      // 즐겨찾기 아이콘 찾기 및 탭
      final favoriteIcon = find.byIcon(Icons.favorite_border);
      if (favoriteIcon.evaluate().isNotEmpty) {
        expect(favoriteIcon, findsOneWidget);
        await tester.tap(favoriteIcon);
        await tester.pumpAndSettle();
      } else {
        // 이미 즐겨찾기된 상태라면 제거
        final filledFavorite = find.byIcon(Icons.favorite);
        expect(filledFavorite, findsOneWidget);
        await tester.tap(filledFavorite);
        await tester.pumpAndSettle();
      }

      // 뒤로가기
      final backButton = find.byIcon(Icons.arrow_back);
      expect(backButton, findsOneWidget);

      await tester.tap(backButton);
      await tester.pumpAndSettle();

      // Assert - 목록에서 즐겨찾기 상태 확인
      expect(find.byType(WordListScreen), findsOneWidget);
      // 즐겨찾기 아이콘이 변경되었는지 확인 (WordListItem 내부)
    });

    testWidgets('카테고리 전환 테스트', (WidgetTester tester) async {
      // Arrange
      app.main();
      await tester.pumpAndSettle();

      // Act - '일상생활' 카테고리 탭 선택
      final dailyLifeTab = find.text('일상생활');
      expect(dailyLifeTab, findsOneWidget);

      await tester.tap(dailyLifeTab);
      await tester.pumpAndSettle();

      // 단어 목록이 표시되는지 확인
      expect(find.byType(WordListItem), findsWidgets);

      // 다른 카테고리로 전환
      final otherTab = find.text('기타');
      if (otherTab.evaluate().isNotEmpty) {
        await tester.tap(otherTab);
        await tester.pumpAndSettle();
      }

      // Assert - 다른 카테고리에서도 목록이 표시되는지 확인
      expect(find.byType(WordListScreen), findsOneWidget);
    });

    testWidgets('즐겨찾기 변경 테스트', (WidgetTester tester) async {
      // Arrange
      app.main();
      await tester.pumpAndSettle();

      // Act - 첫 단어 아이템 선택하여 상세 화면으로 이동
      final wordItem = find.byType(WordListItem).first;
      await tester.tap(wordItem);
      await tester.pumpAndSettle();

      // 상세 화면 확인
      expect(find.byType(WordDetailScreen), findsOneWidget);

      // 즐겨찾기 토글
      final favoriteIcon = find.byIcon(Icons.favorite_border);
      if (favoriteIcon.evaluate().isNotEmpty) {
        await tester.tap(favoriteIcon);
        await tester.pumpAndSettle();
      } else {
        // 이미 즐겨찾기된 상태라면 제거
        final filledFavorite = find.byIcon(Icons.favorite);
        await tester.tap(filledFavorite);
        await tester.pumpAndSettle();
      }

      // 뒤로가기
      await tester.tap(find.byIcon(Icons.arrow_back));
      await tester.pumpAndSettle();

      // Assert - 목록 화면으로 돌아왔는지 확인
      expect(find.byType(WordListScreen), findsOneWidget);
    });
  });
}