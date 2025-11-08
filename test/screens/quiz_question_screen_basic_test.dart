import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:daily_english_100/screens/quiz_question_screen.dart';
import 'package:daily_english_100/providers/quiz_provider.dart';
import 'package:daily_english_100/models/quiz_question.dart';
import 'package:daily_english_100/models/word.dart';
import 'package:mockito/mockito.dart';

import 'quiz_question_screen_test.mocks.dart';

void main() {
  group('QuizQuestionScreen Basic Tests', () {
    late MockQuizService mockQuizService;
    late MockQuizDatabaseService mockDatabaseService;
    late QuizProvider quizProvider;

    setUp(() {
      mockQuizService = MockQuizService();
      mockDatabaseService = MockQuizDatabaseService();
      quizProvider = QuizProvider(
        quizService: mockQuizService,
        databaseService: mockDatabaseService,
      );

      final mockWord = Word(
        id: 1,
        english: 'hello',
        pronunciation: '/həˈloʊ/',
        meanings: ['안녕'],
        partOfSpeech: 'interjection',
        examples: [],
        synonyms: [],
        antonyms: [],
      );

      final mockQuestion = QuizQuestion(
        id: 1,
        word: mockWord,
        questionText: 'hello의 뜻은?',
        options: ['안녕', '월드'],
        correctAnswerIndex: 0,
        explanation: '인사말',
        difficulty: QuizDifficulty.easy,
        category: 'basic',
      );

      when(mockQuizService.generateQuiz(any)).thenAnswer((_) async => [mockQuestion]);
    });

    Widget createWidgetUnderTest() {
      return ChangeNotifierProvider<QuizProvider>(
        create: (_) => quizProvider,
        child: MaterialApp(
          home: const QuizQuestionScreen(),
        ),
      );
    }

    testWidgets('퀴즈 화면 기본 동작 확인', (WidgetTester tester) async {
      await quizProvider.startQuiz(questionCount: 1);
      await tester.pumpWidget(createWidgetUnderTest());
      await tester.pumpAndSettle();

      expect(find.text('문제 1/1'), findsOneWidget);
      expect(find.textContaining('hello의 뜻은?'), findsOneWidget);
      expect(find.widgetWithText(ElevatedButton, '안녕'), findsOneWidget);
      expect(find.widgetWithText(ElevatedButton, '월드'), findsOneWidget);
    });

    testWidgets('정답 선택 후 피드백 표시', (WidgetTester tester) async {
      await quizProvider.startQuiz(questionCount: 1);
      await tester.pumpWidget(createWidgetUnderTest());
      await tester.pumpAndSettle();

      // 정답 선택
      await tester.tap(find.widgetWithText(ElevatedButton, '안녕'));
      await tester.pump();

      // 피드백 확인
      expect(find.text('정답입니다!'), findsOneWidget);

      // 결과 보기 버튼 확인 (마지막 문제이므로)
      expect(find.text('결과 보기'), findsOneWidget);
    });
  });
}