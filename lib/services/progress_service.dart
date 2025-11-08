import 'package:shared_preferences/shared_preferences.dart';

/// 사용자 학습 진도율을 관리하는 서비스
///
/// 이 클래스는 암기된 단어 목록을 SharedPreferences에 저장하고 관리합니다.
/// 진도율 계산, 암기 상태 토글 등 학습 진행 상황을 추적하는 기능을 제공합니다.
class ProgressService {
  final SharedPreferences _prefs;

  /// 암기된 단어 ID 목록을 저장하는 SharedPreferences 키
  static const String _memorizedWordsKey = 'memorized_words';

  /// 진도율 계산 상수
  static const double _percentageMultiplier = 100.0;
  static const double _minPercentage = 0.0;
  static const double _maxPercentage = 100.0;

  /// ProgressService 생성자
  ///
  /// [_prefs] SharedPreferences 인스턴스
  ProgressService(this._prefs);

  /// 진도율 계산 (암기된 단어 수 / 전체 단어 수 * 100)
  ///
  /// [totalWords] 전체 단어 수 (0 이하일 경우 0.0 반환)
  ///
  /// 반환값: 진도율 (0.0 ~ 100.0 사이의 double 값)
  ///
  /// 예시:
  /// ```dart
  /// final percentage = await progressService.calculatePercentage(100);
  /// print(percentage); // 23.0 (23개 단어 암기 시)
  /// ```
  Future<double> calculatePercentage(int totalWords) async {
    if (totalWords <= 0) return _minPercentage;

    final memorizedIds = await getMemorizedWordIds();
    final percentage = (memorizedIds.length / totalWords) * _percentageMultiplier;
    return percentage.clamp(_minPercentage, _maxPercentage);
  }

  /// 단어를 암기 완료로 표시
  ///
  /// [wordId] 암기할 단어의 ID (빈 문자열이나 null 허용 안 함)
  ///
  /// 이미 암기된 단어를 다시 표시해도 아무런 동작하지 않습니다.
  ///
  /// 예시:
  /// ```dart
  /// await progressService.markAsMemorized('word_123');
  /// ```
  Future<void> markAsMemorized(String wordId) async {
    if (wordId.isEmpty) return;

    final memorizedIds = await getMemorizedWordIds();

    if (!memorizedIds.contains(wordId)) {
      memorizedIds.add(wordId);
      await _saveMemorizedWordIds(memorizedIds);
    }
  }

  /// 단어 암기 표시를 해제
  ///
  /// [wordId] 암기 해제할 단어의 ID (빈 문자열이나 null 허용 안 함)
  ///
  /// 암기되지 않은 단어를 해제해도 아무런 동작하지 않습니다.
  ///
  /// 예시:
  /// ```dart
  /// await progressService.unmarkAsMemorized('word_123');
  /// ```
  Future<void> unmarkAsMemorized(String wordId) async {
    if (wordId.isEmpty) return;

    final memorizedIds = await getMemorizedWordIds();

    if (memorizedIds.remove(wordId)) {
      await _saveMemorizedWordIds(memorizedIds);
    }
  }

  /// 암기 상태 토글 (암기되지 않았으면 암기, 암기되었으면 해제)
  ///
  /// [wordId] 토글할 단어의 ID (빈 문자열이나 null 허용 안 함)
  ///
  /// 이 메서드는 현재 상태를 확인하고 반대 동작을 수행합니다.
  ///
  /// 예시:
  /// ```dart
  /// await progressService.toggleMemorized('word_123');
  /// ```
  Future<void> toggleMemorized(String wordId) async {
    if (wordId.isEmpty) return;

    final isMemorized = await this.isMemorized(wordId);

    if (isMemorized) {
      await unmarkAsMemorized(wordId);
    } else {
      await markAsMemorized(wordId);
    }
  }

  /// 암기된 단어 ID 목록 반환
  ///
  /// 반환값: 암기된 단어 ID 목록 (정렬되지 않음, 중복 없음)
  ///
  /// 데이터가 없는 경우 빈 리스트를 반환합니다.
  ///
  /// 예시:
  /// ```dart
  /// final ids = await progressService.getMemorizedWordIds();
  /// print(ids); // ['word_1', 'word_2', 'word_3']
  /// ```
  Future<List<String>> getMemorizedWordIds() async {
    final memorizedString = _prefs.getString(_memorizedWordsKey);

    if (memorizedString == null || memorizedString.isEmpty) {
      return <String>[];
    }

    // 쉼표로 분리하고 빈 문자열 제거, 중복 제거
    final ids = memorizedString
        .split(',')
        .where((id) => id.isNotEmpty)
        .toSet()
        .toList();

    return ids;
  }

  /// 특정 단어가 암기되었는지 확인
  ///
  /// [wordId] 확인할 단어의 ID (빈 문자열이나 null이면 false 반환)
  ///
  /// 반환값: 암기되었으면 true, 아니면 false
  ///
  /// 예시:
  /// ```dart
  /// final isMemorized = await progressService.isMemorized('word_123');
  /// if (isMemorized) {
  ///   print('이미 암기된 단어입니다');
  /// }
  /// ```
  Future<bool> isMemorized(String wordId) async {
    if (wordId.isEmpty) return false;

    final memorizedIds = await getMemorizedWordIds();
    return memorizedIds.contains(wordId);
  }

  /// 암기된 단어 수 반환
  ///
  /// 반환값: 현재 암기된 단어의 총 수
  ///
  /// 이 메서드는 목록 길이만 필요할 때 유용합니다.
  ///
  /// 예시:
  /// ```dart
  /// final count = await progressService.getMemorizedCount();
  /// print('$count개 단어 암기 완료');
  /// ```
  Future<int> getMemorizedCount() async {
    final memorizedIds = await getMemorizedWordIds();
    return memorizedIds.length;
  }

  /// 암기된 단어 수 반환 (별칭 메서드)
  ///
  /// getMemorizedCount()와 동일한 기능을 수행합니다.
  /// StatisticsService와의 호환성을 위해 제공됩니다.
  ///
  /// 반환값: 현재 암기된 단어의 총 수
  Future<int> getMemorizedWordsCount() async {
    return await getMemorizedCount();
  }

  /// 모든 암기 상태 초기화
  ///
  /// 주의: 이 메서드는 모든 암기 기록을 삭제합니다.
  /// 앱 초기화나 테스트용으로만 사용하세요.
  ///
  /// 예시:
  /// ```dart
  /// await progressService.clearAllProgress();
  /// ```
  Future<void> clearAllProgress() async {
    await _prefs.remove(_memorizedWordsKey);
  }

  /// 학습 연속 일수 계산
  ///
  /// 반환값: 현재 학습 연속 일수 (일)
  ///
  /// 구현: SharedPreferences에 마지막 학습 날짜를 추적하여 계산
  Future<int> getCurrentStreak() async {
    // TODO: 실제 구현에서는 날짜 추적 로직 필요
    // 지금은 단순 구현으로 암기된 단어가 있으면 1일 반환
    final count = await getMemorizedCount();
    return count > 0 ? 1 : 0;
  }

  /// 주간 학습 진도 데이터 반환
  ///
  /// 반환값: 요일별 학습 단어 수 Map
  ///
  /// 예시: {'Mon': 5, 'Tue': 8, 'Wed': 3, ...}
  Future<Map<String, int>> getWeeklyProgress() async {
    // TODO: 실제 구현에서는 일별 학습 기록 추적 필요
    // 지금은 단순 구현으로 암기된 단어 수를 요일에 분배
    final count = await getMemorizedCount();
    final days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    final Map<String, int> weeklyData = {};

    for (final day in days) {
      weeklyData[day] = (count / 7).floor();
    }

    // 나머지를 최근 요일들에 분배
    final remainder = count % 7;
    for (int i = 0; i < remainder; i++) {
      final index = (days.length - 1 - i) % days.length;
      weeklyData[days[index]] = (weeklyData[days[index]] ?? 0) + 1;
    }

    return weeklyData;
  }

  /// 암기된 단어 ID 목록을 SharedPreferences에 저장
  ///
  /// [memorizedIds] 저장할 암기된 단어 ID 목록
  ///
  /// 비공개 메서드로 내부에서만 사용합니다.
  Future<void> _saveMemorizedWordIds(List<String> memorizedIds) async {
    // 중복 제거하고 정렬하여 저장 (일관성 유지)
    final uniqueIds = memorizedIds.toSet().toList()..sort();
    final memorizedString = uniqueIds.join(',');
    await _prefs.setString(_memorizedWordsKey, memorizedString);
  }
}