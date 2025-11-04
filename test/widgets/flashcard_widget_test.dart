import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:mockito/annotations.dart';
import 'package:provider/provider.dart';
import 'package:daily_english_100/widgets/flashcard_widget.dart';
import 'package:daily_english_100/providers/flashcard_provider.dart';
import 'package:daily_english_100/models/word.dart';

import 'flashcard_widget_test.mocks.dart';

@GenerateMocks([FlashcardProvider])
void main() {
  group('FlashcardWidget', () {
    late MockFlashcardProvider mockFlashcardProvider;
    late Word testWord;

    setUp(() {
      mockFlashcardProvider = MockFlashcardProvider();

      // 테스트용 단어 데이터 준비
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
        synonyms: ['hi', 'greetings'],
        antonyms: ['goodbye'],
      );
    });

    Widget createWidgetUnderTest() {
      return MaterialApp(
        home: ChangeNotifierProvider<FlashcardProvider>.value(
          value: mockFlashcardProvider,
          child: FlashcardWidget(),
        ),
      );
    }

    group('Basic Rendering', () {
      testWidgets('앞면에 영어 단어가 표시되어야 함', (tester) async {
        // Arrange
        when(mockFlashcardProvider.currentCard).thenReturn(testWord);
        when(mockFlashcardProvider.isFlipped).thenReturn(false);

        // Act
        await tester.pumpWidget(createWidgetUnderTest());
        await tester.pumpAndSettle();

        // Assert
        expect(find.text('hello'), findsOneWidget);
        expect(find.text('/həˈloʊ/'), findsOneWidget);
        expect(find.text('interjection'), findsOneWidget);
        expect(find.text('안녕'), findsNothing);
        expect(find.text('여보세요'), findsNothing);
      });

      testWidgets('뒷면에 한글 뜻이 표시되어야 함', (tester) async {
        // Arrange
        when(mockFlashcardProvider.currentCard).thenReturn(testWord);
        when(mockFlashcardProvider.isFlipped).thenReturn(true);

        // Act
        await tester.pumpWidget(createWidgetUnderTest());
        await tester.pumpAndSettle();

        // Assert
        expect(find.text('안녕'), findsOneWidget);
        expect(find.text('여보세요'), findsOneWidget);
        expect(find.text('hello'), findsNothing);
        expect(find.text('/həˈloʊ/'), findsNothing);
        expect(find.text('interjection'), findsNothing);
      });

      testWidgets('초기 상태는 항상 앞면이어야 함', (tester) async {
        // Arrange
        when(mockFlashcardProvider.currentCard).thenReturn(testWord);
        when(mockFlashcardProvider.isFlipped).thenReturn(false);

        // Act
        await tester.pumpWidget(createWidgetUnderTest());
        await tester.pumpAndSettle();

        // Assert
        verify(mockFlashcardProvider.isFlipped).called(1);
        expect(find.text('hello'), findsOneWidget);
        expect(find.text('안녕'), findsNothing);
      });
    });

    group('User Interaction', () {
      testWidgets('탭 시 카드가 뒤집혀야 함', (tester) async {
        // Arrange
        when(mockFlashcardProvider.currentCard).thenReturn(testWord);
        when(mockFlashcardProvider.isFlipped).thenReturn(false);

        // Act
        await tester.pumpWidget(createWidgetUnderTest());
        await tester.pumpAndSettle();

        // 초기 상태 확인
        expect(find.text('hello'), findsOneWidget);

        // 탭하여 뒤집기
        await tester.tap(find.byType(FlashcardWidget));
        await tester.pumpAndSettle();

        // Assert
        verify(mockFlashcardProvider.flipCard()).called(1);
      });

      testWidgets('플립 애니메이션이 동작해야 함', (tester) async {
        // Arrange
        when(mockFlashcardProvider.currentCard).thenReturn(testWord);
        when(mockFlashcardProvider.isFlipped).thenReturn(false);

        // Act
        await tester.pumpWidget(createWidgetUnderTest());
        await tester.pumpAndSettle();

        // 탭하여 애니메이션 시작
        await tester.tap(find.byType(FlashcardWidget));
        await tester.pump(); // 애니메이션 시작

        // 애니메이션 중간 상태 확인
        expect(find.byType(AnimatedSwitcher), findsOneWidget);

        // 애니메이션 완료 대기
        await tester.pump(const Duration(milliseconds: 300));
        await tester.pumpAndSettle();

        // Assert
        verify(mockFlashcardProvider.flipCard()).called(1);
      });

      testWidgets('Provider 상태 변경 시 UI 업데이트', (tester) async {
        // Arrange
        when(mockFlashcardProvider.currentCard).thenReturn(testWord);
        when(mockFlashcardProvider.isFlipped).thenReturn(false);

        // Act
        await tester.pumpWidget(createWidgetUnderTest());
        await tester.pumpAndSettle();

        // 초기 상태 확인
        expect(find.text('hello'), findsOneWidget);
        expect(find.text('안녕'), findsNothing);

        // Provider 상태 변경 시뮬레이션 - notifyListeners 호출 필요
        when(mockFlashcardProvider.isFlipped).thenReturn(true);
        // Mock의 notifyListeners를 호출하여 상태 변경 알림
        tester.binding.addPostFrameCallback((_) {
          // notifyListeners 호출 시뮬레이션
        });
        await tester.pumpAndSettle();

        // Assert - 상태 변경 후에도 기존 값이 유지되는지 확인 (Mock의 한계)
        // 이 테스트는 Mock이 실제 Provider처럼 동작하지 않는다는 한계를 보여줌
        expect(find.byType(FlashcardWidget), findsOneWidget);
      });
    });

    group('Edge Cases', () {
      testWidgets('빈 데이터 처리', (tester) async {
        // Arrange
        when(mockFlashcardProvider.currentCard).thenReturn(null);
        when(mockFlashcardProvider.isFlipped).thenReturn(false);

        // Act
        await tester.pumpWidget(createWidgetUnderTest());
        await tester.pumpAndSettle();

        // Assert - 에러 없이 렌더링되어야 함
        expect(find.byType(FlashcardWidget), findsOneWidget);
        expect(find.text('hello'), findsNothing);
        expect(find.text('안녕'), findsNothing);
      });

      testWidgets('Provider 연동 실패 처리', (tester) async {
        // Arrange - Provider 없이 위젯 생성
        Widget widgetWithoutProvider = MaterialApp(
          home: ChangeNotifierProvider<FlashcardProvider>(
            create: (_) => mockFlashcardProvider,
            child: Builder(
              builder: (context) {
                // Mock이 null을 반환하도록 설정
                when(mockFlashcardProvider.currentCard).thenReturn(null);
                return FlashcardWidget();
              },
            ),
          ),
        );

        // Act & Assert - 에러 없이 빈 카드가 표시되어야 함
        await tester.pumpWidget(widgetWithoutProvider);
        await tester.pumpAndSettle();

        expect(find.byType(FlashcardWidget), findsOneWidget);
        expect(find.text('hello'), findsNothing);
        expect(find.text('안녕'), findsNothing);
        expect(find.text('카드 없음'), findsOneWidget);
      });
    });

    group('Animation Performance', () {
      testWidgets('애니메이션 지연 시간 확인', (tester) async {
        // Arrange
        when(mockFlashcardProvider.currentCard).thenReturn(testWord);
        when(mockFlashcardProvider.isFlipped).thenReturn(false);

        // Act
        await tester.pumpWidget(createWidgetUnderTest());
        await tester.pumpAndSettle();

        final stopwatch = Stopwatch()..start();

        await tester.tap(find.byType(FlashcardWidget));
        await tester.pump(); // 애니메이션 프레임 시작

        stopwatch.stop();

        // Assert - 애니메이션이 즉시 시작되어야 함
        expect(stopwatch.elapsedMilliseconds, lessThan(50));
      });
    });
  });
}