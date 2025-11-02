import 'package:daily_english_100/repositories/word_repository.dart';
import 'package:daily_english_100/services/progress_service.dart';
import 'package:daily_english_100/models/word.dart';

/// 카테고리별 단어 필터링 및 진도율 계산을 관리하는 서비스
///
/// 이 클래스는 6개 학습 카테고리(일상생활, 비즈니스/업무, 여행/관광, 쇼핑/식사, 감정/상태, 기타)에
/// 대한 단어 필터링과 학습 진도율 계산 기능을 제공합니다.
class CategoryService {
  final WordRepository _wordRepository;
  final ProgressService _progressService;

  /// 카테고리별 품사 매핑 (상수 캐싱으로 O(1) 조회 성능)
  static const Map<String, String> _categoryToPartOfSpeech = {
    '일상생활': 'noun',
    '비즈니스/업무': 'business',
    '여행/관광': 'travel',
    '쇼핑/식사': 'restaurant',
    '감정/상태': 'feeling',
    '기타': 'other',
  };

  /// 진도율 계산 상수
  static const double _percentageMultiplier = 100.0;
  static const double _minProgress = 0.0;

  /// 캐시된 카테고리 리스트 (불필요한 반복 생성 방지)
  static final List<String> _cachedCategories = List<String>.from(_categoryToPartOfSpeech.keys);

  /// CategoryService 생성자
  ///
  /// [_wordRepository] 단어 데이터 접근을 위한 Repository
  /// [_progressService] 학습 진도율 계산을 위한 ProgressService
  CategoryService(this._wordRepository, this._progressService);

  /// 사용 가능한 모든 카테고리 목록 반환
  ///
  /// 반환값: 6개 학습 카테고리 리스트 (고정된 순서, 캐싱됨)
  ///
  /// 성능: O(1) - 캐시된 리스트 반환
  List<String> getCategories() {
    return List<String>.from(_cachedCategories);
  }

  /// 지정된 카테고리에 속하는 단어 목록 필터링
  ///
  /// [category] 필터링할 카테고리 이름
  ///
  /// 반환값: 해당 카테고리의 단어 리스트. 카테고리가 없으면 빈 리스트
  ///
  /// 성능: O(n) - n은 카테고리별 단어 수
  ///
  /// 예시:
  /// ```dart
  /// final dailyWords = await categoryService.filterByCategory('일상생활');
  /// print(dailyWords.length); // 일상생활 관련 단어 수
  /// ```
  Future<List<Word>> filterByCategory(String category) async {
    // 입력값 검증 (빈 문자열 방지)
    if (category.isEmpty) {
      return <Word>[];
    }

    final partOfSpeech = _categoryToPartOfSpeech[category];
    if (partOfSpeech == null) {
      return <Word>[];
    }

    try {
      return await _wordRepository.getWordsByPartOfSpeech(partOfSpeech);
    } catch (e) {
      // Repository 에러 발생 시 빈 리스트 반환으로 안정성 확보
      return <Word>[];
    }
  }

  /// 지정된 카테고리의 학습 진도율 계산
  ///
  /// [category] 진도율을 계산할 카테고리 이름
  ///
  /// 반환값: 카테고리별 학습 진도율 (0.0 ~ 100.0). 카테고리가 없으면 0.0
  ///
  /// 계산공식: (암기된 단어 수 / 전체 단어 수) * 100
  ///
  /// 예시:
  /// ```dart
  /// final progress = await categoryService.getCategoryProgress('일상생활');
  /// print(progress); // 75.0 (일상생활 카테고리 진도율)
  /// ```
  Future<double> getCategoryProgress(String category) async {
    // 입력값 검증
    if (category.isEmpty) {
      return _minProgress;
    }

    final words = await filterByCategory(category);
    if (words.isEmpty) {
      return _minProgress;
    }

    int memorizedCount = 0;

    // 각 단어의 암기 상태 확인 (순차 처리)
    for (final word in words) {
      try {
        final isMemorized = await _progressService.isMemorized(word.id.toString());
        if (isMemorized) {
          memorizedCount++;
        }
      } catch (e) {
        // 개별 단어 상태 확인 실패 시 건너뛰기 (안정성 확보)
        continue;
      }
    }

    // 진도율 계산 (0으로 나누기 방지 및 범위 제한)
    if (words.isEmpty) {
      return _minProgress;
    }

    final progress = (memorizedCount / words.length) * _percentageMultiplier;
    return progress.clamp(_minProgress, _percentageMultiplier);
  }

  /// 카테고리가 유효한지 확인
  ///
  /// [category] 확인할 카테고리 이름
  ///
  /// 반환값: 유효한 카테고리면 true, 아니면 false
  ///
  /// 성능: O(1)
  bool isValidCategory(String category) {
    return _categoryToPartOfSpeech.containsKey(category);
  }

  /// 카테고리별 품사 반환
  ///
  /// [category] 카테고리 이름
  ///
  /// 반환값: 해당 카테고리의 품사. 유효하지 않은 카테고리면 null
  ///
  /// 성능: O(1)
  String? getPartOfSpeechForCategory(String category) {
    return _categoryToPartOfSpeech[category];
  }
}