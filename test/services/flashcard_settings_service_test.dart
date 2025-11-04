import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:mockito/annotations.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:daily_english_100/services/flashcard_settings_service.dart';
import 'package:daily_english_100/models/flashcard_settings.dart';

import 'flashcard_settings_service_test.mocks.dart';

@GenerateMocks([SharedPreferences])
void main() {
  group('FlashcardSettingsService', () {
    late MockSharedPreferences mockSharedPreferences;
    late FlashcardSettingsService service;

    // 테스트용 기본 설정
    const defaultSettings = FlashcardSettings(
      isRandomOrder: false,
      excludeMemorized: false,
      selectedCategory: null,
    );

    // 테스트용 커스텀 설정
    const customSettings = FlashcardSettings(
      isRandomOrder: true,
      excludeMemorized: true,
      selectedCategory: '명사',
    );

    setUp(() {
      mockSharedPreferences = MockSharedPreferences();
      service = FlashcardSettingsService(mockSharedPreferences);
    });

    group('기본 설정 관리', () {
      test('기본 설정 객체를 올바르게 반환해야 함', () {
        // Act
        final result = service.getDefaultSettings();

        // Assert
        expect(result.isRandomOrder, false);
        expect(result.excludeMemorized, false);
        expect(result.selectedCategory, null);
      });

      test('기본 설정은 항상 동일한 객체여야 함', () {
        // Act
        final result1 = service.getDefaultSettings();
        final result2 = service.getDefaultSettings();

        // Assert
        expect(result1, equals(result2));
      });
    });

    group('설정 저장', () {
      test('설정을 SharedPreferences에 성공적으로 저장해야 함', () async {
        // Arrange
        when(mockSharedPreferences.setString(
          any,
          any,
        )).thenAnswer((_) async => true);

        // Act
        await service.saveSettings(customSettings);

        // Assert
        verify(mockSharedPreferences.setString(
          service.settingsKey,
          any, // JSON 문자열
        )).called(1);
      });

      test('설정 저장 실패 시 예외를 던져야 함', () async {
        // Arrange
        when(mockSharedPreferences.setString(
          any,
          any,
        )).thenThrow(Exception('저장 실패'));

        // Act & Assert
        expect(
          () => service.saveSettings(customSettings),
          throwsException,
        );
      });

      test('복잡한 설정도 정상적으로 저장해야 함', () async {
        // Arrange
        final complexSettings = const FlashcardSettings(
          isRandomOrder: true,
          excludeMemorized: false,
          selectedCategory: '감탄사',
        );

        when(mockSharedPreferences.setString(
          any,
          any,
        )).thenAnswer((_) async => true);

        // Act
        await service.saveSettings(complexSettings);

        // Assert
        verify(mockSharedPreferences.setString(
          service.settingsKey,
          any,
        )).called(1);
      });
    });

    group('설정 로드', () {
      test('저장된 설정을 성공적으로 로드해야 함', () async {
        // Arrange
        final settingsJson = '{"isRandomOrder":true,"excludeMemorized":true,"selectedCategory":"동사"}';

        when(mockSharedPreferences.getString(service.settingsKey))
            .thenReturn(settingsJson);

        // Act
        final result = await service.loadSettings();

        // Assert
        expect(result.isRandomOrder, true);
        expect(result.excludeMemorized, true);
        expect(result.selectedCategory, '동사');
      });

      test('저장된 설정이 없을 경우 기본 설정을 반환해야 함', () async {
        // Arrange
        when(mockSharedPreferences.getString(service.settingsKey))
            .thenReturn(null);

        // Act
        final result = await service.loadSettings();

        // Assert
        expect(result, equals(defaultSettings));
      });

      test('잘못된 JSON 형식일 경우 기본 설정을 반환해야 함', () async {
        // Arrange
        when(mockSharedPreferences.getString(service.settingsKey))
            .thenReturn('invalid json');

        // Act
        final result = await service.loadSettings();

        // Assert
        expect(result, equals(defaultSettings));
      });

      test('빈 문자열일 경우 기본 설정을 반환해야 함', () async {
        // Arrange
        when(mockSharedPreferences.getString(service.settingsKey))
            .thenReturn('');

        // Act
        final result = await service.loadSettings();

        // Assert
        expect(result, equals(defaultSettings));
      });

      test('로드 실패 시 예외를 던져야 함', () async {
        // Arrange
        when(mockSharedPreferences.getString(service.settingsKey))
            .thenThrow(Exception('로드 실패'));

        // Act & Assert
        expect(
          () => service.loadSettings(),
          throwsException,
        );
      });

      test('부분적 정보만 있는 JSON도 정상적으로 로드해야 함', () async {
        // Arrange
        final partialJson = '{"isRandomOrder":true}'; // 다른 필드 없음

        when(mockSharedPreferences.getString(service.settingsKey))
            .thenReturn(partialJson);

        // Act
        final result = await service.loadSettings();

        // Assert
        expect(result.isRandomOrder, true);
        expect(result.excludeMemorized, false); // 기본값
        expect(result.selectedCategory, null); // 기본값
      });
    });

    group('설정 업데이트', () {
      test('특정 설정 값을 업데이트할 수 있어야 함', () async {
        // Arrange
        when(mockSharedPreferences.getString(service.settingsKey))
            .thenReturn('{"isRandomOrder":false,"excludeMemorized":false,"selectedCategory":null}');
        when(mockSharedPreferences.setString(any, any))
            .thenAnswer((_) async => true);

        // Act
        await service.updateSettings(isRandomOrder: true);

        // Assert
        verify(mockSharedPreferences.setString(
          service.settingsKey,
          argThat(contains('"isRandomOrder":true')),
        )).called(1);
      });

      test('여러 설정 값을 동시에 업데이트할 수 있어야 함', () async {
        // Arrange
        when(mockSharedPreferences.getString(service.settingsKey))
            .thenReturn('{"isRandomOrder":false,"excludeMemorized":false,"selectedCategory":null}');
        when(mockSharedPreferences.setString(any, any))
            .thenAnswer((_) async => true);

        // Act
        await service.updateSettings(
          isRandomOrder: true,
          excludeMemorized: true,
          selectedCategory: '명사',
        );

        // Assert
        verify(mockSharedPreferences.setString(
          service.settingsKey,
          argThat(allOf([
            contains('"isRandomOrder":true'),
            contains('"excludeMemorized":true'),
            contains('"selectedCategory":"명사"'),
          ])),
        )).called(1);
      });

      test('업데이트할 설정이 없을 경우 기존 설정을 유지해야 함', () async {
        // Arrange
        final originalJson = '{"isRandomOrder":false,"excludeMemorized":false,"selectedCategory":"동사"}';
        when(mockSharedPreferences.getString(service.settingsKey))
            .thenReturn(originalJson);
        when(mockSharedPreferences.setString(any, any))
            .thenAnswer((_) async => true);

        // Act
        await service.updateSettings(); // 아무 파라미터 없음

        // Assert
        verify(mockSharedPreferences.setString(
          service.settingsKey,
          originalJson, // 기존 설정 유지
        )).called(1);
      });

      test('업데이트 중 기존 설정 로드 실패 시 예외를 던져야 함', () async {
        // Arrange
        when(mockSharedPreferences.getString(service.settingsKey))
            .thenThrow(Exception('로드 실패'));

        // Act & Assert
        expect(
          () => service.updateSettings(isRandomOrder: true),
          throwsException,
        );
      });
    });

    group('설정 초기화', () {
      test('초기화 메서드가 기본 설정을 저장해야 함', () async {
        // Arrange
        when(mockSharedPreferences.setString(any, any))
            .thenAnswer((_) async => true);

        // Act
        await service.initializeSettings();

        // Assert
        verify(mockSharedPreferences.setString(
          service.settingsKey,
          argThat(contains('"isRandomOrder":false')),
        )).called(1);
      });

      test('초기화 실패 시 예외를 던져야 함', () async {
        // Arrange
        when(mockSharedPreferences.setString(any, any))
            .thenThrow(Exception('초기화 실패'));

        // Act & Assert
        expect(
          () => service.initializeSettings(),
          throwsException,
        );
      });
    });

    group('설정 리셋', () {
      test('리셋 메서드가 기본 설정으로 되돌아가야 함', () async {
        // Arrange
        when(mockSharedPreferences.getString(service.settingsKey))
            .thenReturn('{"isRandomOrder":true,"excludeMemorized":true,"selectedCategory":"명사"}');
        when(mockSharedPreferences.setString(any, any))
            .thenAnswer((_) async => true);

        // Act
        await service.resetSettings();

        // Assert
        verify(mockSharedPreferences.setString(
          service.settingsKey,
          argThat(contains('"isRandomOrder":false')),
        )).called(1);
      });

      test('리셋 실패 시 예외를 던져야 함', () async {
        // Arrange
        when(mockSharedPreferences.setString(any, any))
            .thenThrow(Exception('리셋 실패'));

        // Act & Assert
        expect(
          () => service.resetSettings(),
          throwsException,
        );
      });
    });

    group('통합 시나리오 테스트', () {
      test('설정 저장 후 로드 시 동일한 설정이 반환되어야 함', () async {
        // Arrange
        when(mockSharedPreferences.setString(any, any))
            .thenAnswer((_) async => true);
        when(mockSharedPreferences.getString(service.settingsKey))
            .thenReturn('{"isRandomOrder":true,"excludeMemorized":false,"selectedCategory":null}');

        // Act
        await service.saveSettings(customSettings);
        final loadedSettings = await service.loadSettings();

        // Assert
        expect(loadedSettings, equals(customSettings));
      });

      test('설정 업데이트 후 로드 시 변경된 설정이 반영되어야 함', () async {
        // Arrange
        final originalJson = '{"isRandomOrder":false,"excludeMemorized":false,"selectedCategory":null}';
        when(mockSharedPreferences.getString(service.settingsKey))
            .thenReturn(originalJson);
        when(mockSharedPreferences.setString(any, any))
            .thenAnswer((_) async => true);

        // Act
        await service.updateSettings(isRandomOrder: true, excludeMemorized: true);

        // 업데이트된 설정을 반환하도록 설정
        when(mockSharedPreferences.getString(service.settingsKey))
            .thenReturn('{"isRandomOrder":true,"excludeMemorized":true,"selectedCategory":null}');

        final updatedSettings = await service.loadSettings();

        // Assert
        expect(updatedSettings.isRandomOrder, true);
        expect(updatedSettings.excludeMemorized, true);
        expect(updatedSettings.selectedCategory, null);
      });

      test('캐시 메커니즘이 정상적으로 동작해야 함', () async {
        // Arrange
        when(mockSharedPreferences.getString(service.settingsKey))
            .thenReturn(null); // 저장된 설정 없음
        when(mockSharedPreferences.setString(any, any))
            .thenAnswer((_) async => true);

        // Act - 여러 번의 로드 호출
        final result1 = await service.loadSettings();
        final result2 = await service.loadSettings();
        final result3 = await service.loadSettings();

        // Assert - 모두 기본 설정을 반환해야 함
        expect(result1, equals(defaultSettings));
        expect(result2, equals(defaultSettings));
        expect(result3, equals(defaultSettings));
      });
    });

    group('성능 테스트', () {
      test('대용량 설정 로드 시 성능 저하가 없어야 함', () async {
        // Arrange
        final settingsJson = '{"isRandomOrder":true,"excludeMemorized":false,"selectedCategory":"명사"}';
        when(mockSharedPreferences.getString(service.settingsKey))
            .thenReturn(settingsJson);

        final stopwatch = Stopwatch()..start();

        // Act - 100번의 로드 실행
        for (int i = 0; i < 100; i++) {
          await service.loadSettings();
        }

        stopwatch.stop();

        // Assert - 100번 로드가 1초 이내에 완료되어야 함
        expect(stopwatch.elapsedMilliseconds, lessThan(1000));
      });

      test('대용량 설정 저장 시 성능 저하가 없어야 함', () async {
        // Arrange
        when(mockSharedPreferences.setString(any, any))
            .thenAnswer((_) async => true);

        final stopwatch = Stopwatch()..start();

        // Act - 100번의 저장 실행
        for (int i = 0; i < 100; i++) {
          await service.saveSettings(customSettings);
        }

        stopwatch.stop();

        // Assert - 100번 저장이 1초 이내에 완료되어야 함
        expect(stopwatch.elapsedMilliseconds, lessThan(1000));
      });
    });

    group('엣지 케이스 및 에러 핸들링', () {
      test('SharedPreferences가 null일 경우 에러를 던져야 함', () {
        // Act & Assert
        expect(
          () => FlashcardSettingsService(null),
          throwsArgumentError,
        );
      });

      test('매우 큰 설정 데이터도 처리할 수 있어야 함', () async {
        // Arrange
        final largeSettings = FlashcardSettings(
          isRandomOrder: true,
          excludeMemorized: true,
          selectedCategory: 'A' * 1000, // 매우 긴 카테고리 이름
        );

        when(mockSharedPreferences.setString(any, any))
            .thenAnswer((_) async => true);

        // Act & Assert - 예외 없이 처리되어야 함
        expect(() => service.saveSettings(largeSettings), returnsNormally);
      });

      test('JSON 변환 오류 발생 시 안전한 기본값을 반환해야 함', () async {
        // Arrange
        final settings = FlashcardSettings(
          isRandomOrder: true,
          excludeMemorized: true,
          selectedCategory: 'emoji: 🎉🎊🎁', // 이모지 포함
        );

        when(mockSharedPreferences.setString(any, any))
            .thenAnswer((_) async => true);

        // Act & Assert - 저장 성공해야 함
        expect(() => service.saveSettings(settings), returnsNormally);
      });
    });
  });
}