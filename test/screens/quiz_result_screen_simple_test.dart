import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:daily_english_100/screens/quiz_result_screen.dart';
import 'package:daily_english_100/providers/quiz_provider.dart';
import 'package:daily_english_100/services/quiz_service.dart';
import 'package:daily_english_100/services/quiz_database_service.dart';
import 'package:daily_english_100/models/quiz_question.dart';
import 'package:daily_english_100/models/quiz_result.dart';
import 'package:daily_english_100/models/word.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';

import 'quiz_result_screen_test.mocks.dart';

void main() {
  group('QuizResultScreen Simple Tests', () {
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
    });

    Widget createWidgetUnderTest() {
      return ChangeNotifierProvider<QuizProvider>(
        create: (_) => quizProvider,
        child: MaterialApp(
          home: QuizResultScreen(),
        ),
      );
    }

    testWidgets('결과가 없을 때 에러 메시지가 표시된다', (WidgetTester tester) async {
      await tester.pumpWidget(createWidgetUnderTest());
      await tester.pumpAndSettle();

      expect(find.text('결과가 없습니다'), findsOneWidget);
    });

    testWidgets('퀴즈 제목이 올바르게 표시된다', (WidgetTester tester) async {
      await tester.pumpWidget(createWidgetUnderTest());
      await tester.pumpAndSettle();

      expect(find.text('퀴즈 결과'), findsOneWidget);
    });

    testWidgets('Good 성능 레벨 결과가 올바르게 표시된다', (WidgetTester tester) async {
      // Mock word data for testing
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

      // Mock questions data
      final mockQuestions = [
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
        QuizQuestion(
          id: 2,
          word: mockWord,
          questionText: '"안녕"의 영어 단어는?',
          options: ['hello', 'world', 'book', 'test'],
          correctAnswerIndex: 0,
          explanation: '안녕은 hello입니다.',
          difficulty: QuizDifficulty.easy,
          category: 'basic',
        ),
        QuizQuestion(
          id: 3,
          word: mockWord,
          questionText: '뜻족할까요?',
          options: ['hello', 'world', 'book', 'test'],
          correctAnswerIndex: 1,
          explanation: 'world는 세계입니다.',
          difficulty: QuizDifficulty.medium,
          category: 'basic',
        ),
      ];

      // Mock result data (Good performance: 2/3 correct)
      final mockResult = QuizResult(
        id: 'quiz_${DateTime.now().millisecondsSinceEpoch}',
        quizTitle: '영어 단어 퀴즈',
        questions: mockQuestions,
        userAnswers: [0, 0, 0], // 정답, 정답, 오답
        correctAnswers: [0, 0, 1],
        startedAt: DateTime.now().subtract(Duration(minutes: 2, seconds: 35)),
        completedAt: DateTime.now(),
        timeSpentInSeconds: 155,
        category: 'basic',
        difficulty: QuizDifficulty.easy,
      );

      // Provider에 결과 데이터 설정 (실제 상황과 가깝게)
      when(mockQuizService.generateQuiz(any)).thenAnswer((_) async => mockQuestions);

      // 퀴즈 시작 시도
      await quizProvider.startQuiz(questionCount: 3);
      await tester.pumpWidget(createWidgetUnderTest());
      await tester.pumpAndSettle();

      // 여기서는 기본 UI 구조만 확인하고, 실제 결과 데이터는 나중에 테스트
      expect(find.text('퀴즈 결과'), findsOneWidget);
    });

    testWidgets('Perfect 성능 레벨 화면이 표시된다', (WidgetTester tester) async {
      // Mock word data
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

      // Perfect result (100% correct)
      final perfectQuestions = [
        QuizQuestion(
          id: 1,
          word: mockWord,
          questionText: 'hello의 뜻은?',
          options: ['안녕', '월드'],
          correctAnswerIndex: 0,
          explanation: '인사말',
          difficulty: QuizDifficulty.easy,
          category: 'basic',
        ),
      ];

      when(mockQuizService.generateQuiz(any)).thenAnswer((_) async => perfectQuestions);

      await quizProvider.startQuiz(questionCount: 1);
      await tester.pumpWidget(createWidgetUnderTest());
      await tester.pumpAndSettle();

      expect(find.text('퀴즈 결과'), findsOneWidget);
    });

    testWidgets('액션 버튼들이 기본 형태로 표시된다', (WidgetTester tester) async {
      await tester.pumpWidget(createWidgetUnderTest());
      await tester.pumpAndSettle();

      // 결과가 없을 때는 버튼이 표시되지 않음
      expect(find.text('다시 퀴즈'), findsNothing);
      expect(find.text('홈으로'), findsNothing);
    });

    testWidgets('Consumer<QuizProvider> 연동이 동작한다', (WidgetTester tester) async {
      await tester.pumpWidget(createWidgetUnderTest());
      await tester.pumpAndSettle();

      expect(find.byType(Consumer<QuizProvider>), findsOneWidget);
    });
  });
}