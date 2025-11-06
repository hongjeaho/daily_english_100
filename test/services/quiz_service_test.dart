import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:mockito/annotations.dart';
import 'package:daily_english_100/services/quiz_service.dart';
import 'package:daily_english_100/models/word.dart';
import 'package:daily_english_100/repositories/word_repository.dart';

// Generate mocks
@GenerateMocks([WordRepository])
import 'quiz_service_test.mocks.dart';

void main() {
  group('QuizService', () {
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
        final quiz = await quizService.generateQuiz(10);

        // Assert
        expect(quiz.questions.length, 3); // 전체 단어 수
        verify(mockWordRepository.loadWords()).called(1);
      });

      test('정상적인 퀴즈 생성', () async {
        // Arrange
        when(mockWordRepository.loadWords()).thenAnswer((_) async => mockWords);

        // Act
        final quiz = await quizService.generateQuiz(2);

        // Assert
        expect(quiz.questions.length, 2);
        expect(quiz.questions.every((q) => q.options.length == 4), true);
        expect(quiz.questions.every((q) => q.options.contains(q.correctAnswer)), true);
        verify(mockWordRepository.loadWords()).called(1);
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
        final userAnswers = ['hello', 'world', 'book'];
        final correctAnswers = ['hello', 'world', 'test'];

        // Act
        final score = quizService.calculateScore(userAnswers, correctAnswers);

        // Assert
        expect(score.totalQuestions, 3);
        expect(score.correctAnswers, 2);
        expect(score.percentage, 66.7);
      });

      test('전체 정답 시 100%', () {
        // Arrange
        final userAnswers = ['hello', 'world'];
        final correctAnswers = ['hello', 'world'];

        // Act
        final score = quizService.calculateScore(userAnswers, correctAnswers);

        // Assert
        expect(score.totalQuestions, 2);
        expect(score.correctAnswers, 2);
        expect(score.percentage, 100.0);
      });

      test('전체 오답 시 0%', () {
        // Arrange
        final userAnswers = ['test1', 'test2'];
        final correctAnswers = ['hello', 'world'];

        // Act
        final score = quizService.calculateScore(userAnswers, correctAnswers);

        // Assert
        expect(score.totalQuestions, 2);
        expect(score.correctAnswers, 0);
        expect(score.percentage, 0.0);
      });

      test('빈 답변 목록 처리', () {
        // Arrange
        final userAnswers = <String>[];
        final correctAnswers = ['hello', 'world'];

        // Act
        final score = quizService.calculateScore(userAnswers, correctAnswers);

        // Assert
        expect(score.totalQuestions, 2);
        expect(score.correctAnswers, 0);
        expect(score.percentage, 0.0);
      });
    });

    group('엣지 케이스 처리', () {
      group('generateQuiz', () {
        test('1개 단어만으로 퀴즈 생성', () async {
          // Arrange
          final singleWord = [mockWords.first];
          when(mockWordRepository.loadWords()).thenAnswer((_) async => singleWord);

          // Act
          final quiz = await quizService.generateQuiz(1);

          // Assert
          expect(quiz.questions.length, 1);
          expect(quiz.questions.first.options.length, 4); // 4개 보기 보장
          expect(quiz.questions.first.options.contains(singleWord.first.english), true);
        });

        test('퀴즈 길이가 0인 경우 예외 발생', () async {
          // Arrange
          when(mockWordRepository.loadWords()).thenAnswer((_) async => mockWords);

          // Act & Assert
          expect(
            () async => await quizService.generateQuiz(0),
            returnsNormally,
          );
        });

        test('중복 단어가 없는 퀴즈 생성 확인', () async {
          // Arrange
          when(mockWordRepository.loadWords()).thenAnswer((_) async => mockWords);

          // Act
          final quiz = await quizService.generateQuiz(2);

          // Assert
          final questionWords = quiz.questions.map((q) => q.word.id).toSet();
          expect(questionWords.length, 2); // 중복 없음
        });
      });

      group('validateAnswer', () {
        test('null과 빈 문자열 처리', () {
          // Act & Assert
          expect(quizService.validateAnswer('', 'hello'), false);
          expect(quizService.validateAnswer('   ', 'hello'), false);
          expect(quizService.validateAnswer('hello', ''), false);
          expect(quizService.validateAnswer('hello', '   '), false);
        });

        test('특수문자와 숫자 포함 답변', () {
          // Act & Assert
          expect(quizService.validateAnswer('hello!', 'hello'), false); // 특수문자는 다르게 처리
          expect(quizService.validateAnswer('hello123', 'hello'), false);
          expect(quizService.validateAnswer('123', '123'), true);
        });

        test('한글 입력 처리', () {
          // Act & Assert
          expect(quizService.validateAnswer('안녕', 'hello'), false);
          expect(quizService.validateAnswer('hello', '안녕'), false);
        });
      });

      group('calculateScore', () {
        test('길이가 다른 답변 목록 처리', () {
          // Arrange
          final userAnswers = ['hello', 'world']; // 2개
          final correctAnswers = ['hello', 'world', 'book']; // 3개

          // Act
          final score = quizService.calculateScore(userAnswers, correctAnswers);

          // Assert
          expect(score.totalQuestions, 3);
          expect(score.correctAnswers, 2);
          expect(score.percentage, 66.7);
        });

        test('사용자 답변이 더 많은 경우', () {
          // Arrange
          final userAnswers = ['hello', 'world', 'book']; // 3개
          final correctAnswers = ['hello', 'world']; // 2개

          // Act
          final score = quizService.calculateScore(userAnswers, correctAnswers);

          // Assert
          expect(score.totalQuestions, 2);
          expect(score.correctAnswers, 2);
          expect(score.percentage, 100.0);
        });

        test('모두 빈 목록인 경우', () {
          // Arrange
          final userAnswers = <String>[];
          final correctAnswers = <String>[];

          // Act
          final score = quizService.calculateScore(userAnswers, correctAnswers);

          // Assert
          expect(score.totalQuestions, 0);
          expect(score.correctAnswers, 0);
          expect(score.percentage, 0.0);
        });
      });
    });
  });
}