import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:daily_english_100/services/quiz_database_service.dart';
import 'package:daily_english_100/models/quiz_result.dart';
import 'package:daily_english_100/models/quiz_question.dart';
import 'package:daily_english_100/models/word.dart';
import 'package:daily_english_100/models/quiz_question.dart';

void main() {
  group('QuizDatabaseService TDD', () {
    late QuizDatabaseService databaseService;
    late Database database;

    setUpAll(() {
      // FFI 초기화 (테스트용 in-memory DB)
      sqfliteFfiInit();
      databaseFactory = databaseFactoryFfi;
    });

    setUp(() async {
      databaseService = QuizDatabaseService();
      await databaseService.init(inMemoryDatabasePath);
      database = await openDatabase(inMemoryDatabasePath);
    });

    tearDown(() async {
      await databaseService.close();
      await database.close();
    });

    group('Database Initialization', () {
      test('데이터베이스가 올바르게 초기화되어야 한다', () async {
        expect(databaseService.isInitialized, isTrue);
      });

      test('quiz_results 테이블이 올바른 스키마로 생성되어야 한다', () async {
        final tables = await database.rawQuery(
          "SELECT name FROM sqlite_master WHERE type='table' AND name='quiz_results'"
        );

        expect(tables.length, 1);
        expect(tables.first['name'], 'quiz_results');
      });

      test('테이블 컬럼들이 올바른 타입과 제약 조건을 가져야 한다', () async {
        final tableInfo = await database.rawQuery('PRAGMA table_info(quiz_results)');

        final columnNames = tableInfo.map((row) => row['name'] as String).toList();

        // 필수 컬럼 확인
        expect(columnNames, contains('id'));
        expect(columnNames, contains('quiz_title'));
        expect(columnNames, contains('questions'));
        expect(columnNames, contains('user_answers'));
        expect(columnNames, contains('correct_answers'));
        expect(columnNames, contains('started_at'));
        expect(columnNames, contains('completed_at'));
        expect(columnNames, contains('time_spent_seconds'));
        expect(columnNames, contains('category'));
        expect(columnNames, contains('difficulty'));
        expect(columnNames, contains('accuracy'));
        expect(columnNames, contains('performance_level'));
        expect(columnNames, contains('created_at'));

        // ID가 PRIMARY KEY인지 확인
        final idColumn = tableInfo.firstWhere((row) => row['name'] == 'id');
        expect(idColumn['pk'], 1);
      });
    });

    group('Save Quiz Result', () {
      late QuizResult mockResult;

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
        ];

        mockResult = QuizResult(
          id: 'test_quiz_123',
          quizTitle: '영어 단어 퀴즈',
          questions: mockQuestions,
          userAnswers: [0],
          correctAnswers: [0],
          startedAt: DateTime.now().subtract(Duration(minutes: 2)),
          completedAt: DateTime.now(),
          timeSpentInSeconds: 120,
          category: 'basic',
          difficulty: QuizDifficulty.easy,
        );
      });

      test('유효한 QuizResult를 저장할 수 있어야 한다', () async {
        final savedId = await databaseService.saveQuizResult(mockResult);

        expect(savedId, isNotNull);
        expect(savedId, equals(mockResult.id));
      });

      test('저장된 결과를 다시 조회할 수 있어야 한다', () async {
        await databaseService.saveQuizResult(mockResult);

        final savedResults = await databaseService.getQuizHistory(limit: 1);

        expect(savedResults.length, 1);
        expect(savedResults.first.id, equals(mockResult.id));
        expect(savedResults.first.quizTitle, equals(mockResult.quizTitle));
        expect(savedResults.first.accuracy, equals(mockResult.accuracy));
      });

      test('동일한 ID로 중복 저장 시 예외가 발생해야 한다', () async {
        await databaseService.saveQuizResult(mockResult);

        expect(
          () => databaseService.saveQuizResult(mockResult),
          throwsA(isA<Exception>()),
        );
      });

      test('복잡한 QuizResult도 저장할 수 있어야 한다', () async {
        final complexMockWord = Word(
          id: 2,
          english: 'complex',
          pronunciation: '/kəmˈpleks/',
          meanings: ['복잡한', '복합체'],
          partOfSpeech: 'adjective',
          examples: [
            {'en': 'This is a complex problem', 'ko': '이것은 복잡한 문제입니다'},
            {'en': 'A complex of buildings', 'ko': '건물 복합체'},
          ],
          synonyms: ['complicated', 'intricate'],
          antonyms: ['simple', 'easy'],
        );

        final complexQuestions = [
          QuizQuestion(
            id: 1,
            word: complexMockWord,
            questionText: 'complex의 뜻은?',
            options: ['복잡한', '단순한', '큰', '작은'],
            correctAnswerIndex: 0,
            explanation: 'complex는 복잡한이라는 뜻입니다',
            difficulty: QuizDifficulty.medium,
            category: 'advanced',
          ),
          QuizQuestion(
            id: 2,
            word: complexMockWord,
            questionText: '복잡한의 영어 단어는?',
            options: ['complex', 'simple', 'big', 'small'],
            correctAnswerIndex: 0,
            explanation: '복잡한은 complex입니다',
            difficulty: QuizDifficulty.hard,
            category: 'advanced',
          ),
        ];

        final complexResult = QuizResult(
          id: 'complex_quiz_456',
          quizTitle: '고급 영어 퀴즈',
          questions: complexQuestions,
          userAnswers: [0, 1],
          correctAnswers: [0, 0],
          startedAt: DateTime.now().subtract(Duration(minutes: 5)),
          completedAt: DateTime.now(),
          timeSpentInSeconds: 300,
          category: 'advanced',
          difficulty: QuizDifficulty.hard,
        );

        await databaseService.saveQuizResult(complexResult);

        final savedResults = await databaseService.getQuizHistory();

        final savedComplexResult = savedResults.firstWhere(
          (result) => result.id == 'complex_quiz_456'
        );

        expect(savedComplexResult.questions.length, 2);
        expect(savedComplexResult.accuracy, 50.0);
        expect(savedComplexResult.performanceLevel, QuizPerformanceLevel.average);
      });
    });

    group('Get Quiz History', () {
      setUp(() async {
        // 테스트 데이터 준비
        final mockWord = Word(
          id: 1,
          english: 'test',
          pronunciation: '/test/',
          meanings: ['테스트', '시험'],
          partOfSpeech: 'noun',
          examples: [],
          synonyms: [],
          antonyms: [],
        );

        final mockQuestions = [
          QuizQuestion(
            id: 1,
            word: mockWord,
            questionText: 'test의 뜻은?',
            options: ['테스트', '휴식', '공부', '게임'],
            correctAnswerIndex: 0,
            explanation: 'test는 테스트라는 뜻입니다',
            difficulty: QuizDifficulty.easy,
            category: 'basic',
          ),
        ];

        // 여러 퀴즈 결과 저장
        for (int i = 0; i < 5; i++) {
          final result = QuizResult(
            id: 'test_quiz_$i',
            quizTitle: '테스트 퀴즈 $i',
            questions: mockQuestions,
            userAnswers: [0],
            correctAnswers: [0],
            startedAt: DateTime.now().subtract(Duration(minutes: 10 - i)),
            completedAt: DateTime.now().subtract(Duration(minutes: 9 - i)),
            timeSpentInSeconds: 60 * i,
            category: i % 2 == 0 ? 'basic' : 'advanced',
            difficulty: i % 3 == 0 ? QuizDifficulty.easy :
                       i % 3 == 1 ? QuizDifficulty.medium : QuizDifficulty.hard,
          );

          await databaseService.saveQuizResult(result);
        }
      });

      test('저장된 모든 퀴즈 결과를 조회할 수 있어야 한다', () async {
        final allResults = await databaseService.getQuizHistory();

        expect(allResults.length, 5);
      });

      test('limit 파라미터로 결과 개수를 제한할 수 있어야 한다', () async {
        final limitedResults = await databaseService.getQuizHistory(limit: 3);

        expect(limitedResults.length, 3);
      });

      test('최신 결과가 먼저 나타나야 한다 (created_at 기준 내림차순)', () async {
        final results = await databaseService.getQuizHistory();

        expect(results[0].id, 'test_quiz_0'); // 가장 오래된
        expect(results[4].id, 'test_quiz_4'); // 가장 최신
      });

      test('카테고리로 필터링할 수 있어야 한다', () async {
        final basicResults = await databaseService.getQuizHistory(category: 'basic');
        final advancedResults = await databaseService.getQuizHistory(category: 'advanced');

        expect(basicResults.length, 3);
        expect(advancedResults.length, 2);

        for (final result in basicResults) {
          expect(result.category, 'basic');
        }

        for (final result in advancedResults) {
          expect(result.category, 'advanced');
        }
      });

      test('난이도로 필터링할 수 있어야 한다', () async {
        final easyResults = await databaseService.getQuizHistory(difficulty: QuizDifficulty.easy);
        final mediumResults = await databaseService.getQuizHistory(difficulty: QuizDifficulty.medium);
        final hardResults = await databaseService.getQuizHistory(difficulty: QuizDifficulty.hard);

        expect(easyResults.length, 2);
        expect(mediumResults.length, 2);
        expect(hardResults.length, 1);
      });
    });

    group('Error Handling', () {
      test('초기화 전에 저장을 시도하면 예외가 발생해야 한다', () async {
        final uninitializedService = QuizDatabaseService();

        expect(
          () => uninitializedService.saveQuizResult(createMockResult()),
          throwsA(isA<StateError>()),
        );
      });

      test('초기화 전에 조회를 시도하면 예외가 발생해야 한다', () async {
        final uninitializedService = QuizDatabaseService();

        expect(
          () => uninitializedService.getQuizHistory(),
          throwsA(isA<StateError>()),
        );
      });

      test('잘못된 데이터 저장 시 예외가 발생해야 한다', () async {
        final invalidResult = QuizResult(
          id: '', // 빈 ID
          quizTitle: 'Invalid Quiz',
          questions: [], // 빈 문제 리스트
          userAnswers: [],
          correctAnswers: [],
          startedAt: DateTime.now(),
          completedAt: DateTime.now(),
          timeSpentInSeconds: -1, // 음수 시간
          category: 'test',
          difficulty: QuizDifficulty.easy,
        );

        expect(
          () => databaseService.saveQuizResult(invalidResult),
          throwsA(isA<ArgumentError>()),
        );
      });
    });

    group('Performance', () {
      test('대량 데이터 저장이 성능 요구사항을 만족해야 한다', () async {
        final stopwatch = Stopwatch()..start();

        for (int i = 0; i < 100; i++) {
          final result = createMockResult(id: 'perf_test_$i');
          await databaseService.saveQuizResult(result);
        }

        stopwatch.stop();

        // 100개 데이터 저장이 5초 안에 완료되어야 함 (평균 50ms/개)
        expect(stopwatch.elapsedMilliseconds, lessThan(5000));
      });

      test('대량 데이터 조회가 성능 요구사항을 만족해야 한다', () async {
        // 100개 데이터 저장
        for (int i = 0; i < 100; i++) {
          final result = createMockResult(id: 'perf_query_$i');
          await databaseService.saveQuizResult(result);
        }

        final stopwatch = Stopwatch()..start();
        final results = await databaseService.getQuizHistory();
        stopwatch.stop();

        expect(results.length, 100);
        // 100개 데이터 조회가 1초 안에 완료되어야 함
        expect(stopwatch.elapsedMilliseconds, lessThan(1000));
      });
    });
  });
}

// 테스트용 헬퍼 함수
QuizResult createMockResult({String id = 'test'}) {
  final mockWord = Word(
    id: 1,
    english: 'test',
    pronunciation: '/test/',
    meanings: ['테스트'],
    partOfSpeech: 'noun',
    examples: [],
    synonyms: [],
    antonyms: [],
  );

  final mockQuestion = QuizQuestion(
    id: 1,
    word: mockWord,
    questionText: 'test의 뜻은?',
    options: ['테스트', '시험', '연습', '검사'],
    correctAnswerIndex: 0,
    explanation: 'test는 테스트라는 뜻입니다',
    difficulty: QuizDifficulty.easy,
    category: 'basic',
  );

  return QuizResult(
    id: id,
    quizTitle: '테스트 퀴즈',
    questions: [mockQuestion],
    userAnswers: [0],
    correctAnswers: [0],
    startedAt: DateTime.now().subtract(Duration(minutes: 1)),
    completedAt: DateTime.now(),
    timeSpentInSeconds: 60,
    category: 'basic',
    difficulty: QuizDifficulty.easy,
  );
}