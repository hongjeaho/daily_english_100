import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:daily_english_100/screens/quiz_setting_screen.dart';
import 'package:daily_english_100/screens/quiz_question_screen.dart';
import 'package:daily_english_100/providers/quiz_provider.dart';
import 'package:daily_english_100/models/quiz_question.dart';
import 'package:daily_english_100/models/word.dart';
import 'package:mockito/mockito.dart';

import 'quiz_question_screen_test.mocks.dart';

void main() {
  group('Quiz Navigation Tests', () {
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
          home: QuizSettingScreen(),
        ),
      );
    }

    testWidgets('퀴즈 설정 화면에서 시작 버튼 탭 후 문제 화면으로 전환', (WidgetTester tester) async {
      await tester.pumpWidget(createWidgetUnderTest());
      await tester.pumpAndSettle();

      // 퀴즈 설정 화면 확인
      expect(find.text('퀴즈 설정'), findsOneWidget);
      expect(find.text('퀴즈 시작'), findsOneWidget);

      // 퀴즈 시작 버튼 탭
      await tester.tap(find.text('퀴즈 시작'));
      await tester.pumpAndSettle();

      // 퀴즈 문제 화면으로 전환 확인
      expect(find.text('문제 1/1'), findsOneWidget);
      expect(find.textContaining('다음 영어 단어의 뜻은?'), findsOneWidget);
    });

    testWidgets('Navigation 연동 통합 테스트', (WidgetTester tester) async {
      await tester.pumpWidget(createWidgetUnderTest());
      await tester.pumpAndSettle();

      // 1. 퀴즈 설정 화면 확인
      expect(find.text('퀴즈 설정'), findsOneWidget);

      // 2. 퀴즈 시작
      await tester.tap(find.text('퀴즈 시작'));
      await tester.pumpAndSettle();

      // 3. 퀴즈 문제 화면 확인
      expect(find.text('문제 1/1'), findsOneWidget);
      expect(find.textContaining('다음 영어 단어의 뜻은?'), findsOneWidget);

      // 4. 선택지 확인
      expect(find.widgetWithText(ElevatedButton, '안녕'), findsOneWidget);
      expect(find.widgetWithText(ElevatedButton, '월드'), findsOneWidget);
      expect(find.widgetWithText(ElevatedButton, '책'), findsOneWidget);
      expect(find.widgetWithText(ElevatedButton, '테스트'), findsOneWidget);

      // 5. 정답 선택 가능한지 확인
      await tester.tap(find.widgetWithText(ElevatedButton, '안녕'));
      await tester.pump();

      // 선택 후에도 화면이 정상적으로 유지되는지 확인
      expect(find.byType(MaterialApp), findsOneWidget);
    });
  });
}