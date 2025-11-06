import 'package:flutter/foundation.dart';
import '../models/word.dart';
import '../services/flashcard_service.dart';

/// 플래시카드 학습 모드의 상태를 관리하는 고성능 Provider
///
/// ChangeNotifier를 상속받아 UI가 상태 변경을 감지하고 효율적으로 업데이트할 수 있도록 합니다.
/// 카드 네비게이션, 플립 상태, 학습 진행 등 플래시카드 학습의 모든 핵심 기능을 관리합니다.
///
/// ## 주요 기능
/// - **상태 관리**: 현재 카드, 플립 상태, 인덱스 등
/// - **네비게이션**: 다음/이전 카드 이동, 특정 카드 점프
/// - **카드 조작**: 플립, 셔플, 암기 완료 표시
/// - **성능 최적화**: 불필요한 리렌더링 방지
///
/// ## 사용 예시
/// ```dart
/// final provider = FlashcardProvider(
///   flashcardService: flashcardService,
/// );
///
/// // 카드 로드
/// provider.loadCards(words);
///
/// // 다음 카드로 이동
/// provider.nextCard();
///
/// // 카드 뒤집기
/// provider.flipCard();
///
/// // 상태 변경 감지
/// provider.addListener(() {
///   print('카드 변경됨: ${provider.currentCard?.english}');
/// });
/// ```
class FlashcardProvider extends ChangeNotifier {
  final FlashcardService _flashcardService;

  // 상태 변수들
  List<Word> _cards = [];
  int _currentCardIndex = 0;
  bool _isFlipped = false;

  /// FlashcardProvider 생성자
  ///
  /// [flashcardService] 플래시카드 관련 서비스 (선택적)
  ///
  /// 생성자에서는 서비스를 선택적으로 주입받을 수 있도록 하여
  /// main.dart에서 쉽게 등록할 수 있도록 합니다.
  FlashcardProvider({
    FlashcardService? flashcardService,
  }) : _flashcardService = flashcardService ?? FlashcardService();

  /// 현재 카드 목록 (읽기 전용)
  ///
  /// 외부에서 목록을 수정할 수 없도록 복사본을 반환합니다.
  List<Word> get cards => List.unmodifiable(_cards);

  /// 현재 카드 인덱스
  ///
  /// 0-based 인덱스를 반환합니다.
  int get currentCardIndex => _currentCardIndex;

  /// 현재 활성화된 카드
  ///
  /// 카드 목록이 비어있거나 인덱스가 유효하지 않은 경우 null을 반환합니다.
  /// 이 메서드는 안전성을 위해 경계 검사를 수행합니다.
  Word? get currentCard {
    if (_cards.isEmpty || _currentCardIndex < 0 || _currentCardIndex >= _cards.length) {
      return null;
    }
    return _cards[_currentCardIndex];
  }

  /// 카드가 뒤집혔는지 여부
  ///
  /// true면 한국어 뜻을 보여주고, false면 영어 단어를 보여줍니다.
  bool get isFlipped => _isFlipped;

  /// 다음 카드가 존재하는지 여부
  ///
  /// 마지막 카드에 있는 경우 false를 반환합니다.
  bool get hasNextCard {
    if (_cards.isEmpty) return false;
    return _currentCardIndex < _cards.length - 1;
  }

  /// 이전 카드가 존재하는지 여부
  ///
  /// 첫 카드에 있는 경우 false를 반환합니다.
  bool get hasPreviousCard {
    if (_cards.isEmpty) return false;
    return _currentCardIndex > 0;
  }

  /// 카드 목록을 로드하고 상태를 초기화합니다
  ///
  /// [words] 플래시카드로 사용할 단어 목록
  ///
  /// 기존 상태를 모두 초기화하고 새로운 목록으로 설정합니다.
  /// 카드 로드 후 항상 첫 카드부터 시작하며 플립 상태는 false로 설정됩니다.
  void loadCards(List<Word> words) {
    _cards = List.from(words);
    _currentCardIndex = 0;
    _isFlipped = false;
    notifyListeners();
  }

  /// 다음 카드로 안전하게 이동합니다
  ///
  /// 마지막 카드에 도달하면 더 이상 이동하지 않습니다 (순환 없음).
  /// 카드 이동 시 항상 플립 상태가 초기화됩니다.
  void nextCard() {
    if (_cards.isEmpty || !hasNextCard) return;

    _currentCardIndex++;
    _resetFlipState();
    notifyListeners();
  }

  /// 이전 카드로 안전하게 이동합니다
  ///
  /// 첫 카드에 도달하면 더 이상 이동하지 않습니다 (순환 없음).
  /// 카드 이동 시 항상 플립 상태가 초기화됩니다.
  void previousCard() {
    if (_cards.isEmpty || !hasPreviousCard) return;

    _currentCardIndex--;
    _resetFlipState();
    notifyListeners();
  }

  /// 특정 인덱스의 카드로 안전하게 이동합니다
  ///
  /// [index] 이동할 카드 인덱스 (0-based)
  ///
  /// 유효하지 않은 인덱스는 가장 가까운 유효한 인덱스로 조정됩니다:
  /// - 0 미만인 경우: 0으로 설정
  /// - 마지막 인덱스를 초과하는 경우: 마지막 인덱스로 설정
  void goToCard(int index) {
    if (_cards.isEmpty) return;

    _currentCardIndex = _clampIndex(index);
    _resetFlipState();
    notifyListeners();
  }

  /// 카드를 뒤집습니다
  ///
  /// 영어 단어 ↔ 한국어 뜻 전환을 위한 메서드입니다.
  /// 빈 카드 목록에서는 아무 동작하지 않습니다.
  void flipCard() {
    if (_cards.isEmpty || currentCard == null) return;

    _isFlipped = !_isFlipped;
    notifyListeners();
  }

  /// 카드 목록을 셔플합니다
  ///
  /// FlashcardService를 사용하여 균등하게 셔플합니다.
  /// 셔플 후 항상 첫 카드부터 시작하며 플립 상태는 초기화됩니다.
  void shuffleCards() {
    if (_cards.isEmpty) return;

    _cards = _flashcardService.shuffleWords(_cards);
    _currentCardIndex = 0;
    _isFlipped = false;
    notifyListeners();
  }

  /// 현재 카드를 암기 완료로 표시합니다
  ///
  /// TODO: ProgressService 연동 구현 필요
  /// 현재는 단순히 UI 알림을 위한 상태 변경만 수행합니다.
  void markAsMemorized() {
    // TODO: ProgressService.isMemorized() 호출 및 상태 업데이트
    // 현재는 단순히 notifyListeners()만 호출
    if (_cards.isNotEmpty) {
      notifyListeners();
    }
  }

  /// 모든 상태를 초기화합니다
  ///
  /// 카드 목록, 인덱스, 플립 상태 등 모든 상태를 초기값으로 되돌립니다.
  void clear() {
    _cards = [];
    _currentCardIndex = 0;
    _isFlipped = false;
    notifyListeners();
  }

  /// 현재 상태를 초기화합니다 (첫 카드로)
  ///
  /// 카드 목록은 유지하면서 인덱스와 플립 상태만 초기화합니다.
  /// 카드를 다시 시작점으로 되돌아가고 싶을 때 사용합니다.
  void reset() {
    _currentCardIndex = 0;
    _isFlipped = false;
    notifyListeners();
  }

  /// 총 카드 수
  int get cardCount => _cards.length;

  /// 현재까지 본 카드 수 (1-based)
  ///
  /// 사용자에게 진행 상황을 보여줄 때 유용합니다.
  int get progress {
    if (_cards.isEmpty) return 0;
    return _currentCardIndex + 1;
  }

  /// 학습 진행률 (0.0 ~ 1.0)
  ///
  /// 진행 상태바나 프로그레스 표시에 사용됩니다.
  /// 현재 인덱스를 전체 카드 수로 나눈 값입니다.
  double get progressPercentage {
    if (_cards.isEmpty) return 0.0;
    return _currentCardIndex / _cards.length;
  }

  /// 현재 카드가 첫 카드인지 여부
  bool get isFirstCard => _currentCardIndex == 0;

  /// 현재 카드가 마지막 카드인지 여부
  bool get isLastCard => _currentCardIndex == _cards.length - 1;

  /// 플립 상태를 초기화하는 내부 헬퍼 메서드
  ///
  /// 카드 이동 시 호출되어 일관된 사용자 경험을 제공합니다.
  void _resetFlipState() {
    _isFlipped = false;
  }

  /// 인덱스를 유효한 범위로 조정하는 내부 헬퍼 메서드
  ///
  /// [index] 조정할 인덱스
  ///
  /// 0 미만이면 0으로, 마지막 인덱스를 초과하면 마지막 인덱스로 조정합니다.
  int _clampIndex(int index) {
    if (index < 0) return 0;
    if (index >= _cards.length) return _cards.length - 1;
    return index;
  }

  /// 메모리리 해제를 수행합니다
  ///
  /// Provider가 더 이상 사용되지 않을 때 호출됩니다.
  @override
  void dispose() {
    _cards.clear();
    super.dispose();
  }
}