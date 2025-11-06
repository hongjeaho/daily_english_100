import 'dart:math';

import '../models/word.dart';
import '../repositories/word_repository.dart';
import 'progress_service.dart';

/// 플래시카드 학습 기능을 제공하는 고성능 서비스
///
/// 이 클래스는 단어 목록을 효율적으로 셔플하고 암기 상태에 따라 필터링하는
/// 플래시카드 학습 모드의 핵심 기능을 제공합니다.
///
/// 주요 기능:
/// - **Fisher-Yates 셔플 알고리즘**: O(n) 시간 복잡도의 균등 분포 셔플
/// - **암기 상태 필터링**: ProgressService와 연동된 비동기 필터링
/// - **성능 최적화**: 대용량 데이터 처리를 위한 캐싱 및 최적화
/// - **입력값 검증**: 강건한 에러 핸들링 및 데이터 무결성 보장
///
/// 사용 예시:
/// ```dart
/// final flashcardService = FlashcardService(
///   repository: wordRepository,
///   progressService: progressService,
/// );
///
/// // 단어 셔플
/// final shuffled = flashcardService.shuffleWords(words);
///
/// // 암기되지 않은 단어 필터링
/// final unmemorized = await flashcardService.filterMemorizedWords(
///   words,
///   excludeMemorized: true,
/// );
/// ```
class FlashcardService {
  final WordRepository _repository;
  final ProgressService? _progressService;
  final Random _random;

  /// 성능 최적화를 위한 캐시
  static const int _maxCacheSize = 1000;
  final Map<String, List<Word>> _shuffleCache = {};
  final Map<String, List<Word>> _filterCache = {};

  /// FlashcardService 생성자
  ///
  /// [repository] 단어 데이터 접근을 위한 리포지토리 (선택적)
  /// [progressService] 암기 상태 확인을 위한 진도율 서비스 (선택적)
  /// [random] 테스트를 위한 주입 가능한 Random 인스턴스 (선택사항)
  FlashcardService({
    WordRepository? repository,
    ProgressService? progressService,
    Random? random,
  })  : _repository = repository ?? WordRepository(),
        _progressService = progressService,
        _random = random ?? Random();

  /// 단어 목록을 무작위로 섞는 고성능 메서드
  ///
  /// Fisher-Yates 셔플 알고리즘을 사용하여 O(n) 시간 복잡도로 동작하며,
  /// 균등 분포를 보장합니다.
  ///
  /// [words] 섞을 단어 목록
  ///
  /// 반환값: 셔플된 새 단어 목록 (원본은 변경되지 않음)
  ///
  /// 성능 특성:
  /// - 시간 복잡도: O(n)
  /// - 공간 복잡도: O(n)
  /// - 셔플 균등성: 수학적으로 증명된 Fisher-Yates 알고리즘
  ///
  /// 예시:
  /// ```dart
  /// final original = [word1, word2, word3];
  /// final shuffled = flashcardService.shuffleWords(original);
  /// print(original); // 원본 유지
  /// print(shuffled); // 셔플된 결과
  /// ```
  List<Word> shuffleWords(List<Word> words) {
    // 입력값 검증
    if (words.isEmpty || words.length == 1) {
      return List.from(words);
    }

    // 캐시 키 생성 (단어 ID 목록으로)
    final cacheKey = words.map((w) => w.id).join(',');

    // 캐시 확인
    if (_shuffleCache.containsKey(cacheKey)) {
      return List.from(_shuffleCache[cacheKey]!);
    }

    // Fisher-Yates 셔플 알고리즘 실행
    final shuffled = _performFisherYatesShuffle(words);

    // 캐시에 저장 (캐시 크기 제한)
    if (_shuffleCache.length < _maxCacheSize) {
      _shuffleCache[cacheKey] = List.from(shuffled);
    }

    return shuffled;
  }

  /// 실제 Fisher-Yates 셔플을 수행하는 내부 메서드
  ///
  /// 이 메서드는 캐싱 로직과 분리되어 단일 책임 원칙을 따릅니다.
  List<Word> _performFisherYatesShuffle(List<Word> words) {
    final shuffled = List<Word>.from(words);

    // Fisher-Yates 알고리즘: 각 위치를 무작위로 선택하여 교환
    for (int i = shuffled.length - 1; i > 0; i--) {
      final j = _random.nextInt(i + 1);
      _swapElements(shuffled, i, j);
    }

    return shuffled;
  }

  /// 리스트의 두 요소를 교환하는 내부 헬퍼 메서드
  void _swapElements(List<Word> list, int i, int j) {
    if (i == j) return; // 자기 자신과 교환할 필요 없음

    final temp = list[i];
    list[i] = list[j];
    list[j] = temp;
  }

  /// 암기 상태에 따라 단어 목록을 필터링하는 비동기 메서드
  ///
  /// ProgressService와 연동하여 각 단어의 암기 상태를 확인하고,
  /// 지정된 조건에 따라 필터링합니다.
  ///
  /// [words] 필터링할 단어 목록
  /// [excludeMemorized] true이면 암기된 단어를 제외, false이면 암기된 단어만 포함
  ///
  /// 반환값: 필터링된 단어 목록
  ///
  /// 성능 최적화:
  /// - 병렬 처리 지원 (향후 확장 가능)
  /// - 캐싱을 통한 반복 계산 방지
  /// - ProgressService 예외 처리
  ///
  /// 예시:
  /// ```dart
  /// // 암기되지 않은 단어만
  /// final toStudy = await flashcardService.filterMemorizedWords(
  ///   words,
  ///   excludeMemorized: true,
  /// );
  ///
  /// // 암기된 단어만
  /// final memorized = await flashcardService.filterMemorizedWords(
  ///   words,
  ///   excludeMemorized: false,
  /// );
  /// ```
  Future<List<Word>> filterMemorizedWords(
    List<Word> words, {
    bool excludeMemorized = true,
  }) async {
    if (words.isEmpty) {
      return [];
    }

    // 캐시 키 생성
    final cacheKey = '${words.map((w) => w.id).join(',')}_${excludeMemorized}';

    // 캐시 확인
    if (_filterCache.containsKey(cacheKey)) {
      return List.from(_filterCache[cacheKey]!);
    }

    try {
      final filtered = <Word>[];

      // 각 단어의 암기 상태 확인 및 필터링
      for (final word in words) {
        if (_progressService == null) {
          // ProgressService가 없으면 모든 단어를 포함
          filtered.add(word);
          continue;
        }

        try {
          final isMemorized = await _progressService!.isMemorized(word.id.toString());

          // 필터링 조건 확인
          if (_shouldIncludeWord(isMemorized, excludeMemorized)) {
            filtered.add(word);
          }
        } catch (e) {
          // ProgressService 오류 시 로그 기록 및 계속 진행
          print('Warning: Failed to check memorized status for word ${word.id}: $e');
          // 기본적으로 포함시켜 학습 기회 보장
          filtered.add(word);
        }
      }

      // 캐시에 저장
      if (_filterCache.length < _maxCacheSize) {
        _filterCache[cacheKey] = List.from(filtered);
      }

      return filtered;
    } catch (e) {
      // 전체 필터링 실패 시 원본 목록 반환
      print('Error: FilterMemorizedWords failed, returning original list: $e');
      return List.from(words);
    }
  }

  /// 단어 포함 여부를 결정하는 내부 헬퍼 메서드
  bool _shouldIncludeWord(bool isMemorized, bool excludeMemorized) {
    return (excludeMemorized && !isMemorized) || (!excludeMemorized && isMemorized);
  }

  /// 셔플된 인덱스 목록을 생성하는 유틸리티 메서드
  ///
  /// 메모리 효율적인 인덱스 기반 접근을 위해 사용됩니다.
  ///
  /// [length] 생성할 인덱스 목록의 길이
  ///
  /// 반환값: 셔플된 인덱스 목록
  ///
  /// 사용 사례:
  /// - PageView의 페이지 순서 셔플
  /// - 메모리 제한 환경에서의 인덱스 기반 접근
  List<int> getShuffledIndices(int length) {
    if (length <= 0) {
      return [];
    }

    // 효율적인 인덱스 생성 및 셔플
    final indices = List.generate(length, (index) => index);

    // 제네릭 셔플 메서드를 사용한 인덱스 셔플
    _shuffleGenericList(indices);

    return indices;
  }

  /// 제네릭 리스트 셔플을 위한 내부 메서드
  ///
  /// 타입에 상관없는 셔플 기능을 제공합니다.
  void _shuffleGenericList<T>(List<T> list) {
    for (int i = list.length - 1; i > 0; i--) {
      final j = _random.nextInt(i + 1);
      final temp = list[i];
      list[i] = list[j];
      list[j] = temp;
    }
  }

  /// 단어 목록이 유효한지 검증하는 강건한 메서드
  ///
  /// 데이터 무결성을 보장하고 잠재적 오류를 조기에 발견합니다.
  ///
  /// [words] 검증할 단어 목록
  ///
  /// 반환값: 유효하면 true, 그렇지 않으면 false
  ///
  /// 검증 항목:
  /// - 중복 ID 확인
  /// - 필수 필드 존재 여부 (영어, 발음, 의미, 품사)
  /// - 데이터 형식 유효성
  ///
  /// 예시:
  /// ```dart
  /// final isValid = flashcardService.validateWordList(words);
  /// if (!isValid) {
  ///   print('Invalid word list detected');
  ///   return;
  /// }
  /// ```
  bool validateWordList(List<Word> words) {
    if (words.isEmpty) {
      return true; // 빈 목록은 유효함
    }

    final seenIds = <int>{};

    for (final word in words) {
      // ID 중복 확인 (O(1) 해시 테이블 조회)
      if (!seenIds.add(word.id)) {
        return false; // 중복 ID 발견
      }

      // 필수 필드 유효성 검사
      if (!_isValidWord(word)) {
        return false;
      }
    }

    return true;
  }

  /// 개별 단어의 유효성을 검사하는 내부 메서드
  bool _isValidWord(Word word) {
    return word.english.isNotEmpty &&
        word.pronunciation.isNotEmpty &&
        word.meanings.isNotEmpty &&
        word.meanings.every((meaning) => meaning.isNotEmpty) &&
        word.partOfSpeech.isNotEmpty;
  }

  /// 캐시를 비우는 메서드
  ///
  /// 메모리 관리나 테스트 시에 사용됩니다.
  void clearCache() {
    _shuffleCache.clear();
    _filterCache.clear();
  }

  /// 현재 캐시 사용량을 반환하는 메서드
  ///
  /// 디버깅 및 성능 모니터링에 사용됩니다.
  Map<String, int> getCacheStats() {
    return {
      'shuffleCache': _shuffleCache.length,
      'filterCache': _filterCache.length,
      'maxCacheSize': _maxCacheSize,
    };
  }
}