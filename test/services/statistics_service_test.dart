import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:mockito/annotations.dart';
import 'package:daily_english_100/services/statistics_service.dart';
import 'package:daily_english_100/services/progress_service.dart';
import 'package:daily_english_100/services/quiz_history_service.dart';
import 'package:daily_english_100/services/quiz_database_service.dart';
import 'package:daily_english_100/models/word.dart';

import 'statistics_service_test.mocks.dart';

@GenerateMocks([ProgressService, QuizHistoryService, QuizDatabaseService])
void main() {
  group('StatisticsService', () {
    late StatisticsService statisticsService;
    late MockProgressService mockProgressService;
    late MockQuizHistoryService mockQuizHistoryService;
    late MockQuizDatabaseService mockQuizDatabaseService;

    setUp(() {
      mockProgressService = MockProgressService();
      mockQuizHistoryService = MockQuizHistoryService();
      mockQuizDatabaseService = MockQuizDatabaseService();

      statisticsService = StatisticsService(
        progressService: mockProgressService,
        quizHistoryService: mockQuizHistoryService,
      );
    });

    group('getTotalMemorized', () {
      test('should return total count of memorized words', () async {
        // Arrange
        when(mockProgressService.getMemorizedWordsCount())
            .thenAnswer((_) async => 25);

        // Act
        final result = await statisticsService.getTotalMemorized();

        // Assert
        expect(result, equals(25));
        verify(mockProgressService.getMemorizedWordsCount()).called(1);
      });

      test('should return 0 when no words are memorized', () async {
        // Arrange
        when(mockProgressService.getMemorizedWordsCount())
            .thenAnswer((_) async => 0);

        // Act
        final result = await statisticsService.getTotalMemorized();

        // Assert
        expect(result, equals(0));
        verify(mockProgressService.getMemorizedWordsCount()).called(1);
      });
    });

    group('getStreakDays', () {
      test('should return current streak days', () async {
        // Arrange
        when(mockProgressService.getCurrentStreak())
            .thenAnswer((_) async => 7);

        // Act
        final result = await statisticsService.getStreakDays();

        // Assert
        expect(result, equals(7));
        verify(mockProgressService.getCurrentStreak()).called(1);
      });

      test('should return 0 when no streak', () async {
        // Arrange
        when(mockProgressService.getCurrentStreak())
            .thenAnswer((_) async => 0);

        // Act
        final result = await statisticsService.getStreakDays();

        // Assert
        expect(result, equals(0));
        verify(mockProgressService.getCurrentStreak()).called(1);
      });
    });

    group('getWeeklyProgress', () {
      test('should return weekly learning progress data', () async {
        // Arrange
        final weeklyData = {
          'Mon': 5,
          'Tue': 8,
          'Wed': 3,
          'Thu': 12,
          'Fri': 7,
          'Sat': 15,
          'Sun': 9,
        };
        when(mockProgressService.getWeeklyProgress())
            .thenAnswer((_) async => weeklyData);

        // Act
        final result = await statisticsService.getWeeklyProgress();

        // Assert
        expect(result, equals(weeklyData));
        expect(result.length, equals(7));
        expect(result['Mon'], equals(5));
        expect(result['Sun'], equals(9));
        verify(mockProgressService.getWeeklyProgress()).called(1);
      });

      test('should return empty weekly data when no progress', () async {
        // Arrange
        final emptyData = <String, int>{};
        when(mockProgressService.getWeeklyProgress())
            .thenAnswer((_) async => emptyData);

        // Act
        final result = await statisticsService.getWeeklyProgress();

        // Assert
        expect(result, equals(emptyData));
        expect(result.isEmpty, isTrue);
        verify(mockProgressService.getWeeklyProgress()).called(1);
      });
    });

    group('getAverageQuizScore', () {
      test('should return average quiz accuracy from history', () async {
        // Arrange
        final mockStats = QuizStats(
          totalQuizzes: 10,
          averageAccuracy: 85.5,
          averageTimeSpent: 45,
          bestScore: 100,
          worstScore: 60,
          perfectQuizzes: 3,
          goodQuizzes: 5,
          averageQuizzes: 2,
          poorQuizzes: 0,
        );

        when(mockQuizHistoryService.getOverallStats())
            .thenAnswer((_) async => mockStats);

        // Act
        final result = await statisticsService.getAverageQuizScore();

        // Assert
        expect(result, equals(85.5));
        verify(mockQuizHistoryService.getOverallStats()).called(1);
      });

      test('should return 0.0 when no quiz history', () async {
        // Arrange
        final emptyStats = QuizStats(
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

        when(mockQuizHistoryService.getOverallStats())
            .thenAnswer((_) async => emptyStats);

        // Act
        final result = await statisticsService.getAverageQuizScore();

        // Assert
        expect(result, equals(0.0));
        verify(mockQuizHistoryService.getOverallStats()).called(1);
      });
    });

    group('getLearningStats', () {
      test('should return comprehensive learning statistics', () async {
        // Arrange
        when(mockProgressService.getMemorizedWordsCount())
            .thenAnswer((_) async => 30);
        when(mockProgressService.getCurrentStreak())
            .thenAnswer((_) async => 5);
        when(mockProgressService.getWeeklyProgress())
            .thenAnswer((_) async => {
              'Mon': 3, 'Tue': 7, 'Wed': 4, 'Thu': 8, 'Fri': 6, 'Sat': 10, 'Sun': 5,
            });

        final mockQuizStats = QuizStats(
          totalQuizzes: 15,
          averageAccuracy: 78.5,
          averageTimeSpent: 42,
          bestScore: 95,
          worstScore: 55,
          perfectQuizzes: 2,
          goodQuizzes: 8,
          averageQuizzes: 4,
          poorQuizzes: 1,
        );

        when(mockQuizHistoryService.getOverallStats())
            .thenAnswer((_) async => mockQuizStats);

        // Act
        final result = await statisticsService.getLearningStats();

        // Assert
        expect(result.totalMemorized, equals(30));
        expect(result.streakDays, equals(5));
        expect(result.averageQuizScore, equals(78.5));
        expect(result.totalQuizzes, equals(15));
        expect(result.weeklyTotal, equals(43)); // 3+7+4+8+6+10+5

        verify(mockProgressService.getMemorizedWordsCount()).called(greaterThanOrEqualTo(1));
        verify(mockProgressService.getCurrentStreak()).called(greaterThanOrEqualTo(1));
        verify(mockProgressService.getWeeklyProgress()).called(greaterThanOrEqualTo(1));
        verify(mockQuizHistoryService.getOverallStats()).called(greaterThanOrEqualTo(1));
      });
    });

    group('getProgressPercentage', () {
      test('should return correct progress percentage', () async {
        // Arrange
        when(mockProgressService.getMemorizedWordsCount())
            .thenAnswer((_) async => 45);

        // Act
        final result = await statisticsService.getProgressPercentage();

        // Assert
        expect(result, equals(45.0)); // 45/100 * 100
        verify(mockProgressService.getMemorizedWordsCount()).called(1);
      });

      test('should cap progress at 100%', () async {
        // Arrange
        when(mockProgressService.getMemorizedWordsCount())
            .thenAnswer((_) async => 150); // More than total words

        // Act
        final result = await statisticsService.getProgressPercentage();

        // Assert
        expect(result, equals(100.0));
        verify(mockProgressService.getMemorizedWordsCount()).called(1);
      });
    });
  });
}