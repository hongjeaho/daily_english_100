import 'package:flutter/foundation.dart';
import 'package:daily_english_100/services/quiz_database_service.dart';
import 'package:daily_english_100/models/quiz_result.dart';
import 'package:daily_english_100/models/quiz_question.dart';

/// 퀴즈 이력 서비스
///
/// QuizDatabaseService를 래핑하여 높은 수준의 퀴즈 이력 관리 기능을 제공합니다.
/// - 통계 정보 조회
/// - 성능 분석
/// - 데이터 시각화를 위한 헬퍼 메서드
class QuizHistoryService {
  final QuizDatabaseService _databaseService;

  QuizHistoryService(this._databaseService);

  /// 전체 퀴즈 통계 정보 조회
  Future<QuizStats> getOverallStats() async {
    return await _databaseService.getQuizStats();
  }

  /// 특정 카테고리별 통계 정보 조회
  Future<Map<String, QuizStats>> getStatsByCategory() async {
    // 가능한 카테고리 목록
    final categories = ['basic', 'intermediate', 'advanced', 'all'];
    final Map<String, QuizStats> categoryStats = {};

    for (final category in categories) {
      try {
        final stats = await _databaseService.getQuizStats(category: category);
        categoryStats[category] = stats;
      } catch (e) {
        debugPrint('Error getting stats for category $category: $e');
        categoryStats[category] = QuizStats(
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
    }

    return categoryStats;
  }

  /// 특정 기간 동안의 학습 진도 조회
  Future<List<DailyProgress>> getWeeklyProgress() async {
    final now = DateTime.now();
    final weekAgo = now.subtract(Duration(days: 7));

    final results = await _databaseService.getQuizHistory(
      startDate: weekAgo,
      endDate: now,
    );

    final Map<DateTime, List<QuizResult>> dailyResults = {};

    for (final result in results) {
      final date = DateTime(
        result.completedAt.year,
        result.completedAt.month,
        result.completedAt.day,
      );

      dailyResults[date] = (dailyResults[date] ?? [])..add(result);
    }

    return dailyResults.entries
        .map((entry) => DailyProgress(
              date: entry.key,
              quizzes: entry.value,
              totalQuizzes: entry.value.length,
              averageAccuracy: entry.value.fold<double>(
                0, (sum, r) => sum + r.accuracy
              ) / entry.value.length,
              totalTimeSpent: entry.value.fold<int>(
                0, (sum, r) => sum + r.timeSpentInSeconds
              ),
            ))
        .toList()
      ..sort((a, b) => a.date.compareTo(b.date));
  }

  /// 최근 퀴즈 결과 조회 (최대 N개)
  Future<List<QuizResult>> getRecentQuizzes(int count) async {
    return await _databaseService.getQuizHistory(limit: count);
  }

  /// 최고 점수 퀴즈 결과 조회
  Future<List<QuizResult>> getTopQuizzes(int count) async {
    final allResults = await _databaseService.getQuizHistory();

    allResults.sort((a, b) => b.accuracy.compareTo(a.accuracy));

    return allResults.take(count).toList();
  }

  /// 학습 스트릭(연속 학습 일수) 계산
  Future<int> getCurrentStreak() async {
    final now = DateTime.now();
    DateTime currentDate = DateTime(now.year, now.month, now.day);

    int streak = 0;

    // 과거 30일간 확인
    for (int i = 0; i < 30; i++) {
      final checkDate = currentDate.subtract(Duration(days: i));
      final nextDate = currentDate.subtract(Duration(days: i + 1));

      final dayResults = await _databaseService.getQuizHistory(
        startDate: checkDate,
        endDate: checkDate.add(Duration(days: 1)),
      );

      if (dayResults.isNotEmpty) {
        if (i == 0) {
          // 오늘 퀴즈를 풀었으면 스트릭 시작
          streak++;
        } else {
          // 이전 날에도 퀴즈를 풀었는지 확인
          final previousDayResults = await _databaseService.getQuizHistory(
            startDate: nextDate,
            endDate: nextDate.add(Duration(days: 1)),
          );

          if (previousDayResults.isNotEmpty) {
            streak++;
          } else {
            // 연속성이 끊기면 종료
            break;
          }
        }
      } else if (i == 0) {
        // 오늘 퀴즈를 안 풀었으면 어제부터 확인
        continue;
      } else {
        break;
      }
    }

    return streak;
  }

  /// 성능 레벨별 분포 계산
  Future<Map<String, int>> getPerformanceDistribution() async {
    final allResults = await _databaseService.getQuizHistory();

    final Map<String, int> distribution = {
      'Perfect': 0,
      'Good': 0,
      'Average': 0,
      'Poor': 0,
    };

    for (final result in allResults) {
      final levelName = result.performanceLevel.name;
      distribution[levelName] = (distribution[levelName] ?? 0) + 1;
    }

    return distribution;
  }

  /// 학습 시간 분석 (시간대별 퀴즈 횟수)
  Future<Map<int, int>> getTimeDistribution() async {
    final allResults = await _databaseService.getQuizHistory();

    final Map<int, int> hourlyDistribution = {};

    // 0-23시 초기화
    for (int hour = 0; hour < 24; hour++) {
      hourlyDistribution[hour] = 0;
    }

    for (final result in allResults) {
      final hour = result.completedAt.hour;
      hourlyDistribution[hour] = (hourlyDistribution[hour] ?? 0) + 1;
    }

    return hourlyDistribution;
  }

  /// 개선 추세 계산 (최근 N개 퀴즈 vs 이전 N개 퀴즈)
  Future<LearningTrend> calculateLearningTrend({int compareCount = 10}) async {
    final allResults = await _databaseService.getQuizHistory();

    if (allResults.length < compareCount * 2) {
      return LearningTrend(
        trendType: TrendType.insufficientData,
        recentAverage: 0.0,
        previousAverage: 0.0,
        improvement: 0.0,
      );
    }

    // 최근 퀴즈 (최신순)
    final recentResults = allResults.take(compareCount).toList();
    // 이전 퀴즈
    final previousResults = allResults.skip(compareCount).take(compareCount).toList();

    final recentAverage = recentResults.fold<double>(
      0, (sum, r) => sum + r.accuracy
    ) / recentResults.length;

    final previousAverage = previousResults.fold<double>(
      0, (sum, r) => sum + r.accuracy
    ) / previousResults.length;

    final improvement = recentAverage - previousAverage;

    TrendType trendType;
    if (improvement > 5.0) {
      trendType = TrendType.improving;
    } else if (improvement < -5.0) {
      trendType = TrendType.declining;
    } else {
      trendType = TrendType.stable;
    }

    return LearningTrend(
      trendType: trendType,
      recentAverage: recentAverage,
      previousAverage: previousAverage,
      improvement: improvement,
    );
  }

  /// 퀴즈 결과 삭제
  Future<int> deleteQuizResult(String id) async {
    return await _databaseService.deleteQuizResult(id);
  }

  /// 모든 퀴즈 이력 삭제
  Future<int> clearAllHistory() async {
    return await _databaseService.clearAllQuizResults();
  }

  /// 데이터베이스 크기 확인
  Future<int> getDatabaseSize() async {
    return await _databaseService.getDatabaseSize();
  }
}

/// 일별 학습 진도 모델
class DailyProgress {
  final DateTime date;
  final List<QuizResult> quizzes;
  final int totalQuizzes;
  final double averageAccuracy;
  final int totalTimeSpent;

  const DailyProgress({
    required this.date,
    required this.quizzes,
    required this.totalQuizzes,
    required this.averageAccuracy,
    required this.totalTimeSpent,
  });

  String get formattedDate {
    return '${date.month}/${date.day}';
  }
}

/// 학습 추세 모델
class LearningTrend {
  final TrendType trendType;
  final double recentAverage;
  final double previousAverage;
  final double improvement;

  const LearningTrend({
    required this.trendType,
    required this.recentAverage,
    required this.previousAverage,
    required this.improvement,
  });

  String get trendDescription {
    switch (trendType) {
      case TrendType.improving:
        return '향상 중 (${improvement.toStringAsFixed(1)}% 개선)';
      case TrendType.declining:
        return '하락 중 (${improvement.abs().toStringAsFixed(1)}% 감소)';
      case TrendType.stable:
        return '안정적';
      case TrendType.insufficientData:
        return '데이터 부족';
    }
  }
}

/// 추세 타입 enum
enum TrendType {
  improving,
  declining,
  stable,
  insufficientData,
}