import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/flashcard_provider.dart';
import '../providers/word_provider.dart';
import '../providers/flashcard_settings_provider.dart';
import '../widgets/flashcard_widget.dart';
import '../widgets/flashcard_settings_dialog.dart';
import '../models/flashcard_settings.dart';

/// 플래시카드 학습 메인 화면
///
/// 이 화면은 플래시카드 학습 모드의 중심 인터페이스를 제공합니다.
/// 사용자는 스와이프하거나 버튼을 통해 단어를 학습할 수 있습니다.
///
/// ## 주요 기능
/// - **학습 진도 시각화**: 현재 진행 상황을 명확하게 표시
/// - **스와이프 네비게이션**: 좌우 스와이프로 카드 이동
/// - **학습 컨트롤**: 이전/셔플/다음 버튼 제공
/// - **상태 동기화**: FlashcardProvider와 실시간 동기화
/// - **에러 핸들링**: Provider 연동 실패 시 graceful fallback
/// - **성능 최적화**: 불필요한 리빌드 방지
///
/// ## 사용 예시
/// ```dart
/// MaterialApp(
///   home: MultiProvider(
///     providers: [
///       ChangeNotifierProvider(create: (_) => FlashcardProvider(...)),
///       ChangeNotifierProvider(create: (_) => WordProvider(...)),
///     ],
///     child: FlashcardScreen(),
///   ),
/// )
/// ```
///
/// ## 주의사항
/// - 반드시 FlashcardProvider와 WordProvider를 제공해야 합니다
/// - Provider가 없는 경우 fallback 화면을 표시합니다
/// - PageView와 Provider 상태를 동기화합니다
/// - 모든 에러 상황에서 안정적으로 동작합니다
class FlashcardScreen extends StatefulWidget {
  /// FlashcardScreen 생성자
  const FlashcardScreen({super.key});

  @override
  State<FlashcardScreen> createState() => _FlashcardScreenState();
}

class _FlashcardScreenState extends State<FlashcardScreen>
    with WidgetsBindingObserver {
  static const String _tag = 'FlashcardScreen';

  late PageController _pageController;
  FlashcardProvider? _flashcardProvider;
  WordProvider? _wordProvider;
  bool _isInitialized = false;
  bool _isDisposed = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _pageController = PageController();

    // 에러 핸들링: PageController 초기화 실패 방지
    try {
      _pageController = PageController();
    } catch (e) {
      debugPrint('$_tag: PageController 초기화 실패: $e');
      _pageController = PageController(); // 재시도
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_isInitialized && !_isDisposed) {
      _initializeProviders();
      _loadWords();
      _isInitialized = true;
    }
  }

  /// Provider 초기화 - 강화된 에러 핸들링
  void _initializeProviders() {
    if (_isDisposed) return;

    try {
      _flashcardProvider = context.read<FlashcardProvider>();
      _wordProvider = context.read<WordProvider>();

      // Provider 유효성 검사
      if (_flashcardProvider == null || _wordProvider == null) {
        debugPrint('$_tag: Provider 연동 실패 - null 값 확인됨');
        return;
      }

      debugPrint('$_tag: Provider 초기화 성공');
    } catch (e, stackTrace) {
      debugPrint('$_tag: Provider 초기화 실패: $e');
      debugPrint('$_tag: Stack trace: $stackTrace');
      _flashcardProvider = null;
      _wordProvider = null;
    }
  }

  /// 단어 데이터 로드 - 성능 최적화 및 에러 핸들링
  void _loadWords() {
    if (_isDisposed || _flashcardProvider == null || _wordProvider == null) {
      debugPrint('$_tag: 데이터 로드 조건 불충족 - disposed 또는 Provider null');
      return;
    }

    try {
      final words = _wordProvider!.words;

      // 성능 최적화: 불필요한 로드 방지
      if (words.isEmpty) {
        debugPrint('$_tag: 로드할 단어 없음');
        return;
      }

      // 항상 데이터를 로드하되, FlashcardProvider 내에서 중복 검사
      _flashcardProvider!.loadCards(words);
      debugPrint('$_tag: ${words.length}개 단어 로드 완료');
    } catch (e, stackTrace) {
      debugPrint('$_tag: 단어 로드 실패: $e');
      debugPrint('$_tag: Stack trace: $stackTrace');
    }
  }

  @override
  void dispose() {
    if (_isDisposed) return;
    _isDisposed = true;

    // 안전한 리소스 해제
    try {
      WidgetsBinding.instance.removeObserver(this);
      if (_pageController.hasClients) {
        _pageController.dispose();
      }
    } catch (e) {
      debugPrint('$_tag: dispose 중 에러: $e');
    }

    super.dispose();
  }

  @override
  void didUpdateWidget(FlashcardScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    // 위젯 업데이트 시 필요한 재초기화 로직
    if (_isInitialized && !_isDisposed) {
      _loadWords();
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);
    if (_isDisposed) return;

    switch (state) {
      case AppLifecycleState.resumed:
        debugPrint('$_tag: 앱이 resumed 상태로 복귀');
        // 앱이 다시 활성화될 때 데이터 동기화
        if (_isInitialized) {
          _loadWords();
        }
        break;
      case AppLifecycleState.paused:
        debugPrint('$_tag: 앱이 paused 상태로 전환');
        break;
      case AppLifecycleState.detached:
        debugPrint('$_tag: 앱이 detached 상태로 전환');
        break;
      case AppLifecycleState.inactive:
        debugPrint('$_tag: 앱이 inactive 상태로 전환');
        break;
      case AppLifecycleState.hidden:
        debugPrint('$_tag: 앱이 hidden 상태로 전환');
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isDisposed) {
      return const SizedBox.shrink(); // disposed 상태에서는 빈 위젯 반환
    }

    return Scaffold(
      appBar: _buildAppBar(),
      body: _buildBodyWrapper(),
    );
  }

  /// Body 래퍼 - 에러 핸들링과 성능 최적화
  Widget _buildBodyWrapper() {
    if (_flashcardProvider == null) {
      return _buildFallbackBody();
    }

    return Consumer<FlashcardProvider>(
      builder: (context, provider, child) {
        // Provider 상태 검증
        if (provider.cardCount < 0) {
          debugPrint('$_tag: 잘못된 카드 수 감지됨: ${provider.cardCount}');
          return _buildFallbackBody();
        }

        return _buildBody(provider);
      },
    );
  }

  /// AppBar를 구성하는 메서드 - 성능 최적화 및 향상된 디자인
  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      title: const Text(
        '플래시카드 학습',
        style: TextStyle(fontWeight: FontWeight.w600),
      ),
      backgroundColor: Theme.of(context).colorScheme.surface,
      foregroundColor: Theme.of(context).colorScheme.onSurface,
      elevation: 0,
      scrolledUnderElevation: 1,
      shadowColor: Theme.of(context).colorScheme.shadow,
      surfaceTintColor: Theme.of(context).colorScheme.surfaceTint,
      // 안전한 뒤로가기 버튼
      automaticallyImplyLeading: true,
      // 성능 최적화: 불필요한 리빌드 방지
      titleSpacing: 20,
      actions: [
        // 설정 버튼
        Consumer<FlashcardSettingsProvider>(
          builder: (context, settingsProvider, child) {
            return IconButton(
              icon: const Icon(Icons.settings),
              tooltip: '플래시카드 설정',
              onPressed: () => _showSettingsDialog(context, settingsProvider),
            );
          },
        ),
        const SizedBox(width: 8),
      ],
    );
  }

  /// 화면 본문을 구성하는 메서드 - 성능 최적화 및 향상된 레이아웃
  ///
  /// 진도 표시, FlashcardWidget, 컨트롤 버튼을 포함합니다.
  ///
  /// [provider] FlashcardProvider 인스턴스
  Widget _buildBody(FlashcardProvider provider) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 300),
      child: Column(
        key: ValueKey('flashcard_body_${provider.cardCount}'),
        children: [
          _buildProgress(provider),
          Expanded(
            child: provider.cardCount == 0
                ? _buildEmptyState()
                : _buildFlashcardArea(provider),
          ),
          if (provider.cardCount > 0) _buildControls(provider),
        ],
      ),
    );
  }

  /// 진도 표시 영역을 구성하는 메서드 - 향상된 디자인과 애니메이션
  ///
  /// 텍스트와 프로그레스 바로 학습 진행 상황을 보여줍니다.
  ///
  /// [provider] FlashcardProvider 인스턴스
  Widget _buildProgress(FlashcardProvider provider) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(16),
          bottomRight: Radius.circular(16),
        ),
        boxShadow: [
          BoxShadow(
            color: Theme.of(context).colorScheme.shadow.withValues(alpha: 0.1),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '학습 진도',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: Theme.of(context).colorScheme.onSurface,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primaryContainer,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '${provider.progress}/${provider.cardCount}',
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: Theme.of(context).colorScheme.onPrimaryContainer,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          LinearProgressIndicator(
            value: provider.progressPercentage,
            minHeight: 8,
            borderRadius: BorderRadius.circular(4),
            backgroundColor: Theme.of(context).colorScheme.surfaceContainerHighest,
            valueColor: AlwaysStoppedAnimation<Color>(
              Theme.of(context).colorScheme.primary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '완료율: ${(provider.progressPercentage * 100).toStringAsFixed(1)}%',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }

  /// FlashcardWidget 영역을 구성하는 메서드 - 향상된 성능 및 에러 핸들링
  ///
  /// PageView를 통해 스와이프 네비게이션을 제공합니다.
  ///
  /// [provider] FlashcardProvider 인스턴스
  Widget _buildFlashcardArea(FlashcardProvider provider) {
    if (_isDisposed || provider.cardCount == 0) {
      return const SizedBox.shrink();
    }

    return PageView.builder(
      controller: _pageController,
      onPageChanged: (index) {
        if (!_isDisposed && index >= 0 && index < provider.cardCount) {
          try {
            provider.goToCard(index);
          } catch (e) {
            debugPrint('$_tag: 페이지 변경 중 에러: $e');
          }
        }
      },
      itemCount: provider.cardCount,
      // 성능 최적화: physics 설정
      physics: const BouncingScrollPhysics(),
      itemBuilder: (context, index) {
        try {
          return Padding(
            padding: const EdgeInsets.all(16),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeInOut,
              child: FlashcardWidget(),
            ),
          );
        } catch (e) {
          debugPrint('$_tag: FlashcardWidget 생성 중 에러: $e');
          return _buildErrorCard();
        }
      },
    );
  }

  /// 컨트롤 버튼 영역을 구성하는 메서드 - 향상된 디자인과 액세서빌리티
  ///
  /// 이전, 셔플, 다음 버튼을 제공합니다.
  ///
  /// [provider] FlashcardProvider 인스턴스
  Widget _buildControls(FlashcardProvider provider) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(16),
          topRight: Radius.circular(16),
        ),
        boxShadow: [
          BoxShadow(
            color: Theme.of(context).colorScheme.shadow.withValues(alpha: 0.1),
            blurRadius: 4,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            _buildControlButton(
              text: '이전',
              icon: Icons.arrow_back_ios_new_rounded,
              onPressed: provider.hasPreviousCard ? () => _safeExecute(provider.previousCard) : null,
              tooltip: '이전 카드로 이동',
            ),
            _buildControlButton(
              text: '셔플',
              icon: Icons.shuffle_rounded,
              onPressed: provider.cardCount > 1 ? () => _safeExecute(provider.shuffleCards) : null,
              tooltip: '카드 순서 섞기',
            ),
            _buildControlButton(
              text: '다음',
              icon: Icons.arrow_forward_ios_rounded,
              onPressed: provider.hasNextCard ? () => _safeExecute(provider.nextCard) : null,
              tooltip: '다음 카드로 이동',
            ),
          ],
        ),
      ),
    );
  }

  /// 안전한 함수 실행 - 에러 핸들링 래퍼
  void _safeExecute(VoidCallback action) {
    if (_isDisposed) return;
    try {
      action();
    } catch (e) {
      debugPrint('$_tag: 액션 실행 중 에러: $e');
    }
  }

  /// 에러 카드 위젯 - FlashcardWidget 생성 실패 시 표시
  Widget _buildErrorCard() {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.errorContainer,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Theme.of(context).colorScheme.error,
          width: 1,
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.error_outline,
            size: 48,
            color: Theme.of(context).colorScheme.error,
          ),
          const SizedBox(height: 16),
          Text(
            '카드 로드 실패',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: Theme.of(context).colorScheme.onErrorContainer,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '화면을 새로고침해주세요',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Theme.of(context).colorScheme.onErrorContainer,
            ),
          ),
        ],
      ),
    );
  }

  /// 개별 컨트롤 버튼을 구성하는 메서드 - 향상된 디자인과 액세서빌리티
  ///
  /// 아이콘과 텍스트가 포함된 버튼을 생성합니다.
  ///
  /// [text] 버튼 텍스트
  /// [icon] 버튼 아이콘
  /// [onPressed] 버튼 누름 콜백
  /// [tooltip] 툴팁 텍스트
  Widget _buildControlButton({
    required String text,
    required IconData icon,
    required VoidCallback? onPressed,
    String? tooltip,
  }) {
    final bool isEnabled = onPressed != null;

    return Tooltip(
      message: tooltip ?? '',
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeInOut,
        child: ElevatedButton.icon(
          onPressed: isEnabled ? () => _safeExecute(onPressed!) : null,
          icon: Icon(
            icon,
            size: 20,
            color: isEnabled
                ? Theme.of(context).colorScheme.onPrimary
                : Theme.of(context).colorScheme.onSurfaceVariant,
          ),
          label: Text(
            text,
            style: TextStyle(
              fontWeight: FontWeight.w600,
              color: isEnabled
                  ? Theme.of(context).colorScheme.onPrimary
                  : Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          style: ElevatedButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
            backgroundColor: isEnabled
                ? Theme.of(context).colorScheme.primary
                : Theme.of(context).colorScheme.surfaceContainerHighest,
            foregroundColor: isEnabled
                ? Theme.of(context).colorScheme.onPrimary
                : Theme.of(context).colorScheme.onSurfaceVariant,
            elevation: isEnabled ? 2 : 0,
            shadowColor: isEnabled
                ? Theme.of(context).colorScheme.primary.withValues(alpha: 0.3)
                : Colors.transparent,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            // 액세서빌리티 개선
            minimumSize: const Size(80, 48),
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
        ),
      ),
    );
  }

  /// Provider가 없을 때의 fallback 화면을 구성하는 메서드 - 향상된 디자인
  ///
  /// Provider 연동 실패 시 표시됩니다.
  Widget _buildFallbackBody() {
    return Container(
      padding: const EdgeInsets.all(24),
      child: Center(
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
          padding: const EdgeInsets.all(32),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.errorContainer,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: Theme.of(context).colorScheme.error.withValues(alpha: 0.3),
              width: 1,
            ),
            boxShadow: [
              BoxShadow(
                color: Theme.of(context).colorScheme.error.withValues(alpha: 0.1),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 500),
                child: Icon(
                  Icons.error_outline_rounded,
                  size: 72,
                  color: Theme.of(context).colorScheme.error,
                ),
              ),
              const SizedBox(height: 24),
              Text(
                '데이터를 불러올 수 없습니다',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  color: Theme.of(context).colorScheme.onErrorContainer,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                '앱을 다시 시작하거나\n나중에 다시 시도해주세요',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onErrorContainer,
                ),
              ),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: () {
                  // 재시도 로직 (향후 구현 가능)
                  debugPrint('$_tag: 재시도 버튼 클릭됨');
                },
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('다시 시도'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Theme.of(context).colorScheme.error,
                  foregroundColor: Theme.of(context).colorScheme.onError,
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// 빈 상태 화면을 구성하는 메서드 - 향상된 디자인과 상호작용
  ///
  /// 학습할 단어가 없을 때 표시됩니다.
  Widget _buildEmptyState() {
    return Container(
      padding: const EdgeInsets.all(24),
      child: Center(
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
          padding: const EdgeInsets.all(32),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: Theme.of(context).colorScheme.outline.withValues(alpha: 0.2),
              width: 1,
            ),
            boxShadow: [
              BoxShadow(
                color: Theme.of(context).colorScheme.shadow.withValues(alpha: 0.05),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 600),
                child: Icon(
                  Icons.school_outlined,
                  size: 72,
                  color: Theme.of(context).colorScheme.outline,
                ),
              ),
              const SizedBox(height: 24),
              Text(
                '학습할 단어가 없습니다',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                '단어 목록을 먼저 불러와주세요\n단어 추가 또는 데이터 동기화가 필요합니다',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 24),
              OutlinedButton.icon(
                onPressed: () {
                  // 단어 추가 화면으로 이동 (향후 구현 가능)
                  debugPrint('$_tag: 단어 추가 버튼 클릭됨');
                },
                icon: const Icon(Icons.add_rounded),
                label: const Text('단어 추가'),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// 설정 다이얼로그 표시
  void _showSettingsDialog(BuildContext context, FlashcardSettingsProvider settingsProvider) {
    showDialog(
      context: context,
      builder: (context) {
        return FlashcardSettingsDialog(
          initialSettings: settingsProvider.settings,
          onSave: (newSettings) async {
            try {
              await settingsProvider.updateSettings(
                isRandomOrder: newSettings.isRandomOrder,
                excludeMemorized: newSettings.excludeMemorized,
                selectedCategory: newSettings.selectedCategory,
              );

              // 설정 변경 후 단어 목록 새로고침
              if (_wordProvider != null) {
                await _wordProvider!.loadWords();
              }

              // FlashcardProvider에 새로운 설정 적용
              if (_flashcardProvider != null) {
                _flashcardProvider!.updateSettings(newSettings);
              }
            } catch (e) {
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('설정 저장 실패: $e'),
                    backgroundColor: Theme.of(context).colorScheme.error,
                  ),
                );
              }
            }
          },
        );
      },
    );
  }
}