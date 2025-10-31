import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';

/// 테스트를 위한 공통 유틸리티 함수 및 설정
///
/// 이 파일은 모든 테스트 파일에서 import하여 사용할 수 있는
/// 공통 테스트 설정과 유틸리티 함수를 제공합니다.

/// 테스트 그룹을 설정하는 헬퍼 함수
void setupTestGroup(String description, List<void Function()> tests) {
  group(description, () {
    setUpAll(() {
      // 모든 테스트 시작 전에 실행할 초기화 코드
    });

    tearDownAll(() {
      // 모든 테스트 종료 후에 실행할 정리 코드
    });

    for (final testFn in tests) {
      testFn();
    }
  });
}

/// Mock 객체를 생성하는 제네릭 함수
T createMock<T>() {
  return _MockGenerator<T>().generate();
}

/// Mock 객체를 생성하기 위한 내부 클래스
class _MockGenerator<T> {
  T generate() {
    throw UnimplementedError('Mock generation for $T not implemented');
  }
}

/// 테스트 데이터를 생성하는 유틸리티 클래스
class TestDataGenerator {
  /// 테스트용 영어 단어 데이터 생성
  static Map<String, dynamic> createTestWordData({
    int id = 1,
    String english = 'test',
    String pronunciation = '/test/',
    List<String> meanings = const ['테스트'],
    String partOfSpeech = 'noun',
    List<Map<String, dynamic>> examples = const [],
  }) {
    return {
      'id': id,
      'english': english,
      'pronunciation': pronunciation,
      'meanings': meanings,
      'partOfSpeech': partOfSpeech,
      'examples': examples.isEmpty ? [
        {'english': 'This is a test.', 'korean': '이것은 테스트입니다.'}
      ] : examples,
      'synonyms': [],
      'antonyms': [],
    };
  }

  /// 테스트용 예문 데이터 생성
  static Map<String, dynamic> createTestExampleData({
    String english = 'This is a test.',
    String korean = '이것은 테스트입니다.',
  }) {
    return {
      'english': english,
      'korean': korean,
    };
  }
}

/// 비동기 테스트를 위한 유틸리티 함수
/// 테스트가 일정 시간 내에 완료되는지 확인
Future<void> expectAsyncCompletesIn(
  Future<void> Function() testFunction, {
  Duration timeout = const Duration(seconds: 5),
}) async {
  try {
    await testFunction().timeout(timeout);
  } catch (e) {
    fail('Test did not complete within ${timeout.inSeconds} seconds: $e');
  }
}

/// 에러가 발생하는 것을 예상하는 테스트 헬퍼
Future<void> expectThrowsAsync<T>(
  Future<void> Function() testFunction, {
  String? errorMessage,
}) async {
  try {
    await testFunction();
    fail('Expected an exception of type $T but none was thrown');
  } catch (e) {
    if (e is! T) {
      fail('Expected exception of type $T but got ${e.runtimeType}');
    }
    if (errorMessage != null && e.toString().contains(errorMessage) == false) {
      fail('Expected error message to contain "$errorMessage" but got "${e.toString()}"');
    }
  }
}