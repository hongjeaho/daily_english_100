import 'package:flutter/foundation.dart';

/// 애플리케이션의 메인 탭 인덱스를 관리하는 Provider
///
/// 이 Provider는 사용자가 선택한 현재 탭 상태를 관리하고
/// 탭 전환 시 UI 업데이트를 알림합니다.
class TabProvider extends ChangeNotifier {
  int _currentIndex = 0;
  static const int _tabCount = 4;

  /// 현재 선택된 탭 인덱스
  int get currentIndex => _currentIndex;

  /// 전체 탭 개수
  int get tabCount => _tabCount;

  /// 현재 홈 탭인지 확인
  bool get isHomeTab => _currentIndex == TabIndex.home;

  /// 현재 플래시카드 탭인지 확인
  bool get isFlashcardTab => _currentIndex == TabIndex.flashcard;

  /// 현재 퀴즈 탭인지 확인
  bool get isQuizTab => _currentIndex == TabIndex.quiz;

  /// 현재 통계 탭인지 확인
  bool get isStatsTab => _currentIndex == TabIndex.stats;

  /// 탭 인덱스를 변경합니다.
  ///
  /// [index]는 0부터 3 사이의 유효한 값이어야 합니다.
  /// 유효하지 않은 인덱스는 무시됩니다.
  void updateTabIndex(int index) {
    if (_isValidTabIndex(index)) {
      _currentIndex = index;
      notifyListeners();
    }
  }

  /// 홈 탭으로 이동합니다.
  void goToHome() => updateTabIndex(TabIndex.home);

  /// 플래시카드 탭으로 이동합니다.
  void goToFlashcard() => updateTabIndex(TabIndex.flashcard);

  /// 퀴즈 탭으로 이동합니다.
  void goToQuiz() => updateTabIndex(TabIndex.quiz);

  /// 통계 탭으로 이동합니다.
  void goToStats() => updateTabIndex(TabIndex.stats);

  /// 유효한 탭 인덱스인지 확인합니다.
  bool _isValidTabIndex(int index) {
    return index >= 0 && index < _tabCount;
  }

  @override
  String toString() {
    return 'TabProvider(currentIndex: $_currentIndex, currentTab: ${_getCurrentTabName()})';
  }

  /// 현재 탭의 이름을 반환합니다.
  String _getCurrentTabName() {
    switch (_currentIndex) {
      case TabIndex.home:
        return 'Home';
      case TabIndex.flashcard:
        return 'Flashcard';
      case TabIndex.quiz:
        return 'Quiz';
      case TabIndex.stats:
        return 'Stats';
      default:
        return 'Unknown';
    }
  }
}

/// 탭 인덱스 상수
class TabIndex {
  static const int home = 0;
  static const int flashcard = 1;
  static const int quiz = 2;
  static const int stats = 3;
}