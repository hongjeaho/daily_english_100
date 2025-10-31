import 'package:flutter_test/flutter_test.dart';
import 'package:daily_english_100/models/example.dart';

void main() {
  group('Example Model Tests', () {
    group('Example.fromJson()', () {
      test('유효한 JSON으로 Example 객체 생성 성공', () {
        // Arrange
        final json = {
          'english': 'Hello, how are you?',
          'korean': '안녕하세요, 어떻게 지내세요?'
        };

        // Act
        final example = Example.fromJson(json);

        // Assert
        expect(example.english, equals('Hello, how are you?'));
        expect(example.korean, equals('안녕하세요, 어떻게 지내세요?'));
      });

      test('모든 필드 값 정확하게 매핑 확인', () {
        // Arrange
        final json = {
          'english': 'This is an important meeting',
          'korean': '이것은 중요한 회의입니다'
        };

        // Act
        final example = Example.fromJson(json);

        // Assert
        expect(example.english, equals('This is an important meeting'));
        expect(example.korean, equals('이것은 중요한 회의입니다'));
      });

      test('필수 필드 누락 시 예외 발생', () {
        // Arrange
        final jsonWithoutEnglish = {
          'korean': '테스트입니다'
        };

        final jsonWithoutKorean = {
          'english': 'This is a test'
        };

        // Act & Assert
        expect(() => Example.fromJson(jsonWithoutEnglish), throwsA(isA<TypeError>()));
        expect(() => Example.fromJson(jsonWithoutKorean), throwsA(isA<TypeError>()));
      });

      test('빈 문자열 필드 처리 확인', () {
        // Arrange
        final json = {
          'english': '',
          'korean': ''
        };

        // Act
        final example = Example.fromJson(json);

        // Assert
        expect(example.english, equals(''));
        expect(example.korean, equals(''));
      });
    });

    group('Example.toJson()', () {
      test('Example 객체를 JSON으로 변환 성공', () {
        // Arrange
        final example = Example(
          english: 'I use a computer every day',
          korean: '나는 매일 컴퓨터를 사용합니다'
        );

        // Act
        final json = example.toJson();

        // Assert
        expect(json, isA<Map<String, dynamic>>());
        expect(json['english'], equals('I use a computer every day'));
        expect(json['korean'], equals('나는 매일 컴퓨터를 사용합니다'));
      });

      test('JSON 구조와 데이터 일치 확인', () {
        // Arrange
        final originalJson = {
          'english': 'English is a global language',
          'korean': '영어는 세계적인 언어입니다'
        };

        // Act
        final example = Example.fromJson(originalJson);
        final convertedJson = example.toJson();

        // Assert
        expect(convertedJson['english'], equals(originalJson['english']));
        expect(convertedJson['korean'], equals(originalJson['korean']));
      });
    });

    group('Equality Tests', () {
      test('동일한 데이터의 Example 객체 동등성 확인', () {
        // Arrange
        final example1 = Example(
          english: 'test example',
          korean: '테스트 예문'
        );

        final example2 = Example(
          english: 'test example',
          korean: '테스트 예문'
        );

        // Act & Assert
        expect(example1, equals(example2));
        expect(example1.hashCode, equals(example2.hashCode));
      });

      test('다른 데이터의 Example 객체 비동등성 확인', () {
        // Arrange
        final example1 = Example(
          english: 'first example',
          korean: '첫 번째 예문'
        );

        final example2 = Example(
          english: 'second example',
          korean: '두 번째 예문'
        );

        // Act & Assert
        expect(example1, isNot(equals(example2)));
        expect(example1.hashCode, isNot(equals(example2.hashCode)));
      });

      test('hashCode 일치 확인', () {
        // Arrange
        final example1 = Example(
          english: 'same example',
          korean: '같은 예문'
        );

        final example2 = Example(
          english: 'same example',
          korean: '같은 예문'
        );

        // Act & Assert
        expect(example1.hashCode, equals(example2.hashCode));
      });
    });

    group('toString()', () {
      test('문자열 표현 확인', () {
        // Arrange
        final example = Example(
          english: 'test string',
          korean: '테스트 문자열'
        );

        // Act
        final result = example.toString();

        // Assert
        expect(result, contains('test string'));
        expect(result, contains('테스트 문자열'));
        expect(result, contains('Example'));
      });
    });

    group('copyWith()', () {
      test('일부 필드 수정하여 새 객체 생성', () {
        // Arrange
        final original = Example(
          english: 'original text',
          korean: '원본 텍스트'
        );

        // Act
        final modified = original.copyWith(korean: '수정된 텍스트');

        // Assert
        expect(modified.english, equals('original text'));
        expect(modified.korean, equals('수정된 텍스트'));
        expect(modified, isNot(equals(original)));
      });

      test('모든 필드 수정', () {
        // Arrange
        final original = Example(
          english: 'original',
          korean: '원본'
        );

        // Act
        final modified = original.copyWith(
          english: 'modified',
          korean: '수정본'
        );

        // Assert
        expect(modified.english, equals('modified'));
        expect(modified.korean, equals('수정본'));
      });

      test('수정할 필드가 없으면 동일한 객체 반환', () {
        // Arrange
        final original = Example(
          english: 'same text',
          korean: '같은 텍스트'
        );

        // Act
        final copied = original.copyWith();

        // Assert
        expect(copied, equals(original));
      });
    });
  });
}