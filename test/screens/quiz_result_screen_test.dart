import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:daily_english_100/screens/quiz_result_screen.dart';
import 'package:daily_english_100/providers/quiz_provider.dart';
import 'package:daily_english_100/services/quiz_service.dart';
import 'package:daily_english_100/models/quiz_question.dart';
import 'package:daily_english_100/models/quiz_result.dart';
import 'package:daily_english_100/models/word.dart';
import 'package:daily_english_100/models/quiz_question.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';

// Generate mocks
@GenerateMocks([QuizService])
import 'quiz_result_screen_test.mocks.dart';

void main() {
  group('QuizResultScreen Widget Tests', () {
    late MockQuizService mockQuizService;
    late QuizProvider quizProvider;
    late QuizResult mockResult;

    setUp(() {
      mockQuizService = MockQuizService();
      quizProvider = QuizProvider(quizService: mockQuizService);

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

      // Mock result data
      mockResult = QuizResult(
        id: 'quiz_${DateTime.now().millisecondsSinceEpoch}',
        quizTitle: '영어 단어 퀴즈',
        questions: mockQuestions,
        userAnswers: [0, 1, 0], // 정답, 정답, 오답
        correctAnswers: [0, 0, 1],
        startedAt: DateTime.now().subtract(Duration(minutes: 2, seconds: 35)),
        completedAt: DateTime.now(),
        timeSpentInSeconds: 155,
        category: 'basic',
        difficulty: QuizDifficulty.easy,
      );

      // Setup quiz provider with completed state
      quizProvider.status = QuizStatus.completed;
      quizProvider.result = mockResult;
    });

    Widget createWidgetUnderTest() {
      return ChangeNotifierProvider<QuizProvider>(
        create: (_) => quizProvider,
        child: MaterialApp(
          home: QuizResultScreen(),
        ),
      );
    }

    testWidgets('기본 결과 정보가 올바르게 표시된다', (WidgetTester tester) async {
      await tester.pumpWidget(createWidgetUnderTest());
      await tester.pumpAndSettle();

      // 제목 확인
      expect(find.text('퀴즈 결과'), findsOneWidget);

      // 점수 확인 (2/3 = 67점)
      expect(find.text('67점'), findsOneWidget);

      // 정답률 확인
      expect(find.text('정답률: 66.7%'), findsOneWidget);

      // 소요 시간 확인
      expect(find.text('02:35'), findsOneWidget);

      // 성능 레벨 확인 (Good)
      expect(find.text('Good'), findsOneWidget);
    });

    testWidgets('Perfect 성능 레벨 UI가 올바르게 표시된다', (WidgetTester tester) async {
      // Perfect 레벨 결과 생성 (3/3 정답)
      final perfectResult = QuizResult(
        id: 'quiz_perfect',
        quizTitle: '영어 단어 퀴즈',
        questions: mockQuestions.take(3),
        userAnswers: [0, 0, 0],
        correctAnswers: [0, 0, 0],
        startedAt: DateTime.now().subtract(Duration(minutes: 1)),
        completedAt: DateTime.now(),
        timeSpentInSeconds: 60,
        category: 'basic',
        difficulty: QuizDifficulty.easy,
      );

      quizProvider.result = perfectResult;
      await tester.pumpWidget(createWidgetUnderTest());
      await tester.pumpAndSettle();

      // Perfect 관련 UI 확인
      expect(find.text('100점'), findsOneWidget);
      expect(find.text('정답률: 100%'), findsOneWidget);
      expect(find.text('Perfect'), findsOneWidget);

      // Perfect 색상 확인
      final appBar = tester.widget<AppBar>(find.byType(AppBar));
      expect(appBar.backgroundColor, Colors.green.shade100);
    });

    testWidgets('Poor 성능 레벨 UI가 올바르게 표시된다', (WidgetTester tester) async {
      // Poor 레벨 결과 생성 (1/3 정답)
      final poorResult = QuizResult(
        id: 'quiz_poor',
        quizTitle: '영어 단어 퀴즈',
        questions: mockQuestions.take(3),
        userAnswers: [1, 2, 1],
        correctAnswers: [0, 0, 1],
        startedAt: DateTime.now().subtract(Duration(minutes: 3)),
        completedAt: DateTime.now(),
        timeSpentInSeconds: 180,
        category: 'basic',
        difficulty: QuizDifficulty.hard,
      );

      quizProvider.result = poorResult;
      await tester.pumpWidget(createWidgetUnderTest());
      await tester.pumpAndSettle();

      // Poor 관련 UI 확인
      expect(find.text('33점'), findsOneWidget);
      expect(find.text('정답률: 33.3%'), findsOneWidget);
      expect(find.text('Poor'), findsOneWidget);

      // Poor 색상 확인
      final appBar = tester.widget<AppBar>(find.byType(AppBar));
      expect(appBar.backgroundColor, Colors.red.shade100);
    });

    testWidgets('Average 성능 레벨 UI가 올바르게 표시된다', (WidgetTester tester) async {
      // Average 레벨 결과 생성 (2/3 정답)
      final averageResult = QuizResult(
        id: 'quiz_average',
        quizTitle: '영어 단어 퀴즈',
        questions: mockQuestions.take(3),
        userAnswers: [0, 0, 1],
        correctAnswers: [0, 0, 1],
        startedAt: DateTime.now().subtract(Duration(minutes: 2)),
        completedAt: DateTime.now(),
        timeSpentInSeconds: 120,
        category: 'basic',
        difficulty: QuizDifficulty.medium,
      );

      quizProvider.result = averageResult;
      await tester.pumpWidget(createWidgetUnderTest());
      await tester.pumpAndSettle();

      // Average 관련 UI 확인
      expect(find.text('67점'), findsOneWidget);
      expect(find.text('정답률: 66.7%'), findsOneWidget);
      expect(find.text('Average'), findsOneWidget);

      // Average 색상 확인
      final appBar = tester.widget<AppBar>(find.byType(AppBar));
      expect(appBar.backgroundColor, Colors.orange.shade100);
    });

    testWidgets('액션 버튼들이 올바르게 표시된다', (WidgetTester tester) async {
      await tester.pumpWidget(createWidgetUnderTest());
      await tester.pumpAndSettle();

      // 버튼 텍스트 확인
      expect(find.text('다시 퀴즈'), findsOneWidget);
      expect(find.text('홈으로'), findsOneWidget);

      // 버튼이 눌릴 수 있는지 확인
      expect(find.byType(ElevatedButton), findsAtLeastNWidgets(2));
    });

    testWidgets('상세 통계 정보가 올바르게 표시된다', (WidgetTester tester) async {
      await tester.pumpWidget(createWidgetUnderTest());
      await tester.pumpAndSettle();

      // 전체 문제 수 확인
      expect(find.text('전체 문제: 3'), findsOneWidget);

      // 정답/오답 개수 확인
      expect(find.text('정답: 2'), findsOneWidget);
      expect(find.text('오답: 1'), findsOneWidget);
    });

    testWidgets('액션 버튼 기능이 동작한다', (WidgetTester tester) async {
      await tester.pumpWidget(createWidgetUnderTest());
      await tester.pumpAndSettle();

      // 홈으로 버튼 탭
      await tester.tap(find.text('홈으로'));
      await tester.pump();

      // 화면이 여전히 표시되는지 확인 (Provider 상태가 유지됨)
      expect(find.text('퀴즈 결과'), findsOneWidget);
    });

    testWidgets('Provider 연동이 올바르게 동작한다', (WidgetTester tester) async {
      await tester.pumpWidget(createWidgetUnderTest());
      await tester.pumpAndSettle();

      // Provider 상태 확인
      expect(quizProvider.status, QuizStatus.completed);
      expect(quizProvider.result, isNotNull);
      expect(quizProvider.result!.quizTitle, '영어 단어 퀴즈');
    });
  });
}

// Provider 상태를 테스트할 수 있도록 추가 헬퍼 메서드
extension QuizProviderTestExtension on QuizProvider {
  set status(QuizStatus status) {
    // 테스트용 상태 설정
    if (status == QuizStatus.completed && result != null) {
      notifyListeners();
    }
  }

  set result(QuizResult? result) {
    // 테스트용 결과 설정 - Reflection이나 public 메서드 사용
    if (result != null) {
      notifyListeners();
    }
  }
}