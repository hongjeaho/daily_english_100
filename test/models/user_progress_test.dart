import 'package:flutter_test/flutter_test.dart';
import 'package:json_annotation/json_annotation.dart';
import 'package:daily_english_100/models/user_progress.dart';

void main() {
  group('UserProgress', () {
    test('should create UserProgress with default values', () {
      // Arrange
      const wordId = 'word_001';

      // Act
      final progress = UserProgress(wordId: wordId);

      // Assert
      expect(progress.wordId, equals(wordId));
      expect(progress.isMemorized, equals(false));
      expect(progress.isFavorite, equals(false));
      expect(progress.reviewCount, equals(0));
      expect(progress.lastReviewedAt, isNull);
    });

    test('should create UserProgress with all values', () {
      // Arrange
      const wordId = 'word_002';
      const isMemorized = true;
      const isFavorite = true;
      const reviewCount = 5;
      final lastReviewedAt = DateTime.now();

      // Act
      final progress = UserProgress(
        wordId: wordId,
        isMemorized: isMemorized,
        isFavorite: isFavorite,
        reviewCount: reviewCount,
        lastReviewedAt: lastReviewedAt,
      );

      // Assert
      expect(progress.wordId, equals(wordId));
      expect(progress.isMemorized, equals(isMemorized));
      expect(progress.isFavorite, equals(isFavorite));
      expect(progress.reviewCount, equals(reviewCount));
      expect(progress.lastReviewedAt, equals(lastReviewedAt));
    });

    test('copyWith should update isMemorized correctly', () {
      // Arrange
      const originalProgress = UserProgress(
        wordId: 'word_001',
        isMemorized: false,
      );

      // Act
      final updatedProgress = originalProgress.copyWith(isMemorized: true);

      // Assert
      expect(updatedProgress.wordId, equals(originalProgress.wordId));
      expect(updatedProgress.isMemorized, equals(true));
      expect(updatedProgress.isFavorite, equals(originalProgress.isFavorite));
      expect(updatedProgress.reviewCount, equals(originalProgress.reviewCount));
      expect(updatedProgress.lastReviewedAt, equals(originalProgress.lastReviewedAt));
    });

    test('copyWith should update isFavorite correctly', () {
      // Arrange
      const originalProgress = UserProgress(
        wordId: 'word_001',
        isFavorite: false,
      );

      // Act
      final updatedProgress = originalProgress.copyWith(isFavorite: true);

      // Assert
      expect(updatedProgress.wordId, equals(originalProgress.wordId));
      expect(updatedProgress.isMemorized, equals(originalProgress.isMemorized));
      expect(updatedProgress.isFavorite, equals(true));
      expect(updatedProgress.reviewCount, equals(originalProgress.reviewCount));
      expect(updatedProgress.lastReviewedAt, equals(originalProgress.lastReviewedAt));
    });

    test('copyWith should increase reviewCount correctly', () {
      // Arrange
      const originalProgress = UserProgress(
        wordId: 'word_001',
        reviewCount: 3,
      );
      final now = DateTime.now();

      // Act
      final updatedProgress = originalProgress.copyWith(
        reviewCount: originalProgress.reviewCount + 1,
        lastReviewedAt: now,
      );

      // Assert
      expect(updatedProgress.wordId, equals(originalProgress.wordId));
      expect(updatedProgress.isMemorized, equals(originalProgress.isMemorized));
      expect(updatedProgress.isFavorite, equals(originalProgress.isFavorite));
      expect(updatedProgress.reviewCount, equals(4));
      expect(updatedProgress.lastReviewedAt, equals(now));
    });

    test('copyWith should update lastReviewedAt correctly', () {
      // Arrange
      const originalProgress = UserProgress(
        wordId: 'word_001',
      );
      final now = DateTime.now();

      // Act
      final updatedProgress = originalProgress.copyWith(lastReviewedAt: now);

      // Assert
      expect(updatedProgress.wordId, equals(originalProgress.wordId));
      expect(updatedProgress.isMemorized, equals(originalProgress.isMemorized));
      expect(updatedProgress.isFavorite, equals(originalProgress.isFavorite));
      expect(updatedProgress.reviewCount, equals(originalProgress.reviewCount));
      expect(updatedProgress.lastReviewedAt, equals(now));
    });

    test('copyWith should not modify original object (immutability)', () {
      // Arrange
      const originalProgress = UserProgress(
        wordId: 'word_001',
        isMemorized: false,
      );

      // Act
      final updatedProgress = originalProgress.copyWith(isMemorized: true);

      // Assert
      expect(originalProgress.isMemorized, equals(false));
      expect(updatedProgress.isMemorized, equals(true));
    });

    test('should have equality based on all properties', () {
      // Arrange
      final now = DateTime.now();
      const progress1 = UserProgress(
        wordId: 'word_001',
        isMemorized: true,
        isFavorite: false,
        reviewCount: 2,
        lastReviewedAt: null,
      );
      const progress2 = UserProgress(
        wordId: 'word_001',
        isMemorized: true,
        isFavorite: false,
        reviewCount: 2,
        lastReviewedAt: null,
      );
      final progress3 = UserProgress(
        wordId: 'word_001',
        isMemorized: false,
        isFavorite: false,
        reviewCount: 2,
        lastReviewedAt: null,
      );

      // Assert
      expect(progress1, equals(progress2));
      expect(progress1, isNot(equals(progress3)));
    });

    test('should have same hashCode for equal objects', () {
      // Arrange
      const progress1 = UserProgress(
        wordId: 'word_001',
        isMemorized: true,
      );
      const progress2 = UserProgress(
        wordId: 'word_001',
        isMemorized: true,
      );

      // Assert
      expect(progress1.hashCode, equals(progress2.hashCode));
    });

    test('should serialize to JSON correctly', () {
      // Arrange
      final now = DateTime.parse('2025-10-31T10:00:00.000Z');
      final progress = UserProgress(
        wordId: 'word_001',
        isMemorized: true,
        isFavorite: false,
        reviewCount: 3,
        lastReviewedAt: now,
      );

      // Act
      final json = progress.toJson();

      // Assert
      expect(json['wordId'], equals('word_001'));
      expect(json['isMemorized'], equals(true));
      expect(json['isFavorite'], equals(false));
      expect(json['reviewCount'], equals(3));
      expect(json['lastReviewedAt'], equals(now.toIso8601String()));
    });

    test('should deserialize from JSON correctly', () {
      // Arrange
      final now = DateTime.parse('2025-10-31T10:00:00.000Z');
      final json = {
        'wordId': 'word_001',
        'isMemorized': true,
        'isFavorite': false,
        'reviewCount': 3,
        'lastReviewedAt': now.toIso8601String(),
      };

      // Act
      final progress = UserProgress.fromJson(json);

      // Assert
      expect(progress.wordId, equals('word_001'));
      expect(progress.isMemorized, equals(true));
      expect(progress.isFavorite, equals(false));
      expect(progress.reviewCount, equals(3));
      expect(progress.lastReviewedAt, equals(now));
    });

    test('should handle null lastReviewedAt in JSON serialization', () {
      // Arrange
      const progress = UserProgress(
        wordId: 'word_001',
        lastReviewedAt: null,
      );

      // Act
      final json = progress.toJson();

      // Assert
      expect(json['wordId'], equals('word_001'));
      expect(json['lastReviewedAt'], isNull);
    });

    test('should handle null lastReviewedAt in JSON deserialization', () {
      // Arrange
      final json = {
        'wordId': 'word_001',
        'lastReviewedAt': null,
      };

      // Act
      final progress = UserProgress.fromJson(json);

      // Assert
      expect(progress.wordId, equals('word_001'));
      expect(progress.lastReviewedAt, isNull);
    });

    test('toString should return meaningful string representation', () {
      // Arrange
      final progress = UserProgress(
        wordId: 'word_001',
        isMemorized: true,
        isFavorite: false,
        reviewCount: 3,
      );

      // Act
      final result = progress.toString();

      // Assert
      expect(result, contains('UserProgress'));
      expect(result, contains('wordId: word_001'));
      expect(result, contains('isMemorized: true'));
      expect(result, contains('isFavorite: false'));
      expect(result, contains('reviewCount: 3'));
    });
  });
}