import 'package:flutter_test/flutter_test.dart';
import 'package:daily_english_100/models/quiz_question.dart';
import 'package:daily_english_100/models/word.dart';

void main() {
  group('QuizQuestion', () {
    late Word mockWord;
    late QuizQuestion quizQuestion;

    setUp(() {
      mockWord = Word(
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

      quizQuestion = QuizQuestion(
        id: 1,
        word: mockWord,
        questionText: '다음 영어 단어의 뜻은 무엇일까요?\n\n"hello"',
        options: ['hello', 'world', 'book', 'test'],
        correctAnswerIndex: 0,
        explanation: 'hello는 인사할 때 사용하는 가장 기본적인 영어 표현입니다.',
        difficulty: QuizDifficulty.easy,
        category: 'basic',
      );
    });

    test('객체 생성 시 모든 필드가 올바르게 설정됨', () {
      // Assert
      expect(quizQuestion.id, 1);
      expect(quizQuestion.word, mockWord);
      expect(quizQuestion.questionText, contains('hello'));
      expect(quizQuestion.options.length, 4);
      expect(quizQuestion.correctAnswerIndex, 0);
      expect(quizQuestion.explanation, contains('인사'));
      expect(quizQuestion.difficulty, QuizDifficulty.easy);
      expect(quizQuestion.category, 'basic');
    });

    test('getCorrectAnswer() 메서드가 올바른 정답 반환', () {
      // Act
      final correctAnswer = quizQuestion.getCorrectAnswer();

      // Assert
      expect(correctAnswer, 'hello');
    });

    test('isCorrectAnswer() 메서드가 정답 확인', () {
      // Act & Assert
      expect(quizQuestion.isCorrectAnswer(0), true);
      expect(quizQuestion.isCorrectAnswer(1), false);
      expect(quizQuestion.isCorrectAnswer(2), false);
      expect(quizQuestion.isCorrectAnswer(3), false);
    });

    test('isCorrectAnswerByText() 메서드가 텍스트로 정답 확인', () {
      // Act & Assert
      expect(quizQuestion.isCorrectAnswerByText('hello'), true);
      expect(quizQuestion.isCorrectAnswerByText('world'), false);
      expect(quizQuestion.isCorrectAnswerByText('Hello'), true); // 대소문자 구분 없음
      expect(quizQuestion.isCorrectAnswerByText(' hello '), true); // 공백 제거
    });

    test('toJson() 메서드가 JSON으로 직렬화', () {
      // Act
      final json = quizQuestion.toJson();

      // Assert
      expect(json['id'], 1);
      expect(json['questionText'], contains('hello'));
      expect(json['options'], ['hello', 'world', 'book', 'test']);
      expect(json['correctAnswerIndex'], 0);
      expect(json['difficulty'], 'easy');
      expect(json['category'], 'basic');
    });

    test('fromJson() 메서드가 JSON에서 객체 역직렬화', () {
      // Arrange
      final json = {
        'id': 1,
        'word': mockWord.toJson(),
        'questionText': '다음 영어 단어의 뜻은 무엇일까요?\n\n"hello"',
        'options': ['hello', 'world', 'book', 'test'],
        'correctAnswerIndex': 0,
        'explanation': 'hello는 인사할 때 사용하는 가장 기본적인 영어 표현입니다.',
        'difficulty': 'easy',
        'category': 'basic',
        'createdAt': '2025-11-07T00:00:00.000Z',
      };

      // Act
      final deserializedQuestion = QuizQuestion.fromJson(json);

      // Assert
      expect(deserializedQuestion.id, quizQuestion.id);
      expect(deserializedQuestion.questionText, quizQuestion.questionText);
      expect(deserializedQuestion.options, quizQuestion.options);
      expect(deserializedQuestion.correctAnswerIndex, quizQuestion.correctAnswerIndex);
      expect(deserializedQuestion.difficulty, quizQuestion.difficulty);
    });

    test('copyWith() 메서드가 새 객체 생성', () {
      // Act
      final updatedQuestion = quizQuestion.copyWith(
        explanation: '수정된 설명',
        difficulty: QuizDifficulty.medium,
      );

      // Assert
      expect(updatedQuestion.id, quizQuestion.id);
      expect(updatedQuestion.word, quizQuestion.word);
      expect(updatedQuestion.explanation, '수정된 설명');
      expect(updatedQuestion.difficulty, QuizDifficulty.medium);
      expect(updatedQuestion.createdAt, quizQuestion.createdAt); // 변경되지 않은 필드
    });

    test('equality 연산자로 객체 비교', () {
      // Arrange
      final identicalQuestion = QuizQuestion(
        id: 1,
        word: mockWord,
        questionText: '다음 영어 단어의 뜻은 무엇일까요?\n\n"hello"',
        options: ['hello', 'world', 'book', 'test'],
        correctAnswerIndex: 0,
        explanation: 'hello는 인사할 때 사용하는 가장 기본적인 영어 표현입니다.',
        difficulty: QuizDifficulty.easy,
        category: 'basic',
      );

      final differentQuestion = quizQuestion.copyWith(id: 2);

      // Assert
      expect(quizQuestion, identicalQuestion);
      expect(quizQuestion, isNot(equals(differentQuestion)));
    });

    test('hashCode가 일관된 값을 반환', () {
      // Arrange
      final identicalQuestion = QuizQuestion(
        id: 1,
        word: mockWord,
        questionText: '다음 영어 단어의 뜻은 무엇일까요?\n\n"hello"',
        options: ['hello', 'world', 'book', 'test'],
        correctAnswerIndex: 0,
        explanation: 'hello는 인사할 때 사용하는 가장 기본적인 영어 표현입니다.',
        difficulty: QuizDifficulty.easy,
        category: 'basic',
      );

      // Assert
      expect(quizQuestion.hashCode, identicalQuestion.hashCode);
    });

    test('toString() 메서드가 유용한 정보 반환', () {
      // Act
      final result = quizQuestion.toString();

      // Assert
      expect(result, contains('QuizQuestion'));
      expect(result, contains('1'));
      expect(result, contains('hello'));
    });

    group('엣지 케이스', () {
      test('options가 비어있을 때 예외 발생', () {
        // Act & Assert
        expect(
          () => QuizQuestion(
            id: 1,
            word: mockWord,
            questionText: '테스트',
            options: [],
            correctAnswerIndex: 0,
            explanation: '설명',
            difficulty: QuizDifficulty.easy,
            category: 'test',
          ),
          throwsA(isA<AssertionError>()),
        );
      });

      test('correctAnswerIndex가 범위를 벗어날 때 예외 발생', () {
        // Act & Assert
        expect(
          () => QuizQuestion(
            id: 1,
            word: mockWord,
            questionText: '테스트',
            options: ['hello', 'world'],
            correctAnswerIndex: 5, // 범위 초과
            explanation: '설명',
            difficulty: QuizDifficulty.easy,
            category: 'test',
          ),
          throwsA(isA<AssertionError>()),
        );
      });

      test('음수 correctAnswerIndex일 때 예외 발생', () {
        // Act & Assert
        expect(
          () => QuizQuestion(
            id: 1,
            word: mockWord,
            questionText: '테스트',
            options: ['hello', 'world'],
            correctAnswerIndex: -1, // 음수
            explanation: '설명',
            difficulty: QuizDifficulty.easy,
            category: 'test',
          ),
          throwsA(isA<AssertionError>()),
        );
      });

      test('빈 문자열 정답 비교 처리', () {
        // Act & Assert
        expect(quizQuestion.isCorrectAnswerByText(''), false);
        expect(quizQuestion.isCorrectAnswerByText('   '), false);
      });
    });
  });

  group('QuizDifficulty', () {
    test('enum 값 확인', () {
      expect(QuizDifficulty.easy.name, 'easy');
      expect(QuizDifficulty.medium.name, 'medium');
      expect(QuizDifficulty.hard.name, 'hard');
    });

    test('enum JSON 직렬화/역직렬화', () {
      expect(QuizDifficulty.easy.toJson(), 'easy');
      expect(QuizDifficulty.medium.toJson(), 'medium');
      expect(QuizDifficulty.hard.toJson(), 'hard');

      expect(QuizDifficultyExtension.fromJson('easy'), QuizDifficulty.easy);
      expect(QuizDifficultyExtension.fromJson('medium'), QuizDifficulty.medium);
      expect(QuizDifficultyExtension.fromJson('hard'), QuizDifficulty.hard);
    });

    test('잘못된 difficulty 값 처리', () {
      expect(
        () => QuizDifficultyExtension.fromJson('invalid'),
        throwsA(isA<ArgumentError>()),
      );
    });
  });
}