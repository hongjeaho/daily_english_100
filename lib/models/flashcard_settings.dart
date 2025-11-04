import 'package:json_annotation/json_annotation.dart';

part 'flashcard_settings.g.dart';

@JsonSerializable()
class FlashcardSettings {
  final bool isRandomOrder;
  final bool excludeMemorized;
  final String? selectedCategory;

  const FlashcardSettings({
    required this.isRandomOrder,
    required this.excludeMemorized,
    this.selectedCategory,
  });

  // 유효한 카테고리 목록
  static const List<String> validCategories = [
    '전체', 'All',
    '명사', 'Noun', 'noun',
    '동사', 'Verb', 'verb',
    '형용사', 'Adjective', 'adjective',
    '부사', 'Adverb', 'adverb',
    '접속사', 'Conjunction', 'conjunction',
    '감탄사', 'Interjection', 'interjection',
  ];

  factory FlashcardSettings.fromJson(Map<String, dynamic> json) {
    try {
      return _$FlashcardSettingsFromJson(json);
    } catch (e) {
      // JSON 파싱 실패 시 기본값 반환
      return const FlashcardSettings(
        isRandomOrder: false,
        excludeMemorized: false,
        selectedCategory: null,
      );
    }
  }

  Map<String, dynamic> toJson() => _$FlashcardSettingsToJson(this);

  FlashcardSettings copyWith({
    bool? isRandomOrder,
    bool? excludeMemorized,
    String? selectedCategory,
    bool clearSelectedCategory = false,
  }) {
    return FlashcardSettings(
      isRandomOrder: isRandomOrder ?? this.isRandomOrder,
      excludeMemorized: excludeMemorized ?? this.excludeMemorized,
      selectedCategory: clearSelectedCategory ? null : (selectedCategory ?? this.selectedCategory),
    );
  }

  /// 카테고리가 유효한지 확인 (대소문자 구분 없음)
  bool isValidCategory(String? category) {
    if (category == null || category.isEmpty) {
      return false;
    }

    return validCategories
        .any((validCategory) =>
            validCategory.toLowerCase() == category.toLowerCase());
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is FlashcardSettings &&
        other.isRandomOrder == isRandomOrder &&
        other.excludeMemorized == excludeMemorized &&
        other.selectedCategory == selectedCategory;
  }

  @override
  int get hashCode =>
      isRandomOrder.hashCode ^
      excludeMemorized.hashCode ^
      selectedCategory.hashCode;

  @override
  String toString() {
    return 'FlashcardSettings('
        'isRandomOrder: $isRandomOrder, '
        'excludeMemorized: $excludeMemorized, '
        'selectedCategory: $selectedCategory)';
  }
}