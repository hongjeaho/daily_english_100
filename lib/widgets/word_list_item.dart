import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:daily_english_100/models/word.dart';
import 'package:daily_english_100/providers/word_provider.dart';

/// 단어 리스트 아이템 위젯
///
/// [Word] 객체를 표시하는 커스텀 위젯입니다.
/// 단어 번호, 영어 단어, 한글 의미를 표시하고 암기 상태를 체크박스로 보여줍니다.
///
/// 기능:
/// - 단어 번호를 둥근 배경으로 표시
/// - 영어 단어와 한글 의미를 카드 형태로 표시
/// - 암기 상태에 따른 체크박스 아이콘 표시
/// - 탭 이벤트 처리 및 ripple 효과
///
/// 사용 예시:
/// ```dart
/// WordListItem(
///   wordNumber: 1,
///   word: word,
///   isMemorized: false,
///   onTap: () => print('Word tapped!'),
/// )
/// ```
class WordListItem extends StatelessWidget {
  /// 단어 번호 (1부터 시작)
  ///
  /// 리스트에서 단어의 순서를 나타냅니다.
  final int wordNumber;

  /// 표시할 단어 데이터
  ///
  /// 영어 단어, 발음, 의미, 예문 등의 정보를 포함합니다.
  final Word word;

  /// 암기 완료 여부
  ///
  /// true일 경우 체크된 체크박스를, false일 경우 빈 체크박스를 표시합니다.
  final bool isMemorized;

  /// 탭 이벤트 콜백
  ///
  /// 아이템이 탭되었을 때 호출되는 콜백 함수입니다.
  /// null일 경우 탭 이벤트가 무시됩니다.
  final VoidCallback? onTap;

  const WordListItem({
    Key? key,
    required this.wordNumber,
    required this.word,
    required this.isMemorized,
    this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: Card(
        margin: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 4.0),
        elevation: 2.0,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12.0),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              children: [
                _buildWordNumber(context),
                const SizedBox(width: 16.0),
                Expanded(child: _buildWordInfo()),
                const SizedBox(width: 16.0),
                _buildActionIcons(context),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// 단어 번호를 표시하는 둥근 컨테이너를 빌드합니다.
  Widget _buildWordNumber(BuildContext context) {
    return Container(
      width: 32.0,
      height: 32.0,
      decoration: BoxDecoration(
        color: Theme.of(context).primaryColor.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(16.0),
      ),
      child: Center(
        child: Text(
          wordNumber.toString(),
          style: const TextStyle(
            fontSize: 16.0,
            fontWeight: FontWeight.w500,
            color: Colors.black87,
          ),
        ),
      ),
    );
  }

  /// 단어 정보(영어 단어, 한글 의미)를 표시하는 컬럼을 빌드합니다.
  Widget _buildWordInfo() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Flexible(
          child: Text(
            word.english,
            style: const TextStyle(
              fontSize: 16.0,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        const SizedBox(height: 2.0),
        Flexible(
          child: Text(
            word.meanings.join(', '),
            style: const TextStyle(
              fontSize: 13.0,
              color: Colors.black54,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  /// 암기 및 즐겨찾기 상태를 나타내는 아이콘들을 빌드합니다.
  ///
  /// 햅틱 피드백, 애니메이션, 그리고 개선된 접근성을 제공합니다.
  Widget _buildActionIcons(BuildContext context) {
    return Consumer<WordProvider>(
      builder: (context, wordProvider, child) {
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            // 즐겨찾기 아이콘 - 더 크고 시각적으로 돋보이게
            FutureBuilder<bool>(
              future: wordProvider.isFavorite(word.id.toString()),
              initialData: false,
              builder: (context, snapshot) {
                final isFavorite = snapshot.data ?? false;

                return AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  curve: Curves.easeInOut,
                  child: Tooltip(
                    message: isFavorite ? '즐겨찾기에서 제거' : '즐겨찾기에 추가',
                    child: IconButton(
                      icon: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 300),
                        transitionBuilder: (child, animation) {
                          return ScaleTransition(
                            scale: animation,
                            child: child,
                          );
                        },
                        child: Icon(
                          isFavorite ? Icons.favorite : Icons.favorite_border,
                          key: ValueKey(isFavorite),
                          color: isFavorite ? Colors.red.shade400 : Colors.grey.shade600,
                          size: 22,
                        ),
                      ),
                      onPressed: () async {
                        // 햅틱 피드백
                        HapticFeedback.lightImpact();
                        await wordProvider.toggleFavorite(word.id.toString());

                        // 성공적인 토글 시 시각적 피드백
                        if (context.mounted) {
                          final newFavoriteState = await wordProvider.isFavorite(word.id.toString());
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).hideCurrentSnackBar();
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  newFavoriteState
                                    ? '즐겨찾기에 추가되었습니다'
                                    : '즐겨찾기에서 제거되었습니다',
                                  style: const TextStyle(fontSize: 14),
                                ),
                                duration: const Duration(milliseconds: 1500),
                                behavior: SnackBarBehavior.floating,
                                margin: const EdgeInsets.all(8),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                backgroundColor: Colors.grey.shade800,
                              ),
                            );
                          }
                        }
                      },
                      constraints: const BoxConstraints(
                        minWidth: 36,
                        minHeight: 36,
                      ),
                      padding: EdgeInsets.zero,
                      splashRadius: 18,
                    ),
                  ),
                );
              },
            ),
            const SizedBox(width: 6.0),
            // 암기 상태 아이콘 - 약간 더 작게
            Tooltip(
              message: isMemorized ? '암기 완료 취소' : '암기 완료',
              child: Icon(
                isMemorized ? Icons.check_circle : Icons.check_circle_outline,
                color: isMemorized
                    ? Theme.of(context).primaryColor
                    : Colors.grey.shade400,
                size: 22.0,
              ),
            ),
          ],
        );
      },
    );
  }
}