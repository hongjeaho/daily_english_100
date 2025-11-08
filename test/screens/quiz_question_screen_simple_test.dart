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

import 'quiz_question_screen_test.mocks.dart';

void main() {
  group('QuizQuestionScreen Simple Tests', () {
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
        ],
        synonyms: ['hi', 'hey'],
        antonyms: ['goodbye'],
      );

      mockQuestions = [
        QuizQuestion(
          id: 1,
          word: mockWord,
          questionText: '다음 영어 단어의 뜻은?\n"hello"',
          options: ['안녕', '월드', '책', '테스트'],
          correctAnswerIndex: 0,
          explanation: 'hello는 인사말입니다.',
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

    testWidgets('화면이 정상적으로 렌더링된다', (WidgetTester tester) async {
      // 퀴즈 시작
      await quizProvider.startQuiz(questionCount: 1);
      await tester.pumpWidget(createWidgetUnderTest());
      await tester.pumpAndSettle();

      // 기본 UI 요소 확인
      expect(find.text('문제 1/1'), findsOneWidget);
      expect(find.text('00:00'), findsOneWidget);
      expect(find.textContaining('다음 영어 단어의 뜻은?'), findsOneWidget);
      expect(find.byType(ElevatedButton), findsAtLeastNWidgets(4));
    });

    testWidgets('선택지 버튼이 올바르게 표시된다', (WidgetTester tester) async {
      await quizProvider.startQuiz(questionCount: 1);
      await tester.pumpWidget(createWidgetUnderTest());
      await tester.pumpAndSettle();

      // 모든 선택지가 표시되는지 확인
      expect(find.widgetWithText(ElevatedButton, '안녕'), findsOneWidget);
      expect(find.widgetWithText(ElevatedButton, '월드'), findsOneWidget);
      expect(find.widgetWithText(ElevatedButton, '책'), findsOneWidget);
      expect(find.widgetWithText(ElevatedButton, '테스트'), findsOneWidget);
    });

    testWidgets('선택지 버튼을 탭할 수 있다', (WidgetTester tester) async {
      await quizProvider.startQuiz(questionCount: 1);
      await tester.pumpWidget(createWidgetUnderTest());
      await tester.pumpAndSettle();

      // 정답 버튼이 있는지 확인
      final answerButton = find.widgetWithText(ElevatedButton, '안녕');
      expect(answerButton, findsOneWidget);

      // 버튼 탭 가능한지 확인 (예외 발생 없이 탭되는지)
      await tester.tap(answerButton);
      await tester.pump();

      // 탭이 성공적으로 완료되었는지 확인 (화면이 크래시되지 않음)
      expect(find.byType(MaterialApp), findsOneWidget);
    });

    testWidgets('Provider와 올바르게 연동된다', (WidgetTester tester) async {
      await quizProvider.startQuiz(questionCount: 1);
      await tester.pumpWidget(createWidgetUnderTest());
      await tester.pumpAndSettle();

      // 초기 상태 확인
      expect(quizProvider.status, QuizStatus.inProgress);
      expect(quizProvider.currentQuestionIndex, 0);

      // 정답 선택
      await tester.tap(find.widgetWithText(ElevatedButton, '안녕'));
      await tester.pump();

      // Provider 상태 확인
      expect(quizProvider.userAnswers.isNotEmpty, true);
    });

    testWidgets('빈 문제 목록일 때 에러 화면이 표시된다', (WidgetTester tester) async {
      // Provider를 초기화하지 않은 상태에서 화면 렌더링
      await tester.pumpWidget(createWidgetUnderTest());
      await tester.pumpAndSettle();

      // 에러 화면이 표시되는지 확인
      expect(find.text('문제가 없습니다'), findsOneWidget);
    });
  });
}