import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:daily_english_100/screens/quiz_question_screen.dart';
import 'package:daily_english_100/providers/quiz_provider.dart';
import 'package:daily_english_100/services/quiz_service.dart';
import 'package:daily_english_100/services/quiz_database_service.dart';
import 'package:daily_english_100/models/quiz_question.dart';
import 'package:daily_english_100/models/word.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';

// Generate mocks
@GenerateMocks([QuizService, QuizDatabaseService])
import 'quiz_question_screen_test.mocks.dart';

void main() {
  group('QuizQuestionScreen Widget Tests', () {
    late MockQuizService mockQuizService;
    late MockQuizDatabaseService mockDatabaseService;
    late QuizProvider quizProvider;
    late List<QuizQuestion> mockQuestions;

    setUp(() {
      mockQuizService = MockQuizService();
      mockDatabaseService = MockQuizDatabaseService();
      quizProvider = QuizProvider(
        quizService: mockQuizService,
        databaseService: mockDatabaseService,
      );

      // Mock questions data for testing
      final mockWord = Word(
        id: 1,
        english: 'hello',
        pronunciation: '/həˈloʊ/',
        meanings: ['안녕', '여보세요'],
        partOfSpeech: 'interjection',
        examples: [
          {'en': 'Hello, how are you?', 'ko': '안녕하세요, 어떻게 지내세요?'},
          {'en': 'Hello everyone!', 'ko': '여러분 안녕하세요!'},
        ],
        synonyms: ['hi', 'hey'],
        antonyms: ['goodbye'],
      );

      mockQuestions = [
        QuizQuestion(
          id: 1,
          word: mockWord,
          questionText: '다음 영어 단어의 뜻은 무엇일까요?\n\n"hello"',
          options: ['hello', 'world', 'book', 'test'],
          correctAnswerIndex: 0,
          explanation: 'hello는 인사할 때 사용하는 가장 기본적인 영어 표현입니다.',
          difficulty: QuizDifficulty.easy,
          category: 'basic',
        ),
        QuizQuestion(
          id: 2,
          word: mockWord,
          questionText: '다음 중 "안녕"을 의미하는 영어 단어는?\n\n"안녕"',
          options: ['goodbye', 'hello', 'morning', 'evening'],
          correctAnswerIndex: 1,
          explanation: 'hello는 한국어 "안녕"에 해당하는 영어 인사말입니다.',
          difficulty: QuizDifficulty.easy,
          category: 'basic',
        ),
      ];

      // Mock quiz service to return our test questions
      when(mockQuizService.generateQuiz(any)).thenAnswer((_) async => mockQuestions);
    });

    Widget createWidgetUnderTest() {
      return ChangeNotifierProvider<QuizProvider>(
        create: (_) => quizProvider,
        child: MaterialApp(
          home: QuizQuestionScreen(),
        ),
      );
    }

    Future<void> setupQuiz(WidgetTester tester) async {
      // Start the quiz first
      await quizProvider.startQuiz(questionCount: 2);
      await tester.pumpWidget(createWidgetUnderTest());
      await tester.pumpAndSettle();
    }

    testWidgets('기본 UI 요소들이 올바르게 표시된다', (WidgetTester tester) async {
      await setupQuiz(tester);

      // 문제 번호 확인
      expect(find.text('문제 1/2'), findsOneWidget);

      // 문제 텍스트 영역 확인
      expect(find.textContaining('다음 영어 단어의 뜻은 무엇일까요?'), findsOneWidget);

      // 4개 선택지 버튼 확인
      expect(find.byType(ElevatedButton), findsAtLeastNWidgets(4));
    });

    testWidgets('타이머가 표시된다', (WidgetTester tester) async {
      await setupQuiz(tester);

      // 타이머 텍스트 확인 (00:00 형식)
      expect(find.text('00:00'), findsOneWidget);
    });

    testWidgets('선택지 버튼에 올바른 텍스트가 표시된다', (WidgetTester tester) async {
      await setupQuiz(tester);

      // 첫 번째 문제의 선택지 확인
      expect(find.text('hello'), findsOneWidget);
      expect(find.text('world'), findsOneWidget);
      expect(find.text('book'), findsOneWidget);
      expect(find.text('test'), findsOneWidget);
    });

    testWidgets('선택지 버튼을 탭할 수 있다', (WidgetTester tester) async {
      await setupQuiz(tester);

      // 첫 번째 선택지 버튼 탭
      final firstButton = find.widgetWithText(ElevatedButton, 'hello');
      expect(firstButton, findsOneWidget);

      await tester.tap(firstButton);
      await tester.pump();

      // 선택이 반영되었는지 확인 (버튼 상태 변경)
      expect(firstButton, findsOneWidget);
    });

    testWidgets('정답 선택 후 피드백이 표시된다', (WidgetTester tester) async {
      await setupQuiz(tester);

      // 정답 선택 (첫 번째 선택지가 정답)
      await tester.tap(find.widgetWithText(ElevatedButton, 'hello'));
      await tester.pump();

      // 정답 피드백 확인
      expect(find.text('정답입니다!'), findsOneWidget);
      expect(find.textContaining('hello는 인사할 때 사용하는 가장 기본적인 영어 표현입니다'), findsOneWidget);
    });

    testWidgets('오답 선택 후 피드백이 표시된다', (WidgetTester tester) async {
      await setupQuiz(tester);

      // 오답 선택 (두 번째 선택지)
      await tester.tap(find.widgetWithText(ElevatedButton, 'world'));
      await tester.pump();

      // 오답 피드백 확인
      expect(find.text('오답입니다!'), findsOneWidget);
      expect(find.text('정답: hello'), findsOneWidget);
    });

    testWidgets('선택 후 다음 문제 버튼이 표시된다', (WidgetTester tester) async {
      await setupQuiz(tester);

      // 선택지 버튼 탭 전에는 다음 문제 버튼이 없음
      expect(find.text('다음 문제'), findsNothing);

      // 정답 선택
      await tester.tap(find.widgetWithText(ElevatedButton, 'hello'));
      await tester.pump();

      // 다음 문제 버튼이 표시됨
      expect(find.text('다음 문제'), findsOneWidget);
    });

    testWidgets('다음 문제 버튼으로 문제를 이동할 수 있다', (WidgetTester tester) async {
      await setupQuiz(tester);

      // 첫 번째 문제에서 정답 선택
      await tester.tap(find.widgetWithText(ElevatedButton, 'hello'));
      await tester.pump();

      // 다음 문제 버튼 탭
      await tester.tap(find.widgetWithText(ElevatedButton, '다음 문제'));
      await tester.pump();

      // 두 번째 문제로 이동 확인
      expect(find.text('문제 2/2'), findsOneWidget);
      expect(find.textContaining('안녕'), findsOneWidget);
    });

    testWidgets('마지막 문제에서 결과 보기 버튼이 표시된다', (WidgetTester tester) async {
      await setupQuiz(tester);

      // 첫 번째 문제 정답 선택 및 다음 문제로 이동
      await tester.tap(find.widgetWithText(ElevatedButton, 'hello'));
      await tester.pump();
      await tester.tap(find.widgetWithText(ElevatedButton, '다음 문제'));
      await tester.pump();

      // 두 번째 문제 정답 선택
      await tester.tap(find.widgetWithText(ElevatedButton, 'hello'));
      await tester.pump();

      // 마지막 문제이므로 "결과 보기" 버튼 표시
      expect(find.text('결과 보기'), findsOneWidget);
      expect(find.text('다음 문제'), findsNothing);
    });

    testWidgets('Provider 상태가 올바르게 연동된다', (WidgetTester tester) async {
      await setupQuiz(tester);

      // 초기 상태 확인
      expect(quizProvider.currentQuestionIndex, 0);
      expect(quizProvider.status, QuizStatus.inProgress);

      // 정답 선택
      await tester.tap(find.widgetWithText(ElevatedButton, 'hello'));
      await tester.pump();

      // Provider 상태 업데이트 확인 - answerQuestion이 자동으로 다음 문제로 넘어감
      // 첫 번째 문제의 답변이 기록되었는지 확인
      expect(quizProvider.userAnswers.isNotEmpty, true);
    });

    testWidgets('빈 문제 목록일 때 에러 화면이 표시된다', (WidgetTester tester) async {
      // 빈 퀴즈 시작
      await quizProvider.startQuiz(questionCount: 0);
      await tester.pumpWidget(createWidgetUnderTest());
      await tester.pumpAndSettle();

      // 에러 메시지 또는 빈 상태 표시 확인
      expect(find.text('문제가 없습니다'), findsOneWidget);
    });
  });
}