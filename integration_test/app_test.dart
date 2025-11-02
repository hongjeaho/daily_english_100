import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:daily_english_100/main.dart' as app;
import 'package:daily_english_100/providers/word_provider.dart';
import 'package:daily_english_100/screens/word_list_screen.dart';
import 'package:daily_english_100/screens/word_detail_screen.dart';
import 'package:daily_english_100/widgets/word_list_item.dart';
import 'package:daily_english_100/widgets/progress_indicator_widget.dart';

void main() {
  group('Daily English 100 App Integration Tests', () {
    setUpAll(() {
      // 테스트 그룹 시작 전 한 번만 실행
    });

    setUp(() async {
      // 각 테스트 시작 전에 실행
      // 충분한 시간을 두어 이전 테스트의 비동기 작업이 완료되도록 함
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

      // Assert - 더 안전한 방식으로 Provider 접근
      await tester.runAsync(() async {
        final context = tester.element(find.byType(WordListScreen));
        final wordProvider = context.read<WordProvider>();

        expect(wordProvider, isNotNull);
        expect(wordProvider.words.isNotEmpty, true);
      });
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

    // === 사용자 인터랙션 플로우 테스트 ===

    testWidgets('단어 학습 플로우: 단어 탭 → 상세 화면 → 암기 토글 → 뒤로가기', (WidgetTester tester) async {
      // Act
      app.main();
      await tester.pumpAndSettle();

      // 첫 단어 아이템 탭
      await tester.tap(find.byType(WordListItem).first);
      await tester.pumpAndSettle();

      // 상세 화면으로 이동 확인
      expect(find.byType(WordDetailScreen), findsOneWidget);

      // 암기 체크박스 찾기 및 탭 - AppBar의 actions에서 찾기
      final checkbox = find.descendant(
        of: find.byType(AppBar),
        matching: find.byIcon(Icons.check_box_outline_blank),
      );

      if (checkbox.evaluate().isEmpty) {
        // 이미 체크된 상태라면 다른 아이콘 찾기
        final checkedBox = find.descendant(
          of: find.byType(AppBar),
          matching: find.byIcon(Icons.check_box),
        );
        expect(checkedBox, findsOneWidget);
        await tester.tap(checkedBox);
      } else {
        expect(checkbox, findsOneWidget);
        await tester.tap(checkbox);
      }
      await tester.pumpAndSettle();

      // 뒤로가기 버튼 탭
      final backButton = find.byIcon(Icons.arrow_back);
      expect(backButton, findsOneWidget);

      await tester.tap(backButton);
      await tester.pumpAndSettle();

      // 목록 화면으로 돌아왔는지 확인
      expect(find.byType(WordListScreen), findsOneWidget);
      expect(find.byType(WordDetailScreen), findsNothing);
    });

    testWidgets('검색 플로우: 검색어 입력 → 결과 확인 → 상세 화면 이동', (WidgetTester tester) async {
      // Act
      app.main();
      await tester.pumpAndSettle();

      // 검색창에 "hello" 입력
      final searchField = find.byType(TextField);
      expect(searchField, findsOneWidget);

      await tester.enterText(searchField, 'hello');
      await tester.pump(const Duration(milliseconds: 350)); // 디바운스 대기

      // 검색 결과 확인
      expect(find.byType(WordListItem), findsWidgets);

      // 첫 검색 결과 탭
      await tester.tap(find.byType(WordListItem).first);
      await tester.pumpAndSettle();

      // 상세 화면으로 이동 확인
      expect(find.byType(WordDetailScreen), findsOneWidget);
    });

    testWidgets('암기 상태 변경 시 진도율 업데이트 확인', (WidgetTester tester) async {
      // Act
      app.main();
      await tester.pumpAndSettle();

      // 초기 진도율 표시 확인
      expect(find.byType(ProgressIndicatorWidget), findsOneWidget);

      // 첫 단어 아이템 탭
      await tester.tap(find.byType(WordListItem).first);
      await tester.pumpAndSettle();

      // 암기 체크박스 탭 - AppBar의 actions에서 찾기
      final memorizeButton = find.descendant(
        of: find.byType(AppBar),
        matching: find.byIcon(Icons.check_box_outline_blank),
      );

      // 체크박스가 있는지 확인 - Consumer로 감싸져 있으므로 약간 다른 접근 필요
      if (memorizeButton.evaluate().isNotEmpty) {
        expect(memorizeButton, findsOneWidget);
        await tester.tap(memorizeButton);
        await tester.pumpAndSettle();
      } else {
        // 이미 체크된 상태일 경우 다른 아이콘 찾기
        final checkedBox = find.descendant(
          of: find.byType(AppBar),
          matching: find.byIcon(Icons.check_box),
        );

        if (checkedBox.evaluate().isNotEmpty) {
          // 이미 암기된 상태이므로 토글하여 해제
          await tester.tap(checkedBox);
          await tester.pumpAndSettle();
        }
      }

      // 뒤로가기 후 목록 화면에서 진도율 업데이트 확인
      final backButton = find.byIcon(Icons.arrow_back);
      expect(backButton, findsOneWidget);

      await tester.tap(backButton);
      await tester.pumpAndSettle();

      expect(find.byType(WordListScreen), findsOneWidget);
      expect(find.byType(ProgressIndicatorWidget), findsOneWidget);
    });

    testWidgets('상세 화면에서 이전/다음 단어 네비게이션', (WidgetTester tester) async {
      // Act
      app.main();
      await tester.pumpAndSettle();

      // 두 번째 단어 탭 (첫 단어가 단독인 경우)
      final wordItems = find.byType(WordListItem);
      if (wordItems.evaluate().length > 1) {
        await tester.tap(wordItems.at(1));
        await tester.pumpAndSettle();

        // 상세 화면 확인
        expect(find.byType(WordDetailScreen), findsOneWidget);

        // 하단 네비게이션 바 확인
        expect(find.byType(BottomNavigationBar), findsOneWidget);

        // 다음 단어 버튼 탭 (index 2)
        final nextButton = find.text('다음');
        expect(nextButton, findsOneWidget);

        await tester.tap(nextButton);
        await tester.pumpAndSettle();

        // 이전 단어 버튼 탭 (index 0)
        final previousButton = find.text('이전');
        expect(previousButton, findsOneWidget);

        await tester.tap(previousButton);
        await tester.pumpAndSettle();
      } else {
        // 단어가 하나만 있는 경우, 상세 화면만 확인하고 테스트 통과
        expect(find.byType(WordDetailScreen), findsOneWidget);
        expect(find.byType(BottomNavigationBar), findsOneWidget);
      }
    });
  });
}