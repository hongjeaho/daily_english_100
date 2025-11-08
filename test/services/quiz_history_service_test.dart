import 'package:flutter_test/flutter_test.dart';
import 'package:daily_english_100/services/quiz_history_service.dart';
import 'package:daily_english_100/services/quiz_database_service.dart';

void main() {
  group('QuizHistoryService', () {
    late QuizHistoryService quizHistoryService;

    setUp(() {
      // 단순한 서비스 인스턴스 생성 (데이터베이스 초기화 없이)
      quizHistoryService = QuizHistoryService(QuizDatabaseService());
    });

    group('getOverallStats', () {
      test('기본 통계 정보를 조회할 수 있어야 함', () async {
        // Act
        final stats = await quizHistoryService.getOverallStats();

        // Assert - 데이터베이스가 초기화되지 않아도 기본값을 반환해야 함
        expect(stats, isNotNull);
        expect(stats.totalQuizzes, equals(0));
        expect(stats.bestScore, equals(0));
        expect(stats.worstScore, equals(0));
        expect(stats.averageAccuracy, equals(0.0));
        expect(stats.averageTimeSpent, equals(0));
      });
    });

    group('getStatsByCategory', () {
      test('카테고리별 통계 정보를 조회할 수 있어야 함', () async {
        // Act
        final categoryStats = await quizHistoryService.getStatsByCategory();

        // Assert
        expect(categoryStats, isNotNull);
        expect(categoryStats.keys, contains('basic'));
        expect(categoryStats.keys, contains('intermediate'));
        expect(categoryStats.keys, contains('advanced'));
        expect(categoryStats.keys, contains('all'));

        // 각 카테고리의 기본값 확인
        expect(categoryStats['basic']?.totalQuizzes, equals(0));
        expect(categoryStats['intermediate']?.totalQuizzes, equals(0));
        expect(categoryStats['advanced']?.totalQuizzes, equals(0));
        expect(categoryStats['all']?.totalQuizzes, equals(0));
      });
    });

    group('getWeeklyProgress', () {
      test('주간 진도를 조회할 수 있어야 함', () async {
        // Act
        final weeklyProgress = await quizHistoryService.getWeeklyProgress();

        // Assert
        expect(weeklyProgress, isA<List>());
        // 데이터가 없어도 빈 리스트가 반환되어야 함
        expect(weeklyProgress, isEmpty);
      });
    });

    group('getRecentQuizzes', () {
      test('최근 퀴즈 결과를 조회할 수 있어야 함', () async {
        // Act
        final recentQuizzes = await quizHistoryService.getRecentQuizzes(5);

        // Assert
        expect(recentQuizzes, isA<List>());
        expect(recentQuizzes, isEmpty); // 데이터가 없으므로 빈 리스트
      });

      test('조회 개수를 제한할 수 있어야 함', () async {
        // Act
        final limitedQuizzes = await quizHistoryService.getRecentQuizzes(2);

        // Assert
        expect(limitedQuizzes, isA<List>());
        expect(limitedQuizzes, isEmpty);
        expect(limitedQuizzes.length, lessThanOrEqualTo(2));
      });
    });

    group('getTopQuizzes', () {
      test('최고 점수 퀴즈를 조회할 수 있어야 함', () async {
        // Act
        final topQuizzes = await quizHistoryService.getTopQuizzes(3);

        // Assert
        expect(topQuizzes, isA<List>());
        expect(topQuizzes, isEmpty); // 데이터가 없으므로 빈 리스트
        expect(topQuizzes.length, lessThanOrEqualTo(3));
      });
    });

    group('getCurrentStreak', () {
      test('현재 학습 스트릭을 조회할 수 있어야 함', () async {
        // Act
        final streak = await quizHistoryService.getCurrentStreak();

        // Assert
        expect(streak, equals(0)); // 데이터가 없으므로 0
      });
    });

    group('서비스 인스턴스 생성', () {
      test('QuizHistoryService 인스턴스를 생성할 수 있어야 함', () {
        // Act & Assert
        expect(() => QuizHistoryService(QuizDatabaseService()), returnsNormally);
      });
    });

    group('데이터 무결성성', () {
      test('통계 데이터의 기본값 일관성을 유지해야 함', () async {
        // Act
        final stats = await quizHistoryService.getOverallStats();
        final categoryStats = await quizHistoryService.getStatsByCategory();

        // Assert - 모든 값이 0이어야 함
        expect(stats.averageAccuracy, equals(0.0));
        expect(categoryStats['all']?.averageAccuracy, equals(0.0));
        expect(categoryStats['basic']?.averageAccuracy, equals(0.0));

        // 전체 통계와 'all' 카테고리 통계가 일치해야 함
        expect(categoryStats['all']?.totalQuizzes, equals(stats.totalQuizzes));
      });
    });
  });
}