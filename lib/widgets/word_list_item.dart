import 'package:flutter/material.dart';
import 'package:daily_english_100/models/word.dart';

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
    return Card(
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
              _buildMemorizedIcon(context),
            ],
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
      children: [
        Text(
          word.english,
          style: const TextStyle(
            fontSize: 18.0,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 4.0),
        Text(
          word.meanings.join(', '),
          style: const TextStyle(
            fontSize: 14.0,
            color: Colors.black54,
          ),
        ),
      ],
    );
  }

  /// 암기 상태를 나타내는 아이콘을 빌드합니다.
  Widget _buildMemorizedIcon(BuildContext context) {
    return Icon(
      isMemorized ? Icons.check_box : Icons.check_box_outline_blank,
      color: isMemorized
          ? Theme.of(context).primaryColor
          : Colors.grey.shade400,
      size: 24.0,
    );
  }
}