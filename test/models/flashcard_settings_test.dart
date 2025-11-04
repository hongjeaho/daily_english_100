import 'package:flutter_test/flutter_test.dart';
import 'package:json_annotation/json_annotation.dart';
import 'package:daily_english_100/models/flashcard_settings.dart';

void main() {
  group('FlashcardSettings', () {
    // 테스트용 기본 설정 객체
    final testSettings = FlashcardSettings(
      isRandomOrder: true,
      excludeMemorized: false,
      selectedCategory: '명사',
    );

    group('기본 생성자 테스트', () {
      test('FlashcardSettings 객체가 정상적으로 생성되어야 함', () {
        // Arrange & Act
        final settings = FlashcardSettings(
          isRandomOrder: true,
          excludeMemorized: false,
          selectedCategory: '동사',
        );

        // Assert
        expect(settings.isRandomOrder, true);
        expect(settings.excludeMemorized, false);
        expect(settings.selectedCategory, '동사');
      });

      test('기본값으로 생성된 경우 기본 설정을 가져야 함', () {
        // Arrange & Act
        final settings = const FlashcardSettings(
          isRandomOrder: false,
          excludeMemorized: false,
          selectedCategory: null,
        );

        // Assert
        expect(settings.isRandomOrder, false);
        expect(settings.excludeMemorized, false);
        expect(settings.selectedCategory, null);
      });
    });

    group('JSON 직렬화 테스트', () {
      test('FlashcardSettings를 JSON으로 변환할 수 있어야 함', () {
        // Arrange
        final settings = testSettings;

        // Act
        final json = settings.toJson();

        // Assert
        expect(json['isRandomOrder'], true);
        expect(json['excludeMemorized'], false);
        expect(json['selectedCategory'], '명사');
      });

      test('JSON을 FlashcardSettings로 변환할 수 있어야 함', () {
        // Arrange
        final json = {
          'isRandomOrder': true,
          'excludeMemorized': false,
          'selectedCategory': '명사',
        };

        // Act
        final settings = FlashcardSettings.fromJson(json);

        // Assert
        expect(settings.isRandomOrder, true);
        expect(settings.excludeMemorized, false);
        expect(settings.selectedCategory, '명사');
      });

      test('selectedCategory가 null인 경우 JSON 변환이 정상 처리되어야 함', () {
        // Arrange
        final settings = const FlashcardSettings(
          isRandomOrder: true,
          excludeMemorized: false,
          selectedCategory: null,
        );

        // Act
        final json = settings.toJson();

        // Assert
        expect(json['isRandomOrder'], true);
        expect(json['excludeMemorized'], false);
        expect(json['selectedCategory'], null);
      });

      test('selectedCategory가 null인 JSON을 변환할 수 있어야 함', () {
        // Arrange
        final json = {
          'isRandomOrder': false,
          'excludeMemorized': true,
          'selectedCategory': null,
        };

        // Act
        final settings = FlashcardSettings.fromJson(json);

        // Assert
        expect(settings.isRandomOrder, false);
        expect(settings.excludeMemorized, true);
        expect(settings.selectedCategory, null);
      });
    });

    group('copyWith 테스트', () {
      test('copyWith 메서드로 새로운 객체를 생성할 수 있어야 함', () {
        // Arrange
        final originalSettings = testSettings;

        // Act
        final newSettings = originalSettings.copyWith(
          isRandomOrder: false,
          clearSelectedCategory: true,
        );

        // Assert
        expect(newSettings.isRandomOrder, false);
        expect(newSettings.excludeMemorized, false); // 변경되지 않은 값 유지
        expect(newSettings.selectedCategory, null);
        expect(newSettings, isNot(equals(originalSettings)));
      });

      test('copyWith에 아무 인자도 전달하지 않으면 동일한 객체가 생성되어야 함', () {
        // Arrange
        final originalSettings = testSettings;

        // Act
        final newSettings = originalSettings.copyWith();

        // Assert
        expect(newSettings.isRandomOrder, originalSettings.isRandomOrder);
        expect(newSettings.excludeMemorized, originalSettings.excludeMemorized);
        expect(newSettings.selectedCategory, originalSettings.selectedCategory);
        expect(newSettings, isNot(same(originalSettings))); // 다른 객체 인스턴스
      });
    });

    group('동등성 테스트', () {
      test('동일한 속성값을 가진 객체는 동등해야 함', () {
        // Arrange
        final settings1 = testSettings;
        final settings2 = FlashcardSettings(
          isRandomOrder: true,
          excludeMemorized: false,
          selectedCategory: '명사',
        );

        // Act & Assert
        expect(settings1, equals(settings2));
      });

      test('다른 속성값을 가진 객체는 동등하지 않아야 함', () {
        // Arrange
        final settings1 = testSettings;
        final settings2 = FlashcardSettings(
          isRandomOrder: false, // 다른 값
          excludeMemorized: false,
          selectedCategory: '명사',
        );

        // Act & Assert
        expect(settings1, isNot(equals(settings2)));
      });

      test('selectedCategory가 다른 경우 동등하지 않아야 함', () {
        // Arrange
        final settings1 = testSettings;
        final settings2 = FlashcardSettings(
          isRandomOrder: true,
          excludeMemorized: false,
          selectedCategory: '동사', // 다른 값
        );

        // Act & Assert
        expect(settings1, isNot(equals(settings2)));
      });
    });

    group('toString 테스트', () {
      test('toString 메서드가 유의미한 정보를 반환해야 함', () {
        // Arrange
        final settings = testSettings;

        // Act
        final result = settings.toString();

        // Assert
        expect(result, contains('FlashcardSettings'));
        expect(result, contains('isRandomOrder: true'));
        expect(result, contains('excludeMemorized: false'));
        expect(result, contains('selectedCategory: 명사'));
      });

      test('selectedCategory가 null인 경우도 toString이 정상 작동해야 함', () {
        // Arrange
        final settings = const FlashcardSettings(
          isRandomOrder: true,
          excludeMemorized: false,
          selectedCategory: null,
        );

        // Act
        final result = settings.toString();

        // Assert
        expect(result, contains('selectedCategory: null'));
      });
    });

    group('유효성 검사 테스트', () {
      test('유효한 카테고리 목록에 포함된 값인지 확인할 수 있어야 함', () {
        // Arrange
        final settings = testSettings;

        // Act & Assert
        expect(settings.isValidCategory('명사'), true);
        expect(settings.isValidCategory('동사'), true);
        expect(settings.isValidCategory('형용사'), true);
        expect(settings.isValidCategory('부사'), true);
        expect(settings.isValidCategory('접속사'), true);
        expect(settings.isValidCategory('감탄사'), true);
      });

      test('유효하지 않은 카테고리 값인 경우 false를 반환해야 함', () {
        // Arrange
        final settings = testSettings;

        // Act & Assert
        expect(settings.isValidCategory('invalid'), false);
        expect(settings.isValidCategory(''), false);
        expect(settings.isValidCategory('잘못된 카테고리'), false);
      });

      test('대소문자 구분 없이 유효한 카테고리인지 확인해야 함', () {
        // Arrange
        final settings = testSettings;

        // Act & Assert
        expect(settings.isValidCategory('NOUN'), true);
        expect(settings.isValidCategory('noun'), true);
        expect(settings.isValidCategory('VERB'), true);
        expect(settings.isValidCategory('verb'), true);
      });
    });

    group('엣지 케이스 테스트', () {
      test('모든 속성이 극단값인 경우에도 정상 동작해야 함', () {
        // Arrange & Act
        final settings = const FlashcardSettings(
          isRandomOrder: true,
          excludeMemorized: true,
          selectedCategory: '명사',
        );

        // Assert
        expect(settings.isRandomOrder, true);
        expect(settings.excludeMemorized, true);
        expect(settings.selectedCategory, '명사');
      });

      test('모든 속성이 최소값인 경우에도 정상 동작해야 함', () {
        // Arrange & Act
        final settings = const FlashcardSettings(
          isRandomOrder: false,
          excludeMemorized: false,
          selectedCategory: null,
        );

        // Assert
        expect(settings.isRandomOrder, false);
        expect(settings.excludeMemorized, false);
        expect(settings.selectedCategory, null);
      });

      test('빈 JSON 객체로부터 생성 시 예외가 발생하지 않아야 함', () {
        // Arrange
        final emptyJson = <String, dynamic>{};

        // Act & Assert - 예외가 발생하지 않아야 함
        expect(() => FlashcardSettings.fromJson(emptyJson), returnsNormally);
      });

      test('잘못된 타입의 JSON으로부터 생성 시 기본값으로 처리되어야 함', () {
        // Arrange
        final invalidJson = {
          'isRandomOrder': 'not_boolean', // 잘못된 타입
          'excludeMemorized': 123, // 잘못된 타입
          'selectedCategory': 456, // 잘못된 타입
        };

        // Act & Assert
        final settings = FlashcardSettings.fromJson(invalidJson);

        // 기본값으로 처리되어야 함
        expect(settings.isRandomOrder, false);
        expect(settings.excludeMemorized, false);
        expect(settings.selectedCategory, null);
      });
    });
  });
}