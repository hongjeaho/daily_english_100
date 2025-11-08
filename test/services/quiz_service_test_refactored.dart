import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:mockito/annotations.dart';
import 'package:daily_english_100/services/quiz_service.dart';
import 'package:daily_english_100/models/word.dart';
import 'package:daily_english_100/models/quiz_question.dart';
import 'package:daily_english_100/repositories/word_repository.dart';

// Generate mocks
@GenerateMocks([WordRepository])
import 'quiz_service_test_refactored.mocks.dart';

void main() {
  group('QuizService (Refactored)', () {
    late MockWordRepository mockWordRepository;
    late QuizService quizService;
    late List<Word> mockWords;

    setUp(() {
      mockWordRepository = MockWordRepository();
      quizService = QuizService(wordRepository: mockWordRepository);

      // Mock words data for testing
      mockWords = [
        Word(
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
        ),
        Word(
          id: 2,
          english: 'world',
          pronunciation: '/wɜːrld/',
          meanings: ['세계', '세상'],
          partOfSpeech: 'noun',
          examples: [
            {'en': 'Welcome to the world of programming.', 'ko': '프로그래밍의 세계에 오신 것을 환영합니다.'},
          ],
          synonyms: ['earth', 'globe'],
          antonyms: [],
        ),
        Word(
          id: 3,
          english: 'book',
          pronunciation: '/bʊk/',
          meanings: ['책', '예약하다'],
          partOfSpeech: 'noun',
          examples: [
            {'en': 'I am reading a book.', 'ko': '나는 책을 읽고 있다.'},
          ],
          synonyms: ['volume', 'tome'],
          antonyms: [],
        ),
      ];
    });

    group('generateQuiz', () {
      test('빈 단어 목록으로 퀴즈 생성 시 예외 발생', () async {
        // Arrange
        when(mockWordRepository.loadWords()).thenAnswer((_) async => []);

        // Act & Assert
        expect(
          () async => await quizService.generateQuiz(5),
          throwsA(isA<Exception>()),
        );
      });

      test('요청한 퀴즈 길이가 전체 단어 수보다 많을 경우 전체 단어로 퀴즈 생성', () async {
        // Arrange
        when(mockWordRepository.loadWords()).thenAnswer((_) async => mockWords);

        // Act
        final questions = await quizService.generateQuiz(10);

        // Assert
        expect(questions.length, 3); // 전체 단어 수
        verify(mockWordRepository.loadWords()).called(1);
      });

      test('정상적인 퀴즈 생성', () async {
        // Arrange
        when(mockWordRepository.loadWords()).thenAnswer((_) async => mockWords);

        // Act
        final questions = await quizService.generateQuiz(2);

        // Assert
        expect(questions.length, 2);
        expect(questions.every((q) => q.options.length == 4), true);
        expect(questions.every((q) => q.correctAnswerIndex >= 0 && q.correctAnswerIndex < 4), true);
        verify(mockWordRepository.loadWords()).called(1);
      });

      test('QuizQuestion 모델 속성 확인', () async {
        // Arrange
        when(mockWordRepository.loadWords()).thenAnswer((_) async => mockWords);

        // Act
        final questions = await quizService.generateQuiz(1);

        // Assert
        final question = questions.first;
        expect(question.id, isA<int>());
        expect(question.word, isA<Word>());
        expect(question.questionText, contains('다음 영어 단어의 뜻은 무엇일까요?'));
        expect(question.options, contains('hello'));
        expect(question.explanation, isNotEmpty);
        expect(question.difficulty, QuizDifficulty.medium);
        expect(question.category, 'interjection');
      });
    });

    group('validateAnswer', () {
      test('정답인 경우 true 반환', () {
        // Act
        final result = quizService.validateAnswer('hello', 'hello');

        // Assert
        expect(result, true);
      });

      test('오답인 경우 false 반환', () {
        // Act
        final result = quizService.validateAnswer('hello', 'world');

        // Assert
        expect(result, false);
      });

      test('대소문자 구분 없이 정답 확인', () {
        // Act
        final result = quizService.validateAnswer('Hello', 'hello');

        // Assert
        expect(result, true);
      });

      test('공백 제거 후 정답 확인', () {
        // Act
        final result = quizService.validateAnswer(' hello ', 'hello');

        // Assert
        expect(result, true);
      });
    });

    group('calculateScore', () {
      test('정답률 계산', () {
        // Arrange
        final userAnswers = [0, 2]; // 첫 번째 정답, 두 번째 오답
        final correctAnswers = [0, 1];

        // Act
        final percentage = quizService.calculateScore(userAnswers, correctAnswers);

        // Assert
        expect(percentage, 50.0); // 1/2 * 100 = 50%
      });

      test('전체 정답 시 100%', () {
        // Arrange
        final userAnswers = [0, 1];
        final correctAnswers = [0, 1];

        // Act
        final percentage = quizService.calculateScore(userAnswers, correctAnswers);

        // Assert
        expect(percentage, 100.0);
      });

      test('전체 오답 시 0%', () {
        // Arrange
        final userAnswers = [1, 2]; // 모두 오답
        final correctAnswers = [0, 1];

        // Act
        final percentage = quizService.calculateScore(userAnswers, correctAnswers);

        // Assert
        expect(percentage, 0.0);
      });

      test('빈 답변 목록 처리', () {
        // Arrange
        final userAnswers = <int>[];
        final correctAnswers = [0, 1];

        // Act
        final percentage = quizService.calculateScore(userAnswers, correctAnswers);

        // Assert
        expect(percentage, 0.0);
      });

      test('소수점 반올림 확인', () {
        // Arrange
        final userAnswers = [0]; // 1개 정답
        final correctAnswers = [0, 1, 2]; // 3개 중 1개

        // Act
        final percentage = quizService.calculateScore(userAnswers, correctAnswers);

        // Assert
        expect(percentage, 33.3); // 1/3 * 100 = 33.333... → 33.3
      });
    });

    group('엣지 케이스 처리', () {
      test('중복 단어 없는 퀴즈 생성 확인', () async {
        // Arrange
        when(mockWordRepository.loadWords()).thenAnswer((_) async => mockWords);

        // Act
        final questions = await quizService.generateQuiz(3);

        // Assert
        final questionIds = questions.map((q) => q.id).toSet();
        expect(questionIds.length, 3); // 중복 없음
      });

      test('1개 단어만으로 퀴즈 생성', () async {
        // Arrange
        final singleWord = [mockWords.first];
        when(mockWordRepository.loadWords()).thenAnswer((_) async => singleWord);

        // Act
        final questions = await quizService.generateQuiz(1);

        // Assert
        expect(questions.length, 1);
        expect(questions.first.options.length, 4); // 4개 보기 보장
      });
    });
  });
}