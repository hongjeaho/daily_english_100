import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:sqflite/sqflite.dart';
import 'package:daily_english_100/models/quiz_result.dart';
import 'package:daily_english_100/models/quiz_question.dart';
import 'package:daily_english_100/models/word.dart';

/// 퀴즈 통계 정보 모델
class QuizStats {
  final int totalQuizzes;
  final double averageAccuracy;
  final int averageTimeSpent;
  final int bestScore;
  final int worstScore;
  final int perfectQuizzes;
  final int goodQuizzes;
  final int averageQuizzes;
  final int poorQuizzes;

  const QuizStats({
    required this.totalQuizzes,
    required this.averageAccuracy,
    required this.averageTimeSpent,
    required this.bestScore,
    required this.worstScore,
    required this.perfectQuizzes,
    required this.goodQuizzes,
    required this.averageQuizzes,
    required this.poorQuizzes,
  });

  /// 빈 통계 생성자 (기본값)
  QuizStats.empty()
      : totalQuizzes = 0,
        averageAccuracy = 0.0,
        averageTimeSpent = 0,
        bestScore = 0,
        worstScore = 0,
        perfectQuizzes = 0,
        goodQuizzes = 0,
        averageQuizzes = 0,
        poorQuizzes = 0;

  @override
  String toString() {
    return 'QuizStats('
        'total: $totalQuizzes, '
        'avgAccuracy: ${averageAccuracy.toStringAsFixed(1)}%, '
        'avgTime: ${averageTimeSpent}s, '
        'bestScore: $bestScore, '
        'worstScore: $worstScore, '
        'perfect: $perfectQuizzes, '
        'good: $goodQuizzes, '
        'average: $averageQuizzes, '
        'poor: $poorQuizzes'
        ')';
  }
}

/// 퀴즈 결과 데이터베이스 서비스
///
/// SQLite를 사용하여 퀴즈 결과를 영구적으로 저장하고 관리합니다.
/// - 퀴즈 결과 저장
/// - 퀴즈 이력 조회
/// - 카테고리 및 난이도별 필터링
class QuizDatabaseService {
  Database? _database;
  bool _isInitialized = false;

  static const String _tableName = 'quiz_results';

  /// 데이터베이스가 초기화되었는지 확인
  bool get isInitialized => _isInitialized;

  /// 데이터베이스 초기화
  Future<void> init(String path) async {
    if (_isInitialized) return;

    _database = await openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
      onConfigure: _onConfigure,
    );

    _isInitialized = true;
  }

  /// 데이터베이스 설정
  Future<void> _onConfigure(Database db) async {
    await db.execute('PRAGMA foreign_keys = ON');
  }

  /// 테이블 생성
  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE $_tableName (
        id TEXT PRIMARY KEY,
        quiz_title TEXT NOT NULL,
        questions TEXT NOT NULL,
        user_answers TEXT NOT NULL,
        correct_answers TEXT NOT NULL,
        started_at INTEGER NOT NULL,
        completed_at INTEGER NOT NULL,
        time_spent_seconds INTEGER NOT NULL,
        category TEXT NOT NULL,
        difficulty TEXT NOT NULL,
        accuracy REAL NOT NULL,
        performance_level TEXT NOT NULL,
        created_at INTEGER NOT NULL DEFAULT (strftime('%s', 'now'))
      )
    ''');

    // 성능 최적화를 위한 인덱스 생성
    await db.execute('CREATE INDEX idx_created_at ON $_tableName (created_at DESC)');
    await db.execute('CREATE INDEX idx_category ON $_tableName (category)');
    await db.execute('CREATE INDEX idx_difficulty ON $_tableName (difficulty)');
  }

  /// 퀴즈 결과 저장
  Future<String> saveQuizResult(QuizResult result) async {
    if (!_isInitialized) {
      throw StateError('Database not initialized. Call init() first.');
    }

    // 데이터 유효성 검사
    _validateQuizResult(result);

    try {
      await _database!.insert(
        _tableName,
        _quizResultToMap(result),
        conflictAlgorithm: ConflictAlgorithm.fail,
      );

      // 성공 시 원래 ID 반환
      return result.id;
    } catch (e) {
      throw Exception('Failed to save quiz result: $e');
    }
  }

  /// 퀴즈 이력 조회
  Future<List<QuizResult>> getQuizHistory({
    int? limit,
    String? category,
    QuizDifficulty? difficulty,
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    if (!_isInitialized) {
      throw StateError('Database not initialized. Call init() first.');
    }

    final List<String> whereConditions = [];
    final List<dynamic> whereArgs = [];

    if (category != null) {
      whereConditions.add('category = ?');
      whereArgs.add(category);
    }

    if (difficulty != null) {
      whereConditions.add('difficulty = ?');
      whereArgs.add(difficulty.name);
    }

    if (startDate != null) {
      whereConditions.add('created_at >= ?');
      whereArgs.add(startDate.millisecondsSinceEpoch ~/ 1000);
    }

    if (endDate != null) {
      whereConditions.add('created_at <= ?');
      whereArgs.add(endDate.millisecondsSinceEpoch ~/ 1000);
    }

    final String? whereClause = whereConditions.isNotEmpty
        ? whereConditions.join(' AND ')
        : null;

    try {
      final List<Map<String, dynamic>> maps = await _database!.query(
        _tableName,
        where: whereClause,
        whereArgs: whereArgs.isNotEmpty ? whereArgs : null,
        orderBy: 'created_at DESC',
        limit: limit,
      );

      return maps.map((map) => _mapToQuizResult(map)).toList();
    } catch (e) {
      debugPrint('Error fetching quiz history: $e');
      rethrow;
    }
  }

  /// 데이터베이스 연결 종료
  Future<void> close() async {
    if (_database != null) {
      await _database!.close();
      _database = null;
      _isInitialized = false;
    }
  }

  /// 통계 정보 조회
  Future<QuizStats> getQuizStats({
    String? category,
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    final results = await getQuizHistory(
      category: category,
      startDate: startDate,
      endDate: endDate,
    );

    if (results.isEmpty) {
      return QuizStats(
        totalQuizzes: 0,
        averageAccuracy: 0.0,
        averageTimeSpent: 0,
        bestScore: 0,
        worstScore: 0,
        perfectQuizzes: 0,
        goodQuizzes: 0,
        averageQuizzes: 0,
        poorQuizzes: 0,
      );
    }

    final totalQuizzes = results.length;
    final totalAccuracy = results.fold<double>(
      0, (sum, result) => sum + result.accuracy
    );
    final totalTimeSpent = results.fold<int>(
      0, (sum, result) => sum + result.timeSpentInSeconds
    );

    final scores = results.map((r) => r.accuracy.round()).toList();
    scores.sort();

    final perfectQuizzes = results.where(
      (r) => r.performanceLevel == QuizPerformanceLevel.perfect
    ).length;
    final goodQuizzes = results.where(
      (r) => r.performanceLevel == QuizPerformanceLevel.good
    ).length;
    final averageQuizzes = results.where(
      (r) => r.performanceLevel == QuizPerformanceLevel.average
    ).length;
    final poorQuizzes = results.where(
      (r) => r.performanceLevel == QuizPerformanceLevel.poor
    ).length;

    return QuizStats(
      totalQuizzes: totalQuizzes,
      averageAccuracy: totalAccuracy / totalQuizzes,
      averageTimeSpent: totalTimeSpent ~/ totalQuizzes,
      bestScore: scores.last,
      worstScore: scores.first,
      perfectQuizzes: perfectQuizzes,
      goodQuizzes: goodQuizzes,
      averageQuizzes: averageQuizzes,
      poorQuizzes: poorQuizzes,
    );
  }

  /// 퀴즈 결과 삭제
  Future<int> deleteQuizResult(String id) async {
    if (!_isInitialized) {
      throw StateError('Database not initialized. Call init() first.');
    }

    try {
      return await _database!.delete(
        _tableName,
        where: 'id = ?',
        whereArgs: [id],
      );
    } catch (e) {
      debugPrint('Error deleting quiz result: $e');
      rethrow;
    }
  }

  /// 모든 퀴즈 결과 삭제
  Future<int> clearAllQuizResults() async {
    if (!_isInitialized) {
      throw StateError('Database not initialized. Call init() first.');
    }

    try {
      return await _database!.delete(_tableName);
    } catch (e) {
      debugPrint('Error clearing quiz results: $e');
      rethrow;
    }
  }

  /// 데이터베이스 크기 확인 (바이트)
  Future<int> getDatabaseSize() async {
    if (!_isInitialized) {
      throw StateError('Database not initialized. Call init() first.');
    }

    try {
      final result = await _database!.rawQuery('PRAGMA page_size');
      final pageSize = result.first['page_size'] as int;

      final pageCountResult = await _database!.rawQuery('PRAGMA page_count');
      final pageCount = pageCountResult.first['page_count'] as int;

      return pageSize * pageCount;
    } catch (e) {
      debugPrint('Error getting database size: $e');
      return 0;
    }
  }

  /// QuizResult를 Map으로 변환
  Map<String, dynamic> _quizResultToMap(QuizResult result) {
    return {
      'id': result.id,
      'quiz_title': result.quizTitle,
      'questions': _encodeQuestions(result.questions),
      'user_answers': _encodeAnswers(result.userAnswers),
      'correct_answers': _encodeAnswers(result.correctAnswers),
      'started_at': result.startedAt.millisecondsSinceEpoch ~/ 1000,
      'completed_at': result.completedAt.millisecondsSinceEpoch ~/ 1000,
      'time_spent_seconds': result.timeSpentInSeconds,
      'category': result.category,
      'difficulty': result.difficulty.name,
      'accuracy': result.accuracy,
      'performance_level': result.performanceLevel.name,
    };
  }

  /// DB Map을 QuizResult로 변환
  QuizResult _mapToQuizResult(Map<String, dynamic> map) {
    return QuizResult(
      id: map['id'] as String,
      quizTitle: map['quiz_title'] as String,
      questions: _decodeQuestions(map['questions'] as String),
      userAnswers: _decodeAnswers(map['user_answers'] as String),
      correctAnswers: _decodeAnswers(map['correct_answers'] as String),
      startedAt: DateTime.fromMillisecondsSinceEpoch(
        (map['started_at'] as int) * 1000,
      ),
      completedAt: DateTime.fromMillisecondsSinceEpoch(
        (map['completed_at'] as int) * 1000,
      ),
      timeSpentInSeconds: map['time_spent_seconds'] as int,
      category: map['category'] as String,
      difficulty: QuizDifficulty.values.firstWhere(
        (e) => e.name == map['difficulty'],
        orElse: () => QuizDifficulty.medium,
      ),
    );
  }

  /// QuizQuestion 리스트를 JSON 문자열로 인코딩
  String _encodeQuestions(List<QuizQuestion> questions) {
    final List<Map<String, dynamic>> encoded = questions.map((q) => {
      'id': q.id,
      'word': {
        'id': q.word.id,
        'english': q.word.english,
        'pronunciation': q.word.pronunciation,
        'meanings': q.word.meanings,
        'partOfSpeech': q.word.partOfSpeech,
        'examples': q.word.examples,
        'synonyms': q.word.synonyms,
        'antonyms': q.word.antonyms,
      },
      'questionText': q.questionText,
      'options': q.options,
      'correctAnswerIndex': q.correctAnswerIndex,
      'explanation': q.explanation,
      'difficulty': q.difficulty.name,
      'category': q.category,
    }).toList();

    return jsonEncode(encoded);
  }

  /// JSON 문자열을 QuizQuestion 리스트로 디코딩
  List<QuizQuestion> _decodeQuestions(String encoded) {
    try {
      final List<dynamic> decoded = jsonDecode(encoded);

      return decoded.map((item) {
        final Map<String, dynamic> data = item as Map<String, dynamic>;
        final Map<String, dynamic> wordData = data['word'] as Map<String, dynamic>;

        return QuizQuestion(
          id: data['id'] as int,
          word: Word(
            id: wordData['id'] as int,
            english: wordData['english'] as String,
            pronunciation: wordData['pronunciation'] as String,
            meanings: List<String>.from(wordData['meanings'] as List),
            partOfSpeech: wordData['partOfSpeech'] as String,
            examples: List<Map<String, String>>.from(
              (wordData['examples'] as List).map((e) => Map<String, String>.from(e))
            ),
            synonyms: List<String>.from(wordData['synonyms'] as List),
            antonyms: List<String>.from(wordData['antonyms'] as List),
          ),
          questionText: data['questionText'] as String,
          options: List<String>.from(data['options'] as List),
          correctAnswerIndex: data['correctAnswerIndex'] as int,
          explanation: data['explanation'] as String,
          difficulty: QuizDifficulty.values.firstWhere(
            (e) => e.name == data['difficulty'],
            orElse: () => QuizDifficulty.medium,
          ),
          category: data['category'] as String,
        );
      }).toList();
    } catch (e) {
      debugPrint('Failed to decode questions: $e');
      return [];
    }
  }

  /// 정답 리스트를 JSON 문자열로 인코딩
  String _encodeAnswers(List<int> answers) {
    return jsonEncode(answers);
  }

  /// JSON 문자열을 정답 리스트로 디코딩
  List<int> _decodeAnswers(String encoded) {
    try {
      final List<dynamic> decoded = jsonDecode(encoded);
      return decoded.cast<int>();
    } catch (e) {
      debugPrint('Failed to decode answers: $e');
      return [];
    }
  }

  /// QuizResult 데이터 유효성 검사
  void _validateQuizResult(QuizResult result) {
    if (result.id.isEmpty) {
      throw ArgumentError('QuizResult ID cannot be empty');
    }

    if (result.questions.isEmpty) {
      throw ArgumentError('QuizResult questions cannot be empty');
    }

    if (result.userAnswers.length != result.questions.length) {
      throw ArgumentError('User answers length must match questions length');
    }

    if (result.correctAnswers.length != result.questions.length) {
      throw ArgumentError('Correct answers length must match questions length');
    }

    if (result.timeSpentInSeconds < 0) {
      throw ArgumentError('Time spent cannot be negative');
    }

    if (result.completedAt.isBefore(result.startedAt)) {
      throw ArgumentError('Completion time cannot be before start time');
    }
  }
}