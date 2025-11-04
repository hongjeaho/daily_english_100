import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/flashcard_provider.dart';
import '../models/word.dart';

/// 플래시카드 학습을 위한 인터랙티브 위젯
///
/// 이 위젯은 영어 단어와 한글 뜻을 시각적으로 전환하여 보여주는
/// 플래시카드 학습 모드의 핵심 UI 컴포넌트입니다.
///
/// ## 주요 기능
/// - **앞면**: 영어 단어, 발음 기호, 품사 표시
/// - **뒷면**: 한글 뜻 목록 표시
/// - **인터랙션**: 탭하여 카드 뒤집기
/// - **애니메이션**: 300ms 부드러운 플립 효과
/// - **상태 연동**: FlashcardProvider와 실시간 동기화
///
/// ## 사용 예시
/// ```dart
/// FlashcardWidget()
/// ```
///
/// ## 주의사항
/// - 반드시 FlashcardProvider를 제공해야 합니다
/// - currentCard가 null인 경우 빈 카드를 표시합니다
/// - 항상 앞면(영어 단어)부터 시작합니다
class FlashcardWidget extends StatelessWidget {
  /// 애니메이션 지연 시간 (밀리초)
  static const Duration _animationDuration = Duration(milliseconds: 300);

  /// FlashcardWidget 생성자
  const FlashcardWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Builder(
      builder: (context) {
        try {
          return Consumer<FlashcardProvider>(
            builder: (context, provider, child) {
              final currentCard = provider.currentCard;

              // Provider 연동 실패 처리
              if (currentCard == null) {
                return _buildEmptyCard();
              }

              return GestureDetector(
                onTap: provider.flipCard,
                child: AnimatedSwitcher(
                  duration: _animationDuration,
                  transitionBuilder: (child, animation) {
                    return _buildFlipTransition(child, animation);
                  },
                  layoutBuilder: (currentChild, previousChildren) {
                    return Stack(
                      alignment: Alignment.center,
                      children: <Widget>[
                        ...previousChildren,
                        if (currentChild != null) currentChild,
                      ],
                    );
                  },
                  child: provider.isFlipped
                      ? _buildBackSide(currentCard)
                      : _buildFrontSide(currentCard),
                ),
              );
            },
          );
        } catch (e) {
          // Provider 연동 실패 시 빈 카드 표시
          return _buildEmptyCard();
        }
      },
    );
  }

  /// 카드 앞면을 구성하는 메서드
  ///
  /// 영어 단어, 발음 기호, 품사를 표시합니다.
  ///
  /// [word] 표시할 단어 데이터
  Widget _buildFrontSide(Word word) {
    return _buildCard(
      key: const ValueKey('front'),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // 영어 단어
          Text(
            word.english,
            style: const TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          // 발음 기호
          Text(
            word.pronunciation,
            style: const TextStyle(
              fontSize: 18,
              color: Colors.black54,
              fontStyle: FontStyle.italic,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          // 품사
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 4,
            ),
            decoration: BoxDecoration(
              color: Colors.blue.shade100,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Text(
              word.partOfSpeech,
              style: const TextStyle(
                fontSize: 14,
                color: Colors.blue,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// 카드 뒷면을 구성하는 메서드
  ///
  /// 한글 뜻 목록을 표시합니다.
  ///
  /// [word] 표시할 단어 데이터
  Widget _buildBackSide(Word word) {
    return _buildCard(
      key: const ValueKey('back'),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text(
            '의미',
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 24),
          // 한글 뜻 목록
          ...word.meanings.map((meaning) {
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Text(
                meaning,
                style: const TextStyle(
                  fontSize: 24,
                  color: Colors.black87,
                  fontWeight: FontWeight.w600,
                ),
                textAlign: TextAlign.center,
              ),
            );
          }),
        ],
      ),
    );
  }

  /// 기본 카드 스타일을 적용하는 메서드
  ///
  /// 그림자, 둥근 모서리, 배경색 등 카드 디자인을 적용합니다.
  ///
  /// [key] 위젯의 고유 키 (선택사항)
  /// [child] 카드 내부에 표시할 위젯
  Widget _buildCard({Key? key, required Widget child}) {
    return Container(
      key: key,
      width: double.infinity,
      height: double.infinity,
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
        border: Border.all(
          color: Colors.grey.shade300,
          width: 1,
        ),
      ),
      child: child,
    );
  }

  /// 빈 카드를 구성하는 메서드
  ///
  /// currentCard가 null일 때 표시됩니다.
  Widget _buildEmptyCard() {
    return Container(
      width: double.infinity,
      height: double.infinity,
      margin: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Colors.grey.shade300,
          width: 2,
          style: BorderStyle.solid,
        ),
      ),
      child: const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.note_alt_outlined,
              size: 48,
              color: Colors.grey,
            ),
            SizedBox(height: 16),
            Text(
              '카드 없음',
              style: TextStyle(
                fontSize: 18,
                color: Colors.grey,
                fontWeight: FontWeight.w500,
              ),
            ),
            SizedBox(height: 8),
            Text(
              '표시할 단어가 없습니다',
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// 플립 전환 애니메이션을 구성하는 메서드
  ///
  /// 3D 플립 효과를 시뮬레이션합니다.
  ///
  /// [child] 애니메이션을 적용할 위젯
  /// [animation] 애니메이션 컨트롤러
  Widget _buildFlipTransition(Widget child, Animation<double> animation) {
    final isShowingFront = child.key == const ValueKey('front');

    return AnimatedBuilder(
      animation: animation,
      builder: (context, child) {
        // 각도 계산 (0도에서 180도까지)
        final angle = animation.value * 3.14159; // π 라디안 = 180도

        // 앞면은 0°에서 90°까지, 뒷면은 90°에서 180°까지
        final rotationAngle = isShowingFront ? angle : angle - 3.14159;

        return Transform(
          alignment: Alignment.center,
          transform: Matrix4.identity()
            ..setEntry(3, 2, 0.001) // 원근 효과
            ..rotateY(rotationAngle),
          child: child,
        );
      },
      child: child,
    );
  }
}