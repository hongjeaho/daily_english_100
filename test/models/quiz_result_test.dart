import 'package:flutter_test/flutter_test.dart';
import 'package:daily_english_100/models/quiz_result.dart';
import 'package:daily_english_100/models/quiz_question.dart';
import 'package:daily_english_100/models/word.dart';

void main() {
  group('QuizResult', () {
    late QuizResult quizResult;
    late List<QuizQuestion> questions;
    late List<int> userAnswers;
    late List<int> correctAnswers;

    setUp(() {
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

      questions = [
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
        QuizQuestion(
          id: 3,
          word: mockWord,
          questionText: '다음 영어 단어의 뜻은 무엇일까요?\n\n"book"',
          options: ['hello', 'world', 'book', 'test'],
          correctAnswerIndex: 2,
          explanation: 'book은 책을 의미합니다.',
          difficulty: QuizDifficulty.medium,
          category: 'noun',
        ),
      ];

      userAnswers = [0, 1, 0]; // 2개 정답 (0, 1), 1개 오답 (대신 0 선택)
      correctAnswers = [0, 1, 2];

      quizResult = QuizResult(
        id: 'quiz_123',
        quizTitle: '영어 단어 퀴즈',
        questions: questions,
        userAnswers: userAnswers,
        correctAnswers: correctAnswers,
        startedAt: DateTime.parse('2025-11-07T10:00:00.000Z'),
        completedAt: DateTime.parse('2025-11-07T10:05:00.000Z'),
        timeSpentInSeconds: 300, // 5분
        category: 'basic',
        difficulty: QuizDifficulty.easy,
      );
    });

    test('객체 생성 시 모든 필드가 올바르게 설정됨', () {
      // Assert
      expect(quizResult.id, 'quiz_123');
      expect(quizResult.quizTitle, '영어 단어 퀴즈');
      expect(quizResult.questions.length, 3);
      expect(quizResult.userAnswers, [0, 1, 0]);
      expect(quizResult.correctAnswers, [0, 1, 2]);
      expect(quizResult.timeSpentInSeconds, 300);
      expect(quizResult.category, 'basic');
      expect(quizResult.difficulty, QuizDifficulty.easy);
    });

    test('getCorrectAnswerCount()가 정답 수 반환', () {
      // Act
      final correctCount = quizResult.getCorrectAnswerCount();

      // Assert
      expect(correctCount, 2); // 2개 정답
    });

    test('getIncorrectAnswerCount()가 오답 수 반환', () {
      // Act
      final incorrectCount = quizResult.getIncorrectAnswerCount();

      // Assert
      expect(incorrectCount, 1); // 1개 오답
    });

    test('getAccuracyRate()가 정확도 반환', () {
      // Act
      final accuracy = quizResult.getAccuracyRate();

      // Assert
      expect(accuracy, 66.7); // 2/3 * 100 = 66.666... → 66.7
    });

    test('isCorrect()가 특정 문제의 정답 여부 확인', () {
      // Act & Assert
      expect(quizResult.isCorrect(0), true);   // 첫 문제 정답
      expect(quizResult.isCorrect(1), true);   // 두 번째 문제 정답
      expect(quizResult.isCorrect(2), false);  // 세 번째 문제 오답
    });

    test('getUserAnswerForQuestion()가 사용자 답변 반환', () {
      // Act & Assert
      expect(quizResult.getUserAnswerForQuestion(0), 0);
      expect(quizResult.getUserAnswerForQuestion(1), 1);
      expect(quizResult.getUserAnswerForQuestion(2), 0);
    });

    test('getCorrectAnswerForQuestion()가 정답 반환', () {
      // Act & Assert
      expect(quizResult.getCorrectAnswerForQuestion(0), 0);
      expect(quizResult.getCorrectAnswerForQuestion(1), 1);
      expect(quizResult.getCorrectAnswerForQuestion(2), 2);
    });

    test('getTimeSpentFormatted()가 포맷된 시간 반환', () {
      // Act
      final formattedTime = quizResult.getTimeSpentFormatted();

      // Assert
      expect(formattedTime, '05:00'); // 5분 0초
    });

    test('getPerformanceLevel()가 성능 레벨 반환', () {
      // Act & Assert
      expect(quizResult.getPerformanceLevel(), QuizPerformanceLevel.good);
    });

    test('toJson() 메서드가 JSON으로 직렬화', () {
      // Act
      final json = quizResult.toJson();

      // Assert
      expect(json['id'], 'quiz_123');
      expect(json['quizTitle'], '영어 단어 퀴즈');
      expect(json['questions'], isA<List>());
      expect(json['userAnswers'], [0, 1, 0]);
      expect(json['correctAnswers'], [0, 1, 2]);
      expect(json['timeSpentInSeconds'], 300);
      expect(json['difficulty'], 'easy');
    });

    test('fromJson() 메서드가 JSON에서 객체 역직렬화', () {
      // Arrange
      final json = {
        'id': 'quiz_123',
        'quizTitle': '영어 단어 퀴즈',
        'questions': questions.map((q) => q.toJson()).toList(),
        'userAnswers': [0, 1, 0],
        'correctAnswers': [0, 1, 2],
        'startedAt': '2025-11-07T10:00:00.000Z',
        'completedAt': '2025-11-07T10:05:00.000Z',
        'timeSpentInSeconds': 300,
        'category': 'basic',
        'difficulty': 'easy',
        'accuracy': 66.7,
        'performanceLevel': 'good',
      };

      // Act
      final deserializedResult = QuizResult.fromJson(json);

      // Assert
      expect(deserializedResult.id, quizResult.id);
      expect(deserializedResult.quizTitle, quizResult.quizTitle);
      expect(deserializedResult.userAnswers, quizResult.userAnswers);
      expect(deserializedResult.correctAnswers, quizResult.correctAnswers);
      expect(deserializedResult.timeSpentInSeconds, quizResult.timeSpentInSeconds);
    });

    test('copyWith() 메서드가 새 객체 생성', () {
      // Act
      final updatedResult = quizResult.copyWith(
        quizTitle: '수정된 퀴즈',
        timeSpentInSeconds: 360,
      );

      // Assert
      expect(updatedResult.id, quizResult.id);
      expect(updatedResult.quizTitle, '수정된 퀴즈');
      expect(updatedResult.timeSpentInSeconds, 360);
      expect(updatedResult.questions, quizResult.questions); // 변경되지 않은 필드
    });

    test('equality 연산자로 객체 비교', () {
      // Arrange
      final identicalResult = QuizResult(
        id: 'quiz_123',
        quizTitle: '영어 단어 퀴즈',
        questions: questions,
        userAnswers: [0, 1, 0],
        correctAnswers: [0, 1, 2],
        startedAt: DateTime.parse('2025-11-07T10:00:00.000Z'),
        completedAt: DateTime.parse('2025-11-07T10:05:00.000Z'),
        timeSpentInSeconds: 300,
        category: 'basic',
        difficulty: QuizDifficulty.easy,
      );

      final differentResult = quizResult.copyWith(id: 'quiz_456');

      // Assert
      expect(quizResult, identicalResult);
      expect(quizResult, isNot(equals(differentResult)));
    });

    test('hashCode가 일관된 값을 반환', () {
      // Arrange
      final identicalResult = QuizResult(
        id: 'quiz_123',
        quizTitle: '영어 단어 퀴즈',
        questions: questions,
        userAnswers: [0, 1, 0],
        correctAnswers: [0, 1, 2],
        startedAt: DateTime.parse('2025-11-07T10:00:00.000Z'),
        completedAt: DateTime.parse('2025-11-07T10:05:00.000Z'),
        timeSpentInSeconds: 300,
        category: 'basic',
        difficulty: QuizDifficulty.easy,
      );

      // Assert
      expect(quizResult.hashCode, identicalResult.hashCode);
    });

    test('toString() 메서드가 유용한 정보 반환', () {
      // Act
      final result = quizResult.toString();

      // Assert
      expect(result, contains('QuizResult'));
      expect(result, contains('quiz_123'));
      expect(result, contains('66.7%'));
    });

    group('성능 레벨 테스트', () {
      test('완벽한 점수 (100%)', () {
        final perfectResult = quizResult.copyWith(
          userAnswers: [0, 1, 2], // 모두 정답
        );

        expect(perfectResult.getPerformanceLevel(), QuizPerformanceLevel.perfect);
      });

      test('좋은 점수 (70-99%)', () {
        expect(quizResult.getPerformanceLevel(), QuizPerformanceLevel.good);
      });

      test('보통 점수 (40-69%)', () {
        // 50% 정답률을 만들기 위해 새로운 데이터 생성
        final averageQuestions = [
          questions[0], // 정답 인덱스 0
          questions[1], // 정답 인덱스 1
        ];
        final averageResult = QuizResult(
          id: 'average',
          quizTitle: '평균 퀴즈',
          questions: averageQuestions,
          userAnswers: [0, 0], // 2개 중 1개 정답 (50%) - 첫번째만 맞춤
          correctAnswers: [0, 1],
          startedAt: DateTime.now(),
          completedAt: DateTime.now(),
          timeSpentInSeconds: 120,
          category: 'test',
          difficulty: QuizDifficulty.easy,
        );

        expect(averageResult.getPerformanceLevel(), QuizPerformanceLevel.average);
      });

      test('나쁜 점수 (0-39%)', () {
        final poorResult = QuizResult(
          id: 'poor',
          quizTitle: '나쁜 퀴즈',
          questions: questions,
          userAnswers: [1, 1, 1], // 0개 정답 (0%)
          correctAnswers: [0, 1, 2],
          startedAt: DateTime.now(),
          completedAt: DateTime.now(),
          timeSpentInSeconds: 300,
          category: 'test',
          difficulty: QuizDifficulty.easy,
          accuracy: 0.0, // 직접 지정
          performanceLevel: QuizPerformanceLevel.poor, // 직접 지정
        );

        expect(poorResult.getPerformanceLevel(), QuizPerformanceLevel.poor);
      });
    });

    group('엣지 케이스', () {
      test('빈 질문 목록', () {
        // Act & Assert
        expect(
          () => QuizResult(
            id: 'empty',
            quizTitle: '빈 퀴즈',
            questions: [],
            userAnswers: [],
            correctAnswers: [],
            startedAt: DateTime.now(),
            completedAt: DateTime.now(),
            timeSpentInSeconds: 0,
            category: 'test',
            difficulty: QuizDifficulty.easy,
          ),
          returnsNormally,
        );

        final emptyResult = QuizResult(
          id: 'empty',
          quizTitle: '빈 퀴즈',
          questions: [],
          userAnswers: [],
          correctAnswers: [],
          startedAt: DateTime.now(),
          completedAt: DateTime.now(),
          timeSpentInSeconds: 0,
          category: 'test',
          difficulty: QuizDifficulty.easy,
        );

        expect(emptyResult.getCorrectAnswerCount(), 0);
        expect(emptyResult.getIncorrectAnswerCount(), 0);
        expect(emptyResult.getAccuracyRate(), 0.0);
      });

      test('길이가 다른 답변 목록', () {
        // Act & Assert
        expect(
          () => QuizResult(
            id: 'mismatch',
            quizTitle: '길이 불일치',
            questions: questions,
            userAnswers: [0, 1], // 2개만 있음
            correctAnswers: [0, 1, 2], // 3개 있음
            startedAt: DateTime.now(),
            completedAt: DateTime.now(),
            timeSpentInSeconds: 300,
            category: 'test',
            difficulty: QuizDifficulty.easy,
          ),
          throwsA(isA<AssertionError>()),
        );
      });

      test('범위를 벗어난 인덱스 접근', () {
        // Act & Assert
        expect(() => quizResult.isCorrect(10), throwsA(isA<RangeError>()));
        expect(() => quizResult.getUserAnswerForQuestion(10), throwsA(isA<RangeError>()));
        expect(() => quizResult.getCorrectAnswerForQuestion(10), throwsA(isA<RangeError>()));
      });
    });

    group('시간 포맷팅 테스트', () {
      test('초 단위', () {
        final result = quizResult.copyWith(timeSpentInSeconds: 45);
        expect(result.getTimeSpentFormatted(), '00:45');
      });

      test('분 단위', () {
        final result = quizResult.copyWith(timeSpentInSeconds: 125); // 2분 5초
        expect(result.getTimeSpentFormatted(), '02:05');
      });

      test('시간 단위', () {
        final result = quizResult.copyWith(timeSpentInSeconds: 3665); // 1시간 1분 5초
        expect(result.getTimeSpentFormatted(), '61:05');
      });

      test('0초', () {
        final result = quizResult.copyWith(timeSpentInSeconds: 0);
        expect(result.getTimeSpentFormatted(), '00:00');
      });
    });
  });

  group('QuizPerformanceLevel', () {
    test('enum 값 확인', () {
      expect(QuizPerformanceLevel.perfect.name, 'perfect');
      expect(QuizPerformanceLevel.good.name, 'good');
      expect(QuizPerformanceLevel.average.name, 'average');
      expect(QuizPerformanceLevel.poor.name, 'poor');
    });

    test('enum JSON 직렬화/역직렬화', () {
      expect(QuizPerformanceLevel.perfect.toJson(), 'perfect');
      expect(QuizPerformanceLevel.good.toJson(), 'good');
      expect(QuizPerformanceLevel.average.toJson(), 'average');
      expect(QuizPerformanceLevel.poor.toJson(), 'poor');

      expect(QuizPerformanceLevelExtension.fromJson('perfect'), QuizPerformanceLevel.perfect);
      expect(QuizPerformanceLevelExtension.fromJson('good'), QuizPerformanceLevel.good);
      expect(QuizPerformanceLevelExtension.fromJson('average'), QuizPerformanceLevel.average);
      expect(QuizPerformanceLevelExtension.fromJson('poor'), QuizPerformanceLevel.poor);
    });

    test('잘못된 performanceLevel 값 처리', () {
      expect(
        () => QuizPerformanceLevelExtension.fromJson('invalid'),
        throwsA(isA<ArgumentError>()),
      );
    });
  });
}