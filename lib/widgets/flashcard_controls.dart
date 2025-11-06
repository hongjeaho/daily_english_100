import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/flashcard_provider.dart';
import '../providers/flashcard_settings_provider.dart';

/// 플래시카드 조작 컨트롤 위젯
///
/// 플래시카드 학습 시 필요한 모든 컨트롤(이전/다음 버튼, 설정 등)을 제공합니다.
/// 사용자가 직관적으로 플래시카드를 조작할 수 있도록 합니다.
class FlashcardControls extends StatelessWidget {
  const FlashcardControls({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<FlashcardProvider>(
      builder: (context, flashcardProvider, child) {
        return Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // 상단 진행 상태 표시
              _buildProgressIndicator(context, flashcardProvider),

              const SizedBox(height: 16.0),

              // 중단 버튼 그룹
              _buildNavigationButtons(context, flashcardProvider),

              const SizedBox(height: 16.0),

              // 하단 액션 버튼
              _buildActionButtons(context, flashcardProvider),
            ],
          ),
        );
      },
    );
  }

  /// 진행 상태 표시기
  Widget _buildProgressIndicator(BuildContext context, FlashcardProvider provider) {
    final currentIndex = provider.currentCardIndex;
    final totalCards = provider.cards.length;

    return Column(
      children: [
        Text(
          '${currentIndex + 1} / $totalCards',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8.0),
        LinearProgressIndicator(
          value: totalCards > 0 ? (currentIndex + 1) / totalCards : 0.0,
          backgroundColor: Colors.grey.shade300,
          valueColor: AlwaysStoppedAnimation<Color>(
            Theme.of(context).primaryColor,
          ),
        ),
      ],
    );
  }

  /// 네비게이션 버튼 그룹 (이전/다음)
  Widget _buildNavigationButtons(BuildContext context, FlashcardProvider provider) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        // 이전 버튼
        Expanded(
          child: ElevatedButton.icon(
            onPressed: provider.hasPreviousCard
                ? () => provider.previousCard()
                : null,
            icon: const Icon(Icons.arrow_back),
            label: const Text('이전'),
            style: ElevatedButton.styleFrom(
              backgroundColor: provider.hasPreviousCard
                  ? Theme.of(context).primaryColor
                  : Colors.grey.shade300,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 12.0),
            ),
          ),
        ),

        const SizedBox(width: 16.0),

        // 뒤집기 버튼
        Expanded(
          child: ElevatedButton.icon(
            onPressed: () => provider.flipCard(),
            icon: Icon(
              provider.isFlipped ? Icons.visibility : Icons.visibility_off,
            ),
            label: Text(provider.isFlipped ? '앞면' : '뒷면'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Theme.of(context).primaryColor.withValues(alpha: 0.8),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 12.0),
            ),
          ),
        ),

        const SizedBox(width: 16.0),

        // 다음 버튼
        Expanded(
          child: ElevatedButton.icon(
            onPressed: provider.hasNextCard
                ? () => provider.nextCard()
                : null,
            icon: const Icon(Icons.arrow_forward),
            label: const Text('다음'),
            style: ElevatedButton.styleFrom(
              backgroundColor: provider.hasNextCard
                  ? Theme.of(context).primaryColor
                  : Colors.grey.shade300,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 12.0),
            ),
          ),
        ),
      ],
    );
  }

  /// 액션 버튼 그룹 (설정, 암기 완료 등)
  Widget _buildActionButtons(BuildContext context, FlashcardProvider provider) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        // 설정 버튼
        Expanded(
          child: OutlinedButton.icon(
            onPressed: () => _showSettingsDialog(context),
            icon: const Icon(Icons.settings),
            label: const Text('설정'),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 12.0),
              side: BorderSide(color: Theme.of(context).primaryColor),
              foregroundColor: Theme.of(context).primaryColor,
            ),
          ),
        ),

        const SizedBox(width: 16.0),

        // 암기 완료 버튼
        Expanded(
          child: ElevatedButton.icon(
            onPressed: () => _markAsMemorized(context, provider),
            icon: const Icon(Icons.check_circle),
            label: const Text('암기 완료'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 12.0),
            ),
          ),
        ),
      ],
    );
  }

  /// 설정 다이얼로그 표시
  void _showSettingsDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return Consumer<FlashcardSettingsProvider>(
          builder: (context, settingsProvider, child) {
            return AlertDialog(
              title: const Text('플래시카드 설정'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SwitchListTile(
                    title: const Text('랜덤 순서'),
                    subtitle: const Text('카드를 무작위 순서로 표시'),
                    value: settingsProvider.isRandomOrder,
                    onChanged: (value) => settingsProvider.toggleRandomOrder(),
                  ),
                  SwitchListTile(
                    title: const Text('암기한 단어 제외'),
                    subtitle: const Text('이미 암기한 단어는 건너뛰기'),
                    value: settingsProvider.excludeMemorized,
                    onChanged: (value) => settingsProvider.toggleExcludeMemorized(),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('닫기'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  /// 현재 카드를 암기 완료로 표시
  void _markAsMemorized(BuildContext context, FlashcardProvider provider) {
    final currentCard = provider.currentCard;
    if (currentCard != null) {
      // TODO: 현재 카드를 암기 완료로 표시하는 로직 구현
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${currentCard.english}를 암기 완료로 표시했습니다'),
          backgroundColor: Colors.green,
        ),
      );
    }
  }
}