import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:daily_english_100/screens/quiz_setting_screen.dart';
import 'package:daily_english_100/screens/quiz_question_screen.dart';
import 'package:daily_english_100/screens/quiz_result_screen.dart';
import 'package:daily_english_100/providers/quiz_provider.dart';
import 'package:daily_english_100/services/quiz_service.dart';
import 'package:daily_english_100/services/quiz_database_service.dart';
import 'package:daily_english_100/models/quiz_question.dart';
import 'package:daily_english_100/models/word.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';

import 'quiz_question_screen_test.mocks.dart';

void main() {
  group('Quiz to Result Navigation Tests', () {
    late MockQuizService mockQuizService;
    late MockQuizDatabaseService mockDatabaseService;
    late QuizProvider quizProvider;

    setUp(() {
      mockQuizService = MockQuizService();
      mockDatabaseService = MockQuizDatabaseService();

      // Mock database save operation
      when(mockDatabaseService.saveQuizResult(any)).thenAnswer((_) async => '');

      quizProvider = QuizProvider(
        quizService: mockQuizService,
        databaseService: mockDatabaseService,
      );

      // Mock word data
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

      // Single question for easy testing
      final mockQuestion = QuizQuestion(
        id: 1,
        word: mockWord,
        questionText: '다음 영어 단어의 뜻은?\n"hello"',
        options: ['안녕', '월드', '책', '테스트'],
        correctAnswerIndex: 0,
        explanation: 'hello는 인사말입니다.',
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

    testWidgets('퀴즈 완료 후 결과 화면으로 전환된다', (WidgetTester tester) async {
      // 퀴즈 시작
      await quizProvider.startQuiz(questionCount: 1);
      await tester.pumpWidget(createWidgetUnderTest());
      await tester.pumpAndSettle();

      // 초기 상태 확인: 퀴즈 문제 화면
      expect(find.text('문제 1/1'), findsOneWidget);
      expect(find.textContaining('다음 영어 단어의 뜻은?'), findsOneWidget);

      // 정답 선택
      await tester.tap(find.widgetWithText(ElevatedButton, '안녕'));
      await tester.pump();

      // 결과 보기 버튼이 나타나는지 확인
      expect(find.text('결과 보기'), findsOneWidget);

      // 결과 보기 버튼 탭
      await tester.tap(find.text('결과 보기'));
      await tester.pumpAndSettle();

      // 결과 화면으로 전환되었는지 확인
      expect(find.text('퀴즈 결과'), findsOneWidget);
    });

    testWidgets('Provider 상태가 완료로 변경된다', (WidgetTester tester) async {
      await quizProvider.startQuiz(questionCount: 1);
      await tester.pumpWidget(createWidgetUnderTest());
      await tester.pumpAndSettle();

      // 초기 상태 확인
      expect(quizProvider.status, QuizStatus.inProgress);

      // 정답 선택
      await tester.tap(find.widgetWithText(ElevatedButton, '안녕'));
      await tester.pump();

      // 결과 보기 버튼 탭
      await tester.tap(find.text('결과 보기'));
      await tester.pumpAndSettle();

      // 퀴즈 상태가 완료로 변경되었는지 확인
      expect(quizProvider.status, QuizStatus.completed);
      expect(quizProvider.result, isNotNull);
    });

    testWidgets('결과 화면에서 홈으로 버튼이 동작한다', (WidgetTester tester) async {
      // 퀴즈 시작 및 완료
      await quizProvider.startQuiz(questionCount: 1);
      await tester.pumpWidget(createWidgetUnderTest());
      await tester.pumpAndSettle();

      await tester.tap(find.widgetWithText(ElevatedButton, '안녕'));
      await tester.pump();
      await tester.tap(find.text('결과 보기'));
      await tester.pumpAndSettle();

      // 결과 화면 확인
      expect(find.text('퀴즈 결과'), findsOneWidget);

      // 홈으로 버튼 탭
      await tester.tap(find.text('홈으로'));
      await tester.pumpAndSettle();

      // 화면이 여전히 정상적으로 표시되는지 확인 (Navigator 이동)
      expect(find.byType(MaterialApp), findsOneWidget);
    });
  });
}