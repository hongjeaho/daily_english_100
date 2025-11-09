import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:daily_english_100/services/quiz_service.dart';
import 'package:daily_english_100/services/quiz_database_service.dart';
import 'package:daily_english_100/models/quiz_question.dart';
import 'package:daily_english_100/models/quiz_result.dart';

/// 퀴즈 상태를 나타내는 enum
enum QuizStatus {
  /// 퀴즈가 시작되지 않은 초기 상태
  ready,

  /// 퀴즈가 진행 중인 상태
  inProgress,

  /// 퀴즈가 완료된 상태
  completed,
}

/// 퀴즈 상태 관리를 위한 Provider 클래스
///
/// 영어 단어 퀴즈의 전체 라이프사이클을 관리합니다.
/// - 퀴즈 시작 및 초기화
/// - 질문 진행 및 답변 처리
/// - 타이머 관리
/// - 결과 생성 및 상태 추적
class QuizProvider extends ChangeNotifier {
  final QuizService _quizService;
  final QuizDatabaseService _databaseService;
  Timer? _timer;

  // 상태 변수들
  List<QuizQuestion> _questions = [];
  int _currentQuestionIndex = -1;
  List<int> _userAnswers = [];
  QuizStatus _status = QuizStatus.ready;
  int _timeSpentInSeconds = 0;
  QuizResult? _result;

  QuizProvider({
    required QuizService quizService,
    required QuizDatabaseService databaseService,
  })  : _quizService = quizService,
        _databaseService = databaseService;

  // Getters
  QuizStatus get status => _status;
  List<QuizQuestion> get questions => List.unmodifiable(_questions);
  int get currentQuestionIndex => _currentQuestionIndex;
  List<int> get userAnswers => List.unmodifiable(_userAnswers);
  int get timeSpentInSeconds => _timeSpentInSeconds;
  bool get isTimerRunning => _timer?.isActive ?? false;
  QuizResult? get result => _result;

  // 현재 질문 관련 Getters
  QuizQuestion? get currentQuestion {
    if (_currentQuestionIndex < 0 || _currentQuestionIndex >= _questions.length) {
      return null;
    }
    return _questions[_currentQuestionIndex];
  }

  double get progress {
    if (_questions.isEmpty) return 0.0;
    return (_currentQuestionIndex + 1) / _questions.length;
  }

  double get accuracy {
    if (_userAnswers.isEmpty || _questions.isEmpty) return 0.0;

    int correctCount = 0;
    for (int i = 0; i < _userAnswers.length && i < _questions.length; i++) {
      if (_userAnswers[i] == _questions[i].correctAnswerIndex) {
        correctCount++;
      }
    }

    return (correctCount / _userAnswers.length) * 100;
  }

  String get formattedTime {
    final minutes = (_timeSpentInSeconds ~/ 60).toString().padLeft(2, '0');
    final seconds = (_timeSpentInSeconds % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  /// 퀴즈를 시작합니다
  ///
  /// [questionCount] 생성할 퀴즈 문제 수
  /// [category] 퀴즈 카테고리 (기본값: 'all')
  /// [difficulty] 퀴즈 난이도 (기본값: QuizDifficulty.medium)
  ///
  /// 예외:
  /// - StateError: 퀴즈가 이미 진행 중일 경우
  /// - Exception: 퀴즈 생성 실패 시
  ///
  /// 예시:
  /// ```dart
  /// await quizProvider.startQuiz(questionCount: 5);
  /// print(quizProvider.status); // QuizStatus.inProgress
  /// ```
  Future<void> startQuiz({
    required int questionCount,
    String category = 'all',
    QuizDifficulty difficulty = QuizDifficulty.medium,
  }) async {
    if (_status != QuizStatus.ready) {
      throw StateError('퀴즈가 이미 진행 중입니다.');
    }

    try {
      _questions = await _quizService.generateQuiz(questionCount);

      // 빈 질문 목록 체크
      if (_questions.isEmpty) {
        throw Exception('생성된 퀴즈 문제가 없습니다.');
      }

      _userAnswers = List.filled(_questions.length, -1);
      _currentQuestionIndex = 0;
      _timeSpentInSeconds = 0;
      _status = QuizStatus.inProgress;
      _result = null;

      _startTimer();
      notifyListeners();
    } catch (e) {
      _status = QuizStatus.ready;
      notifyListeners();
      rethrow;
    }
  }

  /// 특정 답변을 제출합니다
  ///
  /// [answerIndex] 선택한 답변 인덱스 (0-3)
  ///
  /// 동작:
  /// - 현재 질문에 답변 기록
  /// - 다음 질문으로 자동 이동하지 않음 (사용자가 nextQuestion() 호출해야 함)
  ///
  /// 예외:
  /// - StateError: 퀴즈가 진행 중이 아닐 경우
  /// - RangeError: 답변 인덱스가 범위를 벗어날 경우
  void answerQuestion(int answerIndex) {
    if (_status != QuizStatus.inProgress) {
      throw StateError('퀴즈가 진행 중이 아닙니다.');
    }

    if (answerIndex < 0 || answerIndex >= 4) {
      throw RangeError('답변 인덱스가 범위를 벗어났습니다: $answerIndex');
    }

    _userAnswers[_currentQuestionIndex] = answerIndex;
    notifyListeners();
  }

  /// 현재 질문에 답변이 제출되었는지 확인합니다
  bool get isCurrentQuestionAnswered {
    if (_currentQuestionIndex < 0 || _currentQuestionIndex >= _userAnswers.length) {
      return false;
    }
    return _userAnswers[_currentQuestionIndex] >= 0;
  }

  /// 다음 질문으로 이동합니다
  void nextQuestion() {
    if (_status != QuizStatus.inProgress) return;

    if (_currentQuestionIndex < _questions.length - 1) {
      _currentQuestionIndex++;
    } else {
      // 마지막 질문이면 퀴즈 종료
      endQuiz();
    }
    notifyListeners();
  }

  /// 이전 질문으로 이동합니다
  void previousQuestion() {
    if (_status != QuizStatus.inProgress) return;

    if (_currentQuestionIndex > 0) {
      _currentQuestionIndex--;
      notifyListeners();
    }
  }

  /// 퀴즈를 종료하고 결과를 생성합니다
  ///
  /// 동작:
  /// - 퀴즈 상태를 completed로 변경
  /// - 타이머 정지
  /// - QuizResult 객체 생성 및 저장
  /// - UI 업데이트 통지
  ///
  /// 퀴즈 결과는 [result] getter를 통해 접근할 수 있습니다.
  Future<void> endQuiz() async {
    if (_status != QuizStatus.inProgress) return;

    _status = QuizStatus.completed;
    _stopTimer();

    // QuizResult 생성
    _result = QuizResult(
      id: 'quiz_${DateTime.now().millisecondsSinceEpoch}',
      quizTitle: '영어 단어 퀴즈',
      questions: _questions,
      userAnswers: _userAnswers,
      correctAnswers: _questions.map((q) => q.correctAnswerIndex).toList(),
      startedAt: DateTime.now().subtract(Duration(seconds: _timeSpentInSeconds)),
      completedAt: DateTime.now(),
      timeSpentInSeconds: _timeSpentInSeconds,
      category: 'basic',
      difficulty: QuizDifficulty.medium,
    );

    // 데이터베이스에 결과 저장
    try {
      await _databaseService.saveQuizResult(_result!);
      debugPrint('Quiz result saved successfully to database');
    } catch (e) {
      // 저장 실패 시 사용자 경험 방해하지 않고 로그만 기록
      debugPrint('Failed to save quiz result to database: $e');
      // TODO: 저장 실패 알림을 UI에 표시할 수 있음
    }

    notifyListeners();
  }

  /// 타이머를 일시정지합니다
  void pauseTimer() {
    _stopTimer();
    notifyListeners();
  }

  /// 타이머를 재개합니다
  void resumeTimer() {
    if (_status == QuizStatus.inProgress) {
      _startTimer();
      notifyListeners();
    }
  }

  /// Provider를 정리합니다
  @override
  void dispose() {
    _stopTimer();
    super.dispose();
  }

  // Private 메서드들

  void _startTimer() {
    _stopTimer();
    _timer = Timer.periodic(Duration(seconds: 1), (_) {
      _timeSpentInSeconds++;
      notifyListeners();
    });
  }

  void _stopTimer() {
    _timer?.cancel();
    _timer = null;
  }
}