import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'mocks.mocks.dart';
import 'test_helper.dart';

/// 테스트 환경 설정이 정상적으로 동작하는지 검증하는 테스트 파일
/// Task 1.2 완료 기준 충족 확인
void main() {
  group('테스트 환경 설정 검증', () {
    late MockSharedPreferences mockSharedPreferences;

    setUpAll(() {
      // Mock 객체 초기화
      mockSharedPreferences = MockSharedPreferences();
    });

    test('MockSharedPreferences 객체 생성', () {
      expect(mockSharedPreferences, isNotNull);
      expect(mockSharedPreferences, isA<MockSharedPreferences>());
    });

    test('MockSharedPreferences 기본 기능 테스트', () async {
      // Mock 객체에 대한 stubbing 테스트
      when(mockSharedPreferences.getKeys())
          .thenAnswer((_) => <String>{'test_key'});
      when(mockSharedPreferences.getString('test_key'))
          .thenReturn('test_value');
      when(mockSharedPreferences.setString('test_key', 'new_value'))
          .thenAnswer((_) async => true);

      // Mock 동작 검증
      final keys = mockSharedPreferences.getKeys();
      expect(keys, contains('test_key'));

      final value = mockSharedPreferences.getString('test_key');
      expect(value, equals('test_value'));

      final result = await mockSharedPreferences.setString('test_key', 'new_value');
      expect(result, isTrue);

      // 메서드 호출 검증
      verify(mockSharedPreferences.getKeys()).called(1);
      verify(mockSharedPreferences.getString('test_key')).called(1);
      verify(mockSharedPreferences.setString('test_key', 'new_value')).called(1);
    });

    test('테스트 헬퍼 함수 동작 검증', () {
      // TestDataGenerator 테스트
      final wordData = TestDataGenerator.createTestWordData(
        id: 1,
        english: 'hello',
        pronunciation: '/həˈloʊ/',
        meanings: ['안녕'],
      );

      expect(wordData['id'], equals(1));
      expect(wordData['english'], equals('hello'));
      expect(wordData['pronunciation'], equals('/həˈloʊ/'));
      expect(wordData['meanings'], contains('안녕'));
      expect(wordData['examples'], isNotEmpty);
    });

    test('비동기 테스트 헬퍼 동작 검증', () async {
      await expectAsyncCompletesIn(() async {
        await Future.delayed(const Duration(milliseconds: 100));
      });
    });

    test('에러 예상 테스트 헬퍼 동작 검증', () async {
      await expectThrowsAsync<Exception>(() async {
        throw Exception('테스트 에러');
      }, errorMessage: '테스트 에러');
    });
  });

  group('빌드러 생성 Mock 클래스들 검증', () {
    test('MockSharedPreferences 인스턴스 생성 및 메서드 호출', () async {
      final mock = MockSharedPreferences();

      // Mock 설정
      when(mock.getBool(any)).thenReturn(true);
      when(mock.setBool(any, any)).thenAnswer((_) async => true);
      when(mock.remove(any)).thenAnswer((_) async => true);
      when(mock.clear()).thenAnswer((_) async => true);

      // 동작 테스트
      final result = mock.getBool('test_key');
      expect(result, isTrue);

      final setResult = await mock.setBool('test_key', false);
      expect(setResult, isTrue);

      final removeResult = await mock.remove('test_key');
      expect(removeResult, isTrue);

      final clearResult = await mock.clear();
      expect(clearResult, isTrue);

      // 호출 검증
      verify(mock.getBool('test_key')).called(1);
      verify(mock.setBool('test_key', false)).called(1);
      verify(mock.remove('test_key')).called(1);
      verify(mock.clear()).called(1);
    });
  });
}