import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:daily_english_100/main.dart' as app;
import 'package:daily_english_100/providers/flashcard_provider.dart';
import 'package:daily_english_100/providers/word_provider.dart';
import 'package:daily_english_100/providers/tab_provider.dart';
import 'package:daily_english_100/screens/flashcard_screen.dart';
import 'package:daily_english_100/widgets/flashcard_widget.dart';
import 'package:daily_english_100/widgets/flashcard_controls.dart';

void main() {
  group('Flashcard Flow Integration Tests', () {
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

    testWidgets('플래시카드 탭 선택 및 초기 로딩', (WidgetTester tester) async {
      // Act
      app.main();
      await tester.pumpAndSettle();

      // BottomNavigationBar에서 플래시카드 탭 선택
      final flashcardTab = find.text('플래시카드');
      expect(flashcardTab, findsOneWidget);

      await tester.tap(flashcardTab);
      await tester.pumpAndSettle();

      // Assert
      expect(find.byType(FlashcardScreen), findsOneWidget);
      expect(find.byType(FlashcardWidget), findsOneWidget);
      expect(find.byType(FlashcardControls), findsOneWidget);
    });

    testWidgets('카드 뒤집기 인터랙션 테스트', (WidgetTester tester) async {
      // Act
      app.main();
      await tester.pumpAndSettle();

      // WordProvider 초기화 대기
      await tester.runAsync(() async {
        final context = tester.element(find.byType(MaterialApp));
        final wordProvider = context.read<WordProvider>();
        await wordProvider.waitForInitialization();
      });

      await tester.pumpAndSettle();

      // 플래시카드 탭으로 이동
      await tester.tap(find.text('플래시카드'));
      await tester.pumpAndSettle();
      await tester.pump(Duration(seconds: 1)); // FlashcardWidget 렌더링 대기

      // 초기 상태 확인 (앞면 - 영어 단어)
      final flashcardWidget = find.byType(FlashcardWidget);
      expect(flashcardWidget, findsOneWidget);

      // 첫 번째 단어가 영어 "hello"로 표시되는지 확인
      expect(find.text('hello'), findsOneWidget);
      expect(find.text('안녕하세요'), findsNothing);
      expect(find.text('여보세요'), findsNothing);

      // 카드 터치로 뒤집기
      await tester.tap(flashcardWidget);
      await tester.pumpAndSettle();
      await tester.pump(Duration(milliseconds: 300)); // 애니메이션 대기

      // 뒷면 상태 확인 (한국어 뜻 표시)
      expect(find.text('hello'), findsNothing);
      // "안녕하세요" 또는 "여보세요" 중 하나가 표시되어야 함
      final hasKoreanMeaning = find.text('안녕하세요').evaluate().isNotEmpty ||
                             find.text('여보세요').evaluate().isNotEmpty;
      expect(hasKoreanMeaning, true);

      // 다시 터치해서 앞면으로 복귀
      await tester.tap(flashcardWidget);
      await tester.pumpAndSettle();
      await tester.pump(Duration(milliseconds: 300)); // 애니메이션 대기

      // 복귀 상태 확인 (다시 영어 단어 표시)
      expect(find.text('hello'), findsOneWidget);
      // 한국어 뜻은 보이지 않아야 함
      expect(find.text('안녕하세요'), findsNothing);
      expect(find.text('여보세요'), findsNothing);
    });

    testWidgets('버튼 네비게이션 테스트 (다음/이전)', (WidgetTester tester) async {
      // Act
      app.main();
      await tester.pumpAndSettle();

      // 플래시카드 탭으로 이동
      await tester.tap(find.text('플래시카드'));
      await tester.pumpAndSettle();

      // 다음 버튼 찾기 및 클릭
      final nextButton = find.text('다음');
      if (nextButton.evaluate().isNotEmpty) {
        await tester.tap(nextButton);
        await tester.pumpAndSettle();

        // 이전 버튼 찾기 및 클릭
        final previousButton = find.text('이전');
        if (previousButton.evaluate().isNotEmpty) {
          await tester.tap(previousButton);
          await tester.pumpAndSettle();
        }
      }
    });

    testWidgets('스와이프 동작 테스트', (WidgetTester tester) async {
      // Act
      app.main();
      await tester.pumpAndSettle();

      // WordProvider 초기화 대기
      await tester.runAsync(() async {
        final context = tester.element(find.byType(MaterialApp));
        final wordProvider = context.read<WordProvider>();
        await wordProvider.waitForInitialization();
      });

      await tester.pumpAndSettle();

      // 플래시카드 탭으로 이동
      await tester.tap(find.text('플래시카드'));
      await tester.pumpAndSettle();
      await tester.pump(Duration(seconds: 1)); // FlashcardWidget 렌더링 대기

      final flashcardWidget = find.byType(FlashcardWidget);
      expect(flashcardWidget, findsOneWidget);

      // 오른쪽으로 스와이프 (다음 카드)
      await tester.fling(
        flashcardWidget,
        Offset(-300, 0), // 왼쪽에서 오른쪽으로 스와이프
        1000,
      );
      await tester.pumpAndSettle();

      // 왼쪽으로 스와이프 (이전 카드)
      await tester.fling(
        flashcardWidget,
        Offset(300, 0), // 오른쪽에서 왼쪽으로 스와이프
        1000,
      );
      await tester.pumpAndSettle();
    });

    testWidgets('설정 화면 접근 및 기본 설정 변경', (WidgetTester tester) async {
      // Act
      app.main();
      await tester.pumpAndSettle();

      // 플래시카드 탭으로 이동
      await tester.tap(find.text('플래시카드'));
      await tester.pumpAndSettle();

      // 설정 버튼 찾기
      final settingsButton = find.byIcon(Icons.settings);
      if (settingsButton.evaluate().isNotEmpty) {
        await tester.tap(settingsButton);
        await tester.pumpAndSettle();

        // 설정 모달 확인
        expect(find.byType(Dialog), findsOneWidget);

        // 랜덤 순서 토글
        final randomOrderToggle = find.text('랜덤 순서');
        if (randomOrderToggle.evaluate().isNotEmpty) {
          await tester.tap(randomOrderToggle);
          await tester.pumpAndSettle();
        }

        // 닫기 버튼 또는 바깥 영역 터치로 닫기
        final closeButton = find.byIcon(Icons.close);
        if (closeButton.evaluate().isNotEmpty) {
          await tester.tap(closeButton);
        } else {
          // 바깥 영역 터치
          await tester.tapAt(Offset(100, 100));
        }
        await tester.pumpAndSettle();
      }
    });

    testWidgets('전체 플래시카드 학습 플로우', (WidgetTester tester) async {
      // Act
      app.main();
      await tester.pumpAndSettle();

      // 1. 플래시카드 탭 선택
      await tester.tap(find.text('플래시카드'));
      await tester.pumpAndSettle();

      // 2. 첫 카드 확인 및 내용 검증
      expect(find.byType(FlashcardWidget), findsOneWidget);

      // 첫 번째 단어가 영어 "hello"로 표시되는지 확인
      expect(find.text('hello'), findsOneWidget);
      expect(find.text('안녕하세요'), findsNothing);

      // 3. 카드 뒤집기 - 한국어 뜻 확인
      await tester.tap(find.byType(FlashcardWidget));
      await tester.pumpAndSettle();
      await tester.pump(Duration(milliseconds: 300)); // 애니메이션 대기

      // 뒷면 상태 확인
      expect(find.text('hello'), findsNothing);
      // "안녕하세요" 또는 "여보세요" 중 하나가 표시되어야 함
      final hasKoreanMeaning = find.text('안녕하세요').evaluate().isNotEmpty ||
                             find.text('여보세요').evaluate().isNotEmpty;
      expect(hasKoreanMeaning, true);

      // 4. 다음 카드로 이동
      final nextButton = find.text('다음');
      if (nextButton.evaluate().isNotEmpty) {
        await tester.tap(nextButton);
        await tester.pumpAndSettle();
        await tester.pump(Duration(milliseconds: 300)); // 카드 전환 애니메이션 대기

        // 5. 다음 카드 내용 확인 (두 번째 단어)
        // 다음 카드는 앞면(영어)으로 시작해야 함
        expect(find.text('hello'), findsNothing); // 첫 번째 단어는 보이지 않아야 함
        // 두 번째 단어의 내용을 확인 (words.json의 두 번째 단어는 "goodbye")
        expect(find.text('goodbye'), findsOneWidget);
        expect(find.text('안녕히 계세요'), findsNothing);

        // 6. 다음 카드에서도 뒤집기 동작 확인
        await tester.tap(find.byType(FlashcardWidget));
        await tester.pumpAndSettle();
        await tester.pump(Duration(milliseconds: 300));

        // 뒷면 상태 확인
        expect(find.text('goodbye'), findsNothing);
        // "goodbye"의 한국어 뜻 확인
        expect(find.text('안녕히 계세요'), findsOneWidget);
        expect(find.text('작별 인사'), findsNothing);
      }

      // 6. 이전 카드로 돌아가기
      final previousButton = find.text('이전');
      if (previousButton.evaluate().isNotEmpty) {
        await tester.tap(previousButton);
        await tester.pumpAndSettle();
      }
    });

    testWidgets('Provider 상태 변경 및 UI 반영 테스트', (WidgetTester tester) async {
      // Act
      app.main();
      await tester.pumpAndSettle();

      // 플래시카드 탭으로 이동
      await tester.tap(find.text('플래시카드'));
      await tester.pumpAndSettle();

      // Provider 상태 확인
      await tester.runAsync(() async {
        final context = tester.element(find.byType(FlashcardScreen));
        final flashcardProvider = context.read<FlashcardProvider>();
        final tabProvider = context.read<TabProvider>();

        expect(flashcardProvider, isNotNull);
        expect(tabProvider, isNotNull);
        expect(tabProvider.isFlashcardTab, true);
      });

      // 탭 변경 후 다른 화면으로 이동
      await tester.tap(find.text('홈'));
      await tester.pumpAndSettle();

      // 다시 플래시카드 탭으로 복귀
      await tester.tap(find.text('플래시카드'));
      await tester.pumpAndSettle();
    });

    testWidgets('카드 경계 처리 테스트', (WidgetTester tester) async {
      // Act
      app.main();
      await tester.pumpAndSettle();

      // 플래시카드 탭으로 이동
      await tester.tap(find.text('플래시카드'));
      await tester.pumpAndSettle();

      // 첫 카드에서 이전 버튼 시도 (동작하지 않아야 함)
      final previousButton = find.text('이전');
      if (previousButton.evaluate().isNotEmpty) {
        await tester.tap(previousButton);
        await tester.pumpAndSettle();

        // 여전히 첫 카드가 표시되어야 함
        expect(find.byType(FlashcardWidget), findsOneWidget);
      }

      // 마지막 카드로 이동 후 다음 버튼 시도
      // (실제 구현에 따라 이 테스트는 수정 필요)
    });

    testWidgets('플래시카드 화면 성능 및 안정성', (WidgetTester tester) async {
      // Act
      app.main();
      await tester.pumpAndSettle();

      // 플래시카드 탭으로 이동
      await tester.tap(find.text('플래시카드'));
      await tester.pumpAndSettle();

      final stopwatch = Stopwatch()..start();

      // 연속적인 카드 전환 (10번)
      for (int i = 0; i < 10; i++) {
        // 카드 뒤집기
        await tester.tap(find.byType(FlashcardWidget));
        await tester.pump(Duration(milliseconds: 100));

        // 다음 카드
        final nextButton = find.text('다음');
        if (nextButton.evaluate().isNotEmpty) {
          await tester.tap(nextButton);
          await tester.pump(Duration(milliseconds: 100));
        }
      }

      stopwatch.stop();

      // 성능 검증 (10번 연산이 3초 이내에 완료되어야 함)
      expect(stopwatch.elapsedMilliseconds, lessThan(3000));
    });

    testWidgets('다양한 화면 크기에서의 플래시카드 동작', (WidgetTester tester) async {
      // 작은 화면 크기 테스트
      await tester.binding.setSurfaceSize(Size(300, 600));

      app.main();
      await tester.pumpAndSettle();

      await tester.tap(find.text('플래시카드'));
      await tester.pumpAndSettle();

      expect(find.byType(FlashcardWidget), findsOneWidget);

      // 큰 화면 크기 테스트
      await tester.binding.setSurfaceSize(Size(800, 1200));

      await tester.pumpAndSettle();
      expect(find.byType(FlashcardWidget), findsOneWidget);

      // 기본 화면 크기 복원
      await tester.binding.setSurfaceSize(null);
    });
  });
}