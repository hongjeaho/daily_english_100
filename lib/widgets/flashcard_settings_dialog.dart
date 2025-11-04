import 'package:flutter/material.dart';
import 'package:daily_english_100/models/flashcard_settings.dart';

class FlashcardSettingsDialog extends StatefulWidget {
  final FlashcardSettings initialSettings;
  final Function(FlashcardSettings) onSave;
  final String? title;
  final List<String> availableCategories;

  const FlashcardSettingsDialog({
    super.key,
    required this.initialSettings,
    required this.onSave,
    this.title,
    this.availableCategories = const [
      '전체',
      '명사',
      '동사',
      '형용사',
      '부사',
      '접속사',
      '감탄사',
    ],
  });

  @override
  State<FlashcardSettingsDialog> createState() => _FlashcardSettingsDialogState();
}

class _FlashcardSettingsDialogState extends State<FlashcardSettingsDialog> {
  late bool _isRandomOrder;
  late bool _excludeMemorized;
  String? _selectedCategory;

  @override
  void initState() {
    super.initState();
    _isRandomOrder = widget.initialSettings.isRandomOrder;
    _excludeMemorized = widget.initialSettings.excludeMemorized;
    _selectedCategory = widget.initialSettings.selectedCategory;
  }

  @override
  Widget build(BuildContext context) {
    final displayTitle = widget.title ?? '플래시카드 설정';

    return AlertDialog(
      title: Text(displayTitle),
      backgroundColor: Theme.of(context).colorScheme.surface,
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 랜덤 순서 스위치
            SwitchListTile(
              title: const Text('랜덤 순서'),
              subtitle: const Text('단어를 무작위 순서로 표시합니다'),
              value: _isRandomOrder,
              onChanged: (value) {
                setState(() {
                  _isRandomOrder = value;
                });
              },
              contentPadding: EdgeInsets.zero,
            ),

            const SizedBox(height: 8),

            // 암기한 단어 제외 스위치
            SwitchListTile(
              title: const Text('암기한 단어 제외'),
              subtitle: const Text('이미 암기한 단어는 표시하지 않습니다'),
              value: _excludeMemorized,
              onChanged: (value) {
                setState(() {
                  _excludeMemorized = value;
                });
              },
              contentPadding: EdgeInsets.zero,
            ),

            const SizedBox(height: 8),

            // 카테고리 선택
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  '카테고리',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  value: _selectedCategory ?? '전체',
                  decoration: const InputDecoration(
                    border: OutlineInputBorder(),
                    isDense: true,
                  ),
                  items: widget.availableCategories.map((category) {
                    return DropdownMenuItem<String>(
                      value: category,
                      child: Text(category),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setState(() {
                      _selectedCategory = value == '전체' ? null : value;
                    });
                  },
                ),
              ],
            ),
          ],
        ),
      ),
      actions: [
        // 취소 버튼
        TextButton(
          onPressed: () {
            Navigator.of(context).pop();
          },
          child: const Text('취소'),
        ),
        // 저장 버튼
        FilledButton(
          onPressed: () {
            final newSettings = FlashcardSettings(
              isRandomOrder: _isRandomOrder,
              excludeMemorized: _excludeMemorized,
              selectedCategory: _selectedCategory,
            );
            widget.onSave(newSettings);
            Navigator.of(context).pop();
          },
          child: const Text('저장'),
        ),
      ],
    );
  }
}