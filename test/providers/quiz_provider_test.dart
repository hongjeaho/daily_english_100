import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:mockito/annotations.dart';
import 'package:daily_english_100/providers/quiz_provider.dart';
import 'package:daily_english_100/services/quiz_service.dart';
import 'package:daily_english_100/services/quiz_database_service.dart';
import 'package:daily_english_100/models/quiz_question.dart';
import 'package:daily_english_100/models/word.dart';

// Generate mocks
@GenerateMocks([QuizService, QuizDatabaseService])
import 'quiz_provider_test.mocks.dart';

void main() {
  group('QuizProvider', () {
    late MockQuizService mockQuizService;
    late MockQuizDatabaseService mockDatabaseService;
    late QuizProvider quizProvider;
    late List<QuizQuestion> mockQuestions;

    setUp(() {
      mockQuizService = MockQuizService();
      mockDatabaseService = MockQuizDatabaseService();

      // Mock database save operation
      when(mockDatabaseService.saveQuizResult(any)).thenAnswer((_) async => '');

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
          questionText: '다음 영어 단어의 뜻은 무엇일까요?\n\n"world"',
          options: ['hello', 'world', 'book', 'test'],
          correctAnswerIndex: 1,
          explanation: 'world는 세계를 의미합니다.',
          difficulty: QuizDifficulty.easy,
          category: 'basic',
        ),
      ];
    });

    tearDown(() {
      quizProvider.dispose();
    });

  
    group('초기화', () {
      test('기본 생성자 테스트', () {
        // Assert
        expect(quizProvider.status, QuizStatus.ready);
        expect(quizProvider.currentQuestionIndex, -1);
        expect(quizProvider.userAnswers, isEmpty);
        expect(quizProvider.timeSpentInSeconds, 0);
        expect(quizProvider.isTimerRunning, false);
      });

      test('의존성 주입 테스트', () {
        // Arrange
        final testProvider = QuizProvider(
          quizService: mockQuizService,
          databaseService: mockDatabaseService,
        );

        // Assert
        expect(testProvider.status, QuizStatus.ready);
      });

      test('초기 상태 확인', () {
        // Assert
        expect(quizProvider.questions, isEmpty);
        expect(quizProvider.currentQuestion, null);
        expect(quizProvider.progress, 0.0);
        expect(quizProvider.accuracy, 0.0);
        expect(quizProvider.formattedTime, '00:00');
      });
    });

    group('퀴즈 시작', () {
      test('startQuiz() 정상 동작', () async {
        // Arrange
        when(mockQuizService.generateQuiz(2)).thenAnswer((_) async => mockQuestions);

        // Act
        await quizProvider.startQuiz(questionCount: 2);

        // Assert
        expect(quizProvider.status, QuizStatus.inProgress);
        expect(quizProvider.questions.length, 2);
        expect(quizProvider.currentQuestionIndex, 0);
        expect(quizProvider.isTimerRunning, true);
        verify(mockQuizService.generateQuiz(2)).called(1);
      });

      test('질문 수 설정 검증', () async {
        // Arrange
        when(mockQuizService.generateQuiz(5)).thenAnswer((_) async => mockQuestions);

        // Act
        await quizProvider.startQuiz(questionCount: 5);

        // Assert
        verify(mockQuizService.generateQuiz(5)).called(1);
      });

      test('초기 상태값 확인', () async {
        // Arrange
        when(mockQuizService.generateQuiz(2)).thenAnswer((_) async => mockQuestions);

        // Act
        await quizProvider.startQuiz(questionCount: 2);

        // Assert
        expect(quizProvider.userAnswers, [-1, -1]); // 초기화된 답변 배열
        expect(quizProvider.timeSpentInSeconds, 0);
        expect(quizProvider.currentQuestion, isNotNull);
      });

      test('타이머 시작 확인', () async {
        // Arrange
        when(mockQuizService.generateQuiz(1)).thenAnswer((_) async => mockQuestions);

        // Act
        await quizProvider.startQuiz(questionCount: 1);

        // Assert
        expect(quizProvider.isTimerRunning, true);
      });
    });

    group('답변 처리', () {
      setUp(() async {
        when(mockQuizService.generateQuiz(2)).thenAnswer((_) async => mockQuestions);
        await quizProvider.startQuiz(questionCount: 2);
      });

      test('answerQuestion() 정답 처리', () {
        // Act
        quizProvider.answerQuestion(0); // 정답 선택

        // Assert
        expect(quizProvider.userAnswers[0], 0);
        expect(quizProvider.currentQuestionIndex, 0); // 답변만 기록, 이동하지 않음
        expect(quizProvider.isCurrentQuestionAnswered, true);
      });

      test('answerQuestion() 오답 처리', () {
        // Act
        quizProvider.answerQuestion(2); // 오답 선택

        // Assert
        expect(quizProvider.userAnswers[0], 2);
        expect(quizProvider.currentQuestionIndex, 0); // 답변만 기록, 이동하지 않음
        expect(quizProvider.isCurrentQuestionAnswered, true);
      });

      test('isCurrentQuestionAnswered 상태 확인', () {
        // Assert - 초기 상태
        expect(quizProvider.isCurrentQuestionAnswered, false);

        // Act
        quizProvider.answerQuestion(1);

        // Assert - 답변 후 상태
        expect(quizProvider.isCurrentQuestionAnswered, true);
      });

      test('nextQuestion() 동작 확인', () {
        // Act - 첫 질문 답변 후 다음 질문으로 이동
        quizProvider.answerQuestion(0);
        quizProvider.nextQuestion();

        // Assert
        expect(quizProvider.userAnswers[0], 0);
        expect(quizProvider.currentQuestionIndex, 1); // 다음 질문으로 이동
        expect(quizProvider.isCurrentQuestionAnswered, false); // 새 질문은 답변되지 않음
      });

      test('답변 목록 업데이트', () {
        // Act
        quizProvider.answerQuestion(2);
        quizProvider.nextQuestion(); // 다음 질문으로 이동
        quizProvider.answerQuestion(1);

        // Assert
        expect(quizProvider.userAnswers, [2, 1]);
        expect(quizProvider.currentQuestionIndex, 1);
      });
    });

    group('네비게이션', () {
      setUp(() async {
        when(mockQuizService.generateQuiz(3)).thenAnswer((_) async => [
          mockQuestions[0],
          mockQuestions[1],
          QuizQuestion(
            id: 3,
            word: Word(
            id: 3,
            english: 'test',
            pronunciation: '/test/',
            meanings: ['테스트'],
            partOfSpeech: 'noun',
            examples: [
              {'en': 'This is a test.', 'ko': '이것은 테스트입니다.'},
            ],
            synonyms: ['exam'],
            antonyms: [],
          ),
            questionText: '테스트',
            options: ['a', 'b', 'c', 'd'],
            correctAnswerIndex: 0,
            explanation: '설명',
            difficulty: QuizDifficulty.medium,
            category: 'test',
          ),
        ]);
        await quizProvider.startQuiz(questionCount: 3);
      });

      test('nextQuestion() 동작', () {
        // Act
        quizProvider.nextQuestion();

        // Assert
        expect(quizProvider.currentQuestionIndex, 1);
      });

      test('previousQuestion() 동작', () {
        // Arrange - 두 번째 질문으로 이동
        quizProvider.nextQuestion();

        // Act
        quizProvider.previousQuestion();

        // Assert
        expect(quizProvider.currentQuestionIndex, 0);
      });

      test('경계 상태 처리 (첫 질문)', () {
        // Act - 첫 질문에서 이전 질문 시도
        quizProvider.previousQuestion();

        // Assert
        expect(quizProvider.currentQuestionIndex, 0); // 음수로 가지 않음
      });

      test('경계 상태 처리 (마지막 질문)', () {
        // Arrange - 마지막 질문으로 이동
        quizProvider.nextQuestion();
        quizProvider.nextQuestion();

        // Act
        quizProvider.nextQuestion();

        // Assert
        expect(quizProvider.currentQuestionIndex, 2); // 마지막 질문을 넘지 않음
      });
    });

    group('타이머 기능', () {
      setUp(() async {
        when(mockQuizService.generateQuiz(1)).thenAnswer((_) async => mockQuestions);
        await quizProvider.startQuiz(questionCount: 1);
      });

      test('타이머 시작 확인', () {
        // Assert
        expect(quizProvider.isTimerRunning, true);
      });

      test('타이머 정지 확인', () {
        // Act
        quizProvider.pauseTimer();

        // Assert
        expect(quizProvider.isTimerRunning, false);
      });

      test('시간 포맷팅 확인', () {
        // Assert
        expect(quizProvider.formattedTime, '00:00');
      });
    });

    group('퀴즈 종료', () {
      setUp(() async {
        when(mockQuizService.generateQuiz(2)).thenAnswer((_) async => mockQuestions);
        await quizProvider.startQuiz(questionCount: 2);
        quizProvider.answerQuestion(0); // 첫 질문 답변
        quizProvider.answerQuestion(1); // 두 번째 질문 답변
      });

      test('endQuiz() 정상 동작', () {
        // Act
        quizProvider.endQuiz();

        // Assert
        expect(quizProvider.status, QuizStatus.completed);
        expect(quizProvider.isTimerRunning, false);
      });

      test('QuizResult 생성 확인', () {
        // Arrange - 답변 기록
        quizProvider.answerQuestion(0); // 첫 질문 정답
        quizProvider.nextQuestion(); // 다음 질문으로 이동
        quizProvider.answerQuestion(1); // 두 번째 질문 정답

        // Act
        quizProvider.endQuiz();
        final result = quizProvider.result;

        // Assert
        expect(result, isNotNull);
        expect(result!.id, isNotEmpty);
        expect(result.userAnswers, [0, 1]);
        expect(result.correctAnswers, [0, 1]);
        expect(result.accuracy, 100.0);
      });

      test('최종 상태 정리', () {
        // Act
        quizProvider.endQuiz();

        // Assert
        expect(quizProvider.status, QuizStatus.completed);
        expect(quizProvider.isTimerRunning, false);
      });
    });

    group('엣지 케이스', () {
      test('퀴즈 시작 전 답변 시도', () {
        // Act & Assert
        expect(() => quizProvider.answerQuestion(0), throwsA(isA<StateError>()));
      });

      test('빈 질문 목록으로 퀴즈 시작', () async {
        // Arrange
        when(mockQuizService.generateQuiz(2)).thenAnswer((_) async => []);

        // Act & Assert
        expect(() async => await quizProvider.startQuiz(questionCount: 2), throwsA(isA<Exception>()));
      });

      test('잘못된 답변 인덱스', () async {
        // Arrange
        when(mockQuizService.generateQuiz(1)).thenAnswer((_) async => mockQuestions);
        await quizProvider.startQuiz(questionCount: 1);

        // Act & Assert
        expect(() => quizProvider.answerQuestion(10), throwsA(isA<RangeError>()));
      });

      test('타이머 dispose 확인', () {
        // Act
        quizProvider.dispose();

        // Assert - 에러가 발생하지 않아야 함
        expect(quizProvider.isTimerRunning, false);
      });
    });
  });
}