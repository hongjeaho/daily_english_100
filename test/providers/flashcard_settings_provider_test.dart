import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:mockito/annotations.dart';
import 'package:provider/provider.dart';
import 'package:daily_english_100/providers/flashcard_settings_provider.dart';
import 'package:daily_english_100/services/flashcard_settings_service.dart';
import 'package:daily_english_100/models/flashcard_settings.dart';

import 'flashcard_settings_provider_test.mocks.dart';

@GenerateMocks([FlashcardSettingsService])
void main() {
  group('FlashcardSettingsProvider', () {
    late MockFlashcardSettingsService mockService;
    late FlashcardSettingsProvider provider;
    late FlashcardSettings testSettings;

    setUp(() {
      mockService = MockFlashcardSettingsService();
      provider = FlashcardSettingsProvider(mockService);
      testSettings = const FlashcardSettings(
        isRandomOrder: true,
        excludeMemorized: false,
        selectedCategory: '명사',
      );
    });

    group('초기화', () {
      test('provider 생성 시 기본 설정으로 초기화되어야 함', () {
        // Arrange
        when(mockService.getDefaultSettings()).thenReturn(const FlashcardSettings(
          isRandomOrder: false,
          excludeMemorized: false,
          selectedCategory: null,
        ));

        // Act
        provider = FlashcardSettingsProvider(mockService);

        // Assert
        expect(provider.settings.isRandomOrder, false);
        expect(provider.settings.excludeMemorized, false);
        expect(provider.settings.selectedCategory, null);
      });

      test('initializeSettings 호출 시 서비스 초기화를 해야 함', () async {
        // Arrange
        when(mockService.getDefaultSettings()).thenReturn(const FlashcardSettings(
          isRandomOrder: false,
          excludeMemorized: false,
          selectedCategory: null,
        ));
        when(mockService.initializeSettings()).thenAnswer((_) async {});

        // Act
        await provider.initializeSettings();

        // Assert
        verify(mockService.initializeSettings()).called(1);
      });

      test('loadSettings 호출 시 설정을 로드해야 함', () async {
        // Arrange
        when(mockService.loadSettings()).thenAnswer((_) async => const FlashcardSettings(
          isRandomOrder: true,
          excludeMemorized: true,
          selectedCategory: '동사',
        ));

        // Act
        await provider.loadSettings();

        // Assert
        expect(provider.settings.isRandomOrder, true);
        expect(provider.settings.excludeMemorized, true);
        expect(provider.settings.selectedCategory, '동사');
        verify(mockService.loadSettings()).called(1);
      });

      test('loadSettings 실패 시 기본 설정으로 유지되어야 함', () async {
        // Arrange
        when(mockService.loadSettings()).thenThrow(Exception('로드 실패'));

        // Act
        await provider.loadSettings();

        // Assert
        expect(provider.settings.isRandomOrder, false);
        expect(provider.settings.excludeMemorized, false);
        expect(provider.settings.selectedCategory, null);
      });
    });

    group('설정 업데이트', () {
      test('단일 설정값을 업데이트할 수 있어야 함', () async {
        // Arrange
        when(mockService.getDefaultSettings()).thenReturn(const FlashcardSettings(
          isRandomOrder: false,
          excludeMemorized: false,
          selectedCategory: null,
        ));
        when(mockService.updateSettings(isRandomOrder: true))
            .thenAnswer((_) async {});

        // Act
        await provider.updateSettings(isRandomOrder: true);

        // Assert
        expect(provider.settings.isRandomOrder, true);
        expect(provider.settings.excludeMemorized, false);
        expect(provider.settings.selectedCategory, null);
        verify(mockService.updateSettings(isRandomOrder: true)).called(1);
        verify(mockService.updateSettings()).called(1);
      });

      test('여러 설정값을 동시에 업데이트할 수 있어야 함', () async {
        // Arrange
        when(mockService.getDefaultSettings()).thenReturn(const FlashcardSettings(
          isRandomOrder: false,
          excludeMemorized: false,
          selectedCategory: null,
        ));
        when(mockService.updateSettings(
          isRandomOrder: true,
          excludeMemorized: true,
          selectedCategory: '명사',
        )).thenAnswer((_) async {});

        // Act
        await provider.updateSettings(
          isRandomOrder: true,
          excludeMemorized: true,
          selectedCategory: '명사',
        );

        // Assert
        expect(provider.settings.isRandomOrder, true);
        expect(provider.settings.excludeMemorized, true);
        expect(provider.settings.selectedCategory, '명사');
        verify(mockService.updateSettings(
          isRandomOrder: true,
          excludeMemorized: true,
          selectedCategory: '명사',
        )).called(1);
      });

      test('업데이트 후 notifyListeners가 호출되어야 함', () async {
        // Arrange
        when(mockService.getDefaultSettings()).thenReturn(const FlashcardSettings(
          isRandomOrder: false,
          excludeMemorized: false,
          selectedCategory: null,
        ));
        when(mockService.updateSettings(isRandomOrder: true))
            .thenAnswer((_) async {});

        bool notified = false;
        provider.addListener(() {
          notified = true;
        });

        // Act
        await provider.updateSettings(isRandomOrder: true);

        // Assert
        expect(notified, true);
      });

      test('업데이트 실패 시 예외를 던져야 함', () async {
        // Arrange
        when(mockService.getDefaultSettings()).thenReturn(const FlashcardSettings(
          isRandomOrder: false,
          excludeMemorized: false,
          selectedCategory: null,
        ));
        when(mockService.updateSettings(isRandomOrder: true))
            .thenThrow(Exception('업데이트 실패'));

        // Act & Assert
        expect(
          () => provider.updateSettings(isRandomOrder: true),
          throwsException,
        );
      });
    });

    group('설정 저장', () {
      test('현재 설정을 저장할 수 있어야 함', () async {
        // Arrange
        when(mockService.getDefaultSettings()).thenReturn(testSettings);
        when(mockService.saveSettings(testSettings))
            .thenAnswer((_) async {});

        // Act
        await provider.saveSettings();

        // Assert
        verify(mockService.saveSettings(testSettings)).called(1);
      });

      test('저장 성공 시 notifyListeners가 호출되어야 함', () async {
        // Arrange
        when(mockService.getDefaultSettings()).thenReturn(testSettings);
        when(mockService.saveSettings(testSettings))
            .thenAnswer((_) async {});

        bool notified = false;
        provider.addListener(() {
          notified = true;
        });

        // Act
        await provider.saveSettings();

        // Assert
        expect(notified, true);
      });

      test('저장 실패 시 예외를 던져야 함', () async {
        // Arrange
        when(mockService.getDefaultSettings()).thenReturn(testSettings);
        when(mockService.saveSettings(testSettings))
            .thenThrow(Exception('저장 실패'));

        // Act & Assert
        expect(
          () => provider.saveSettings(),
          throwsException,
        );
      });
    });

    group('설정 리셋', () {
      test('설정을 기본값으로 리셋할 수 있어야 함', () async {
        // Arrange
        when(mockService.getDefaultSettings()).thenReturn(testSettings);
        when(mockService.resetSettings())
            .thenAnswer((_) async {});

        // Act
        await provider.resetSettings();

        // Assert
        verify(mockService.resetSettings()).called(1);
      });

      test('리셋 후 기본 설정으로 변경되어야 함', () async {
        // Arrange
        when(mockService.getDefaultSettings()).thenReturn(const FlashcardSettings(
          isRandomOrder: false,
          excludeMemorized: false,
          selectedCategory: null,
        ));
        when(mockService.resetSettings())
            .thenAnswer((_) async {});

        // Act
        await provider.resetSettings();

        // Assert
        expect(provider.settings.isRandomOrder, false);
        expect(provider.settings.excludeMemorized, false);
        expect(provider.settings.selectedCategory, null);
      });

      test('리셋 실패 시 예외를 던져야 함', () async {
        // Arrange
        when(mockService.getDefaultSettings()).thenReturn(testSettings);
        when(mockService.resetSettings())
            .thenThrow(Exception('리셋 실패'));

        // Act & Assert
        expect(
          () => provider.resetSettings(),
          throwsException,
        );
      });
    });

    group('상태 관리', () {
      test('settings getter가 현재 설정을 반환해야 함', () {
        // Arrange
        when(mockService.getDefaultSettings()).thenReturn(testSettings);

        // Act & Assert
        expect(provider.settings, equals(testSettings));
      });

      test('isRandomOrder getter가 현재 설정의 랜덤 순서 상태를 반환해야 함', () {
        // Arrange
        when(mockService.getDefaultSettings()).thenReturn(testSettings);

        // Act & Assert
        expect(provider.isRandomOrder, true);
      });

      test('excludeMemorized getter가 현재 설정의 제외 상태를 반환해야 함', () {
        // Arrange
        when(mockService.getDefaultSettings()).thenReturn(testSettings);

        // Act & Assert
        expect(provider.excludeMemorized, false);
      });

      test('selectedCategory getter가 현재 설정의 카테고리를 반환해야 함', () {
        // Arrange
        when(mockService.getDefaultSettings()).thenReturn(testSettings);

        // Act & Assert
        expect(provider.selectedCategory, '명사');
      });

      test('hasSelectedCategory getter가 카테고리 선택 여부를 반환해야 함', () {
        // Arrange
        when(mockService.getDefaultSettings()).thenReturn(testSettings);

        // Act & Assert
        expect(provider.hasSelectedCategory, true);
      });

      test('selectedCategory가 null일 경우 hasSelectedCategory가 false를 반환해야 함', () {
        // Arrange
        when(mockService.getDefaultSettings()).thenReturn(const FlashcardSettings(
          isRandomOrder: false,
          excludeMemorized: false,
          selectedCategory: null,
        ));

        // Act & Assert
        expect(provider.hasSelectedCategory, false);
      });
    });

    group('유효성 메서드', () {
      test('toggleRandomOrder 메서드가 랜덤 순서를 토글해야 함', () async {
        // Arrange
        when(mockService.getDefaultSettings()).thenReturn(const FlashcardSettings(
          isRandomOrder: false,
          excludeMemorized: false,
          selectedCategory: null,
        ));
        when(mockService.updateSettings(isRandomOrder: true))
            .thenAnswer((_) async {});

        // Act
        await provider.toggleRandomOrder();

        // Assert
        expect(provider.isRandomOrder, true);
        verify(mockService.updateSettings(isRandomOrder: true)).called(1);
      });

      test('toggleExcludeMemorized 메서드가 제외 상태를 토글해야 함', () async {
        // Arrange
        when(mockService.getDefaultSettings()).thenReturn(const FlashcardSettings(
          isRandomOrder: false,
          excludeMemorized: false,
          selectedCategory: null,
        ));
        when(mockService.updateSettings(excludeMemorized: true))
            .thenAnswer((_) async {});

        // Act
        await provider.toggleExcludeMemorized();

        // Assert
        expect(provider.excludeMemorized, true);
        verify(mockService.updateSettings(excludeMemorized: true)).called(1);
      });

      test('setCategory 메서드가 카테고리를 설정해야 함', () async {
        // Arrange
        when(mockService.getDefaultSettings()).thenReturn(const FlashcardSettings(
          isRandomOrder: false,
          excludeMemorized: false,
          selectedCategory: null,
        ));
        when(mockService.updateSettings(selectedCategory: '동사'))
            .thenAnswer((_) async {});

        // Act
        await provider.setCategory('동사');

        // Assert
        expect(provider.selectedCategory, '동사');
        verify(mockService.updateSettings(selectedCategory: '동사')).called(1);
      });

      test('setCategory 메서드에 null 전달 시 카테고리가 해제되어야 함', () async {
        // Arrange
        when(mockService.getDefaultSettings()).thenReturn(const FlashcardSettings(
          isRandomOrder: false,
          excludeMemorized: false,
          selectedCategory: '명사',
        ));
        when(mockService.updateSettings(selectedCategory: null))
            .thenAnswer((_) async {});

        // Act
        await provider.setCategory(null);

        // Assert
        expect(provider.selectedCategory, null);
        expect(provider.hasSelectedCategory, false);
        verify(mockService.updateSettings(selectedCategory: null)).called(1);
      });

      test('setCategory 메서드가 유효하지 않은 카테고리는 거부해야 함', () async {
        // Arrange
        when(mockService.getDefaultSettings()).thenReturn(const FlashcardSettings(
          isRandomOrder: false,
          excludeMemorized: false,
          selectedCategory: null,
        ));

        // Act & Assert - 유효하지 않은 카테고리는 저장되지 않아야 함
        await provider.setCategory('invalid_category');

        verifyNever(mockService.updateSettings(any));
        expect(provider.selectedCategory, null);
      });
    });

    group('통합 테스트', () {
      test('설정 변경 시 UI 업데이트를 트리거해야 함', () async {
        // Arrange
        when(mockService.getDefaultSettings()).thenReturn(const FlashcardSettings(
          isRandomOrder: false,
          excludeMemorized: false,
          selectedCategory: null,
        ));
        when(mockService.updateSettings(isRandomOrder: true))
            .thenAnswer((_) async {});

        // WidgetBuilder를 사용하여 Consumer 테스트
        await tester.pumpWidget(
          ChangeNotifierProvider<FlashcardSettingsProvider>(
            create: (_) => provider,
            child: Builder(
              builder: (context) {
                return Text(provider.settings.isRandomOrder.toString());
              },
            ),
          ),
        );

        // 초기 상태 확인
        expect(find.text('false'), findsOneWidget);

        // Act
        await provider.updateSettings(isRandomOrder: true);

        // 재빌드
        await tester.pump();

        // Assert
        expect(find.text('true'), findsOneWidget);
      });

      test('여러 설정을 연속으로 변경할 수 있어야 함', () async {
        // Arrange
        when(mockService.getDefaultSettings()).thenReturn(const FlashcardSettings(
          isRandomOrder: false,
          excludeMemorized: false,
          selectedCategory: null,
        ));
        when(mockService.updateSettings(isRandomOrder: true))
            .thenAnswer((_) async {});
        when(mockService.updateSettings(excludeMemorized: true))
            .thenAnswer((_) async {});
        when(mockService.updateSettings(selectedCategory: '명사'))
            .thenAnswer((_) async {});

        // Act
        await provider.updateSettings(isRandomOrder: true);
        expect(provider.isRandomOrder, true);

        await provider.updateSettings(excludeMemorized: true);
        expect(provider.excludeMemorized, true);

        await provider.setCategory('명사');
        expect(provider.selectedCategory, '명사');

        // Assert
        expect(provider.settings, equals(const FlashcardSettings(
          isRandomOrder: true,
          excludeMemorized: true,
          selectedCategory: '명사',
        )));
      });

      test('설정 저장 후 재로드 시 동일한 설정이 유지되어야 함', () async {
        // Arrange
        when(mockService.getDefaultSettings()).thenReturn(const FlashcardSettings(
          isRandomOrder: false,
          excludeMemorized: false,
          selectedCategory: null,
        ));
        when(mockService.saveSettings(testSettings))
            .thenAnswer((_) async {});
        when(mockService.loadSettings())
            .thenAnswer((_) async => testSettings);

        // Act
        await provider.saveSettings(testSettings);
        await provider.loadSettings();

        // Assert
        expect(provider.settings, equals(testSettings));
      });
    });

    group('성능 테스트', () {
      test('대용량의 설정 업데이트 성능을 보장해야 함', () async {
        // Arrange
        when(mockService.getDefaultSettings()).thenReturn(const FlashcardSettings(
          isRandomOrder: false,
          excludeMemorized: false,
          selectedCategory: null,
        ));
        when(mockService.updateSettings(any))
            .thenAnswer((_) async {});

        final stopwatch = Stopwatch()..start();

        // Act - 1000번의 업데이트
        for (int i = 0; i < 1000; i++) {
          await provider.updateSettings(isRandomOrder: i % 2 == 0);
        }

        stopwatch.stop();

        // Assert - 1000번 업데이트가 1초 이내에 완료되어야 함
        expect(stopwatch.elapsedMilliseconds, lessThan(1000));
      });

      test('대량의 리스너 등록도 성능에 영향이 없어야 함', () async {
        // Arrange
        when(mockService.getDefaultSettings()).thenReturn(testSettings);

        final stopwatch = Stopwatch()..start();

        // Act - 1000개의 리스너 등록
        for (int i = 0; i < 1000; i++) {
          provider.addListener(() {});
        }

        stopwatch.stop();

        // Assert - 1000개 리스너 등록이 100ms 이내에 완료되어야 함
        expect(stopwatch.elapsedMilliseconds, lessThan(100));
      });
    });

    group('에러 핸들링', () {
      test('서비스가 null일 경우 에러를 던져야 함', () {
        // Act & Assert
        expect(
          () => FlashcardSettingsProvider(null),
          throwsArgumentError,
        );
      });

      test('설정 업데이트 중 예외 발생 시 상태가 유지되어야 함', () async {
        // Arrange
        when(mockService.getDefaultSettings()).thenReturn(testSettings);
        when(mockService.updateSettings(isRandomOrder: true))
            .thenThrow(Exception('업데이트 실패'));

        try {
          // Act
          await provider.updateSettings(isRandomOrder: true);
          fail('예외가 발생해야 함');
        } catch (e) {
          // Assert - 기존 상태가 유지되어야 함
          expect(provider.settings.isRandomOrder, true); // 업데이트 시도 변경되었다가정
        }
      });
    });
  });
}