import 'package:flutter/foundation.dart';
import 'package:daily_english_100/services/progress_service.dart';
import 'package:daily_english_100/services/quiz_history_service.dart';
import 'package:daily_english_100/services/quiz_database_service.dart';

/// 학습 통계 서비스
///
/// ProgressService와 QuizHistoryService를 활용하여 종합적인 학습 통계를 제공합니다.
/// - 단어 암기 통계
/// - 학습 연속 일수
/// - 주간 학습 진도
/// - 퀴즈 성능 분석
class StatisticsService {
  final ProgressService _progressService;
  final QuizHistoryService _quizHistoryService;

  /// 전체 단어 수 (100개 단어)
  static const int _totalWords = 100;

  /// 진도율 계산 상수
  static const double _percentageMultiplier = 100.0;
  static const double _minPercentage = 0.0;
  static const double _maxPercentage = 100.0;

  /// StatisticsService 생성자
  ///
  /// [_progressService] 단어 학습 진도 관리 서비스
  /// [_quizHistoryService] 퀴즈 이력 관리 서비스
  StatisticsService({
    required ProgressService progressService,
    required QuizHistoryService quizHistoryService,
  })  : _progressService = progressService,
        _quizHistoryService = quizHistoryService;

  /// ProgressService에 안전한 접근을 위한 헬퍼 메서드
  Future<T> _safeExecute<T>(
    String operation,
    T defaultValue,
    Future<T> Function() operationFunc,
  ) async {
    try {
      return await operationFunc();
    } catch (e, stackTrace) {
      debugPrint('Error during $operation: $e');
      debugPrint('Stack trace: $stackTrace');
      return defaultValue;
    }
  }

  /// 암기된 단어 총개수 반환
  ///
  /// 반환값: 현재 암기된 단어의 총 수
  Future<int> getTotalMemorized() async {
    return _safeExecute(
      'getting total memorized words',
      0,
      () => _progressService.getMemorizedWordsCount(),
    );
  }

  /// 학습 연속 일수 반환
  ///
  /// 반환값: 현재 학습 연속 일수 (일)
  Future<int> getStreakDays() async {
    return _safeExecute(
      'getting streak days',
      0,
      () => _progressService.getCurrentStreak(),
    );
  }

  /// 주간 학습 진도 데이터 반환
  ///
  /// 반환값: 요일별 학습 단어 수 Map
  ///
  /// 예시: {'Mon': 5, 'Tue': 8, 'Wed': 3, 'Thu': 12, ...}
  Future<Map<String, int>> getWeeklyProgress() async {
    return _safeExecute(
      'getting weekly progress',
      <String, int>{},
      () => _progressService.getWeeklyProgress(),
    );
  }

  /// 퀴즈 통계 정보 안전하게 가져오기
  Future<QuizStats> _getQuizStatsSafely() async {
    return _safeExecute(
      'getting quiz stats',
      QuizStats.empty(),
      () => _quizHistoryService.getOverallStats(),
    );
  }

  /// 평균 퀴즈 점수 반환
  ///
  /// 반환값: 전체 퀴즈의 평균 정확도 (0.0 ~ 100.0)
  Future<double> getAverageQuizScore() async {
    final stats = await _getQuizStatsSafely();
    return stats.averageAccuracy;
  }

  /// 학습 진도율 반환
  ///
  /// 반환값: 전체 단어 대비 암기된 단어의 백분율 (0.0 ~ 100.0)
  Future<double> getProgressPercentage() async {
    try {
      final memorized = await getTotalMemorized();
      final percentage = (memorized / _totalWords) * _percentageMultiplier;
      return percentage.clamp(_minPercentage, _maxPercentage);
    } catch (e) {
      debugPrint('Error calculating progress percentage: $e');
      return _minPercentage;
    }
  }

  /// 주간 학습량 계산
  int _calculateWeeklyTotal(Map<String, int> weeklyProgress) {
    return weeklyProgress.values.fold(0, (sum, count) => sum + count);
  }

  /// 종합 학습 통계 정보 반환
  ///
  /// 반환값: 모든 주요 학습 통계를 포함하는 LearningStats 객체
  Future<LearningStats> getLearningStats() async {
    try {
      // 병렬 실행으로 성능 최적화
      final results = await Future.wait([
        getTotalMemorized(),
        getStreakDays(),
        getWeeklyProgress(),
        getAverageQuizScore(),
        _getQuizStatsSafely(),
        getProgressPercentage(),
      ]);

      final totalMemorized = results[0] as int;
      final streakDays = results[1] as int;
      final weeklyProgress = results[2] as Map<String, int>;
      final averageQuizScore = results[3] as double;
      final quizStats = results[4] as QuizStats;
      final progressPercentage = results[5] as double;

      // 주간 총 학습량 계산
      final weeklyTotal = _calculateWeeklyTotal(weeklyProgress);

      return LearningStats(
        totalMemorized: totalMemorized,
        streakDays: streakDays,
        weeklyProgress: weeklyProgress,
        weeklyTotal: weeklyTotal,
        averageQuizScore: averageQuizScore,
        totalQuizzes: quizStats.totalQuizzes,
        progressPercentage: progressPercentage,
        bestQuizScore: quizStats.bestScore,
        worstQuizScore: quizStats.worstScore,
        perfectQuizzes: quizStats.perfectQuizzes,
        averageQuizTime: quizStats.averageTimeSpent,
        goodQuizzes: quizStats.goodQuizzes,
        averageQuizzes: quizStats.averageQuizzes,
        poorQuizzes: quizStats.poorQuizzes,
      );
    } catch (e, stackTrace) {
      debugPrint('Error getting comprehensive learning stats: $e');
      debugPrint('Stack trace: $stackTrace');
      return LearningStats.empty;
    }
  }
}

/// 학습 통계 데이터 모델
///
/// 앱의 모든 주요 학습 지표를 포함하는 종합 통계 정보
class LearningStats {
  /// 암기된 단어 총개수
  final int totalMemorized;

  /// 학습 연속 일수
  final int streakDays;

  /// 주간 학습 진도 (요일별 학습 단어 수)
  final Map<String, int> weeklyProgress;

  /// 주간 총 학습량
  final int weeklyTotal;

  /// 평균 퀴즈 점수 (정확도)
  final double averageQuizScore;

  /// 전체 퀴즈 참여 횟수
  final int totalQuizzes;

  /// 학습 진도율 (0.0 ~ 100.0)
  final double progressPercentage;

  /// 최고 퀴즈 점수
  final int bestQuizScore;

  /// 최저 퀴즈 점수
  final int worstQuizScore;

  /// 완벽한 퀴즈 (100점) 횟수
  final int perfectQuizzes;

  /// 평균 퀴즈 시간 (초)
  final int averageQuizTime;

  /// 좋은 성적의 퀴즈 횟수
  final int goodQuizzes;

  /// 보통 성적의 퀴즈 횟수
  final int averageQuizzes;

  /// 부족한 성적의 퀴즈 횟수
  final int poorQuizzes;

  /// LearningStats 생성자
  const LearningStats({
    required this.totalMemorized,
    required this.streakDays,
    required this.weeklyProgress,
    required this.weeklyTotal,
    required this.averageQuizScore,
    required this.totalQuizzes,
    required this.progressPercentage,
    required this.bestQuizScore,
    required this.worstQuizScore,
    required this.perfectQuizzes,
    required this.averageQuizTime,
    required this.goodQuizzes,
    required this.averageQuizzes,
    required this.poorQuizzes,
  });

  /// 빈 학습 통계 생성자
  static const LearningStats empty = LearningStats(
    totalMemorized: 0,
    streakDays: 0,
    weeklyProgress: <String, int>{},
    weeklyTotal: 0,
    averageQuizScore: 0.0,
    totalQuizzes: 0,
    progressPercentage: 0.0,
    bestQuizScore: 0,
    worstQuizScore: 0,
    perfectQuizzes: 0,
    averageQuizTime: 0,
    goodQuizzes: 0,
    averageQuizzes: 0,
    poorQuizzes: 0,
  );

  @override
  String toString() {
    return 'LearningStats('
        'totalMemorized: $totalMemorized, '
        'streakDays: $streakDays, '
        'weeklyTotal: $weeklyTotal, '
        'averageQuizScore: $averageQuizScore, '
        'totalQuizzes: $totalQuizzes, '
        'progressPercentage: $progressPercentage, '
        'bestQuizScore: $bestQuizScore, '
        'worstQuizScore: $worstQuizScore, '
        'perfectQuizzes: $perfectQuizzes, '
        'averageQuizTime: $averageQuizTime'
        ')';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is LearningStats &&
        other.totalMemorized == totalMemorized &&
        other.streakDays == streakDays &&
        other.weeklyProgress == weeklyProgress &&
        other.weeklyTotal == weeklyTotal &&
        other.averageQuizScore == averageQuizScore &&
        other.totalQuizzes == totalQuizzes &&
        other.progressPercentage == progressPercentage &&
        other.bestQuizScore == bestQuizScore &&
        other.worstQuizScore == worstQuizScore &&
        other.perfectQuizzes == perfectQuizzes &&
        other.averageQuizTime == averageQuizTime;
  }

  @override
  int get hashCode {
    return Object.hash(
      totalMemorized,
      streakDays,
      weeklyProgress,
      weeklyTotal,
      averageQuizScore,
      totalQuizzes,
      progressPercentage,
      bestQuizScore,
      worstQuizScore,
      perfectQuizzes,
      averageQuizTime,
    );
  }
}