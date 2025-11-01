import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:mockito/annotations.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:daily_english_100/services/progress_service.dart';

// Generate mocks
@GenerateMocks([SharedPreferences])
import 'progress_service_test.mocks.dart';

void main() {
  group('ProgressService', () {
    late MockSharedPreferences mockPrefs;
    late ProgressService progressService;

    setUp(() {
      mockPrefs = MockSharedPreferences();
      progressService = ProgressService(mockPrefs);
    });

    group('calculatePercentage', () {
      test('3/100 → 3.0%', () async {
        // Arrange
        when(mockPrefs.getString('memorized_words')).thenReturn('1,2,3');

        // Act
        final result = await progressService.calculatePercentage(100);

        // Assert
        expect(result, 3.0);
      });

      test('0/100 → 0.0%', () async {
        // Arrange
        when(mockPrefs.getString('memorized_words')).thenReturn(null);

        // Act
        final result = await progressService.calculatePercentage(100);

        // Assert
        expect(result, 0.0);
      });

      test('100/100 → 100.0%', () async {
        // Arrange
        final memorizedIds = List.generate(100, (i) => i.toString()).join(',');
        when(mockPrefs.getString('memorized_words')).thenReturn(memorizedIds);

        // Act
        final result = await progressService.calculatePercentage(100);

        // Assert
        expect(result, 100.0);
      });

      test('0/0 → 0.0% (엣지 케이스)', () async {
        // Arrange
        when(mockPrefs.getString('memorized_words')).thenReturn(null);

        // Act
        final result = await progressService.calculatePercentage(0);

        // Assert
        expect(result, 0.0);
      });

      test('음수 입력 처리', () async {
        // Arrange
        when(mockPrefs.getString('memorized_words')).thenReturn('1,2,3');

        // Act
        final result = await progressService.calculatePercentage(-10);

        // Assert
        expect(result, 0.0);
      });
    });

    group('markAsMemorized', () {
      test('새로운 단어 암기 표시', () async {
        // Arrange
        when(mockPrefs.getString('memorized_words')).thenReturn('1,2,3');
        when(mockPrefs.setString('memorized_words', any)).thenAnswer((_) async => true);

        // Act
        await progressService.markAsMemorized('5');

        // Assert
        verify(mockPrefs.setString('memorized_words', '1,2,3,5')).called(1);
      });

      test('이미 암기된 단어 다시 표시', () async {
        // Arrange
        when(mockPrefs.getString('memorized_words')).thenReturn('1,2,3');

        // Act
        await progressService.markAsMemorized('2');

        // Assert
        verifyNever(mockPrefs.setString('memorized_words', any));
      });
    });

    group('unmarkAsMemorized', () {
      test('암기 표시 해제', () async {
        // Arrange
        when(mockPrefs.getString('memorized_words')).thenReturn('1,2,3');
        when(mockPrefs.setString('memorized_words', any)).thenAnswer((_) async => true);

        // Act
        await progressService.unmarkAsMemorized('2');

        // Assert
        verify(mockPrefs.setString('memorized_words', '1,3')).called(1);
      });

      test('없는 단어 암기 해제', () async {
        // Arrange
        when(mockPrefs.getString('memorized_words')).thenReturn('1,2,3');

        // Act
        await progressService.unmarkAsMemorized('5');

        // Assert
        verifyNever(mockPrefs.setString('memorized_words', any));
      });
    });

    group('getMemorizedWordIds', () {
      test('암기된 단어 ID 목록 반환', () async {
        // Arrange
        when(mockPrefs.getString('memorized_words')).thenReturn('1,2,3');

        // Act
        final result = await progressService.getMemorizedWordIds();

        // Assert
        expect(result, ['1', '2', '3']);
      });

      test('암기된 단어 없음', () async {
        // Arrange
        when(mockPrefs.getString('memorized_words')).thenReturn(null);

        // Act
        final result = await progressService.getMemorizedWordIds();

        // Assert
        expect(result, []);
      });

      test('빈 문자열 처리', () async {
        // Arrange
        when(mockPrefs.getString('memorized_words')).thenReturn('');

        // Act
        final result = await progressService.getMemorizedWordIds();

        // Assert
        expect(result, []);
      });
    });

    group('toggleMemorized', () {
      test('암기되지 않은 단어 → 암기 상태로 변경', () async {
        // Arrange
        when(mockPrefs.getString('memorized_words')).thenReturn('1,2,3');
        when(mockPrefs.setString('memorized_words', any)).thenAnswer((_) async => true);

        // Act
        await progressService.toggleMemorized('5');

        // Assert
        verify(mockPrefs.setString('memorized_words', '1,2,3,5')).called(1);
      });

      test('암기된 단어 → 암기 해제 상태로 변경', () async {
        // Arrange
        when(mockPrefs.getString('memorized_words')).thenReturn('1,2,3');
        when(mockPrefs.setString('memorized_words', any)).thenAnswer((_) async => true);

        // Act
        await progressService.toggleMemorized('2');

        // Assert
        verify(mockPrefs.setString('memorized_words', '1,3')).called(1);
      });
    });

    group('isMemorized', () {
      test('암기된 단어 확인', () async {
        // Arrange
        when(mockPrefs.getString('memorized_words')).thenReturn('1,2,3');

        // Act
        final result = await progressService.isMemorized('2');

        // Assert
        expect(result, true);
      });

      test('암기되지 않은 단어 확인', () async {
        // Arrange
        when(mockPrefs.getString('memorized_words')).thenReturn('1,2,3');

        // Act
        final result = await progressService.isMemorized('5');

        // Assert
        expect(result, false);
      });

      test('빈 목록에서 확인', () async {
        // Arrange
        when(mockPrefs.getString('memorized_words')).thenReturn(null);

        // Act
        final result = await progressService.isMemorized('1');

        // Assert
        expect(result, false);
      });
    });
  });
}