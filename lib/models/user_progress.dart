import 'package:json_annotation/json_annotation.dart';

part 'user_progress.g.dart';

/// 사용자의 단어 학습 진도 상태를 나타내는 모델 클래스
///
/// 각 단어별로 암기 상태, 즐겨찾기, 복습 횟수, 마지막 복습 시간을 관리합니다.
/// 불변(immutable) 객체이며 copyWith() 메서드로 상태를 업데이트합니다.
@JsonSerializable()
class UserProgress {
  /// 단어 고유 ID
  final String wordId;

  /// 암기 완료 여부
  final bool isMemorized;

  /// 즐겨찾기 추가 여부
  final bool isFavorite;

  /// 복습 횟수
  final int reviewCount;

  /// 마지막 복습 시간 (null이면 복습하지 않음)
  final DateTime? lastReviewedAt;

  /// UserProgress 객체를 생성합니다.
  ///
  /// [wordId]는 필수이며, 나머지 필드들은 기본값을 가집니다.
  const UserProgress({
    required this.wordId,
    this.isMemorized = false,
    this.isFavorite = false,
    this.reviewCount = 0,
    this.lastReviewedAt,
  });

  /// JSON으로부터 UserProgress 객체를 생성합니다.
  ///
  /// [json]은 서버 또는 로컬 저장소에서 읽어온 데이터입니다.
  factory UserProgress.fromJson(Map<String, dynamic> json) =>
      _$UserProgressFromJson(json);

  /// UserProgress 객체를 JSON으로 변환합니다.
  ///
  /// 반환된 Map은 SharedPreferences에 저장할 수 있습니다.
  Map<String, dynamic> toJson() => _$UserProgressToJson(this);

  /// 지정된 필드값만 변경한 새로운 UserProgress 객체를 반환합니다.
  ///
  /// 기존 객체는 변경되지 않으며(불변성), 새로운 객체가 반환됩니다.
  ///
  /// 예시:
  /// ```dart
  /// final newProgress = progress.copyWith(
  ///   isMemorized: true,
  ///   reviewCount: progress.reviewCount + 1,
  /// );
  /// ```
  UserProgress copyWith({
    String? wordId,
    bool? isMemorized,
    bool? isFavorite,
    int? reviewCount,
    DateTime? lastReviewedAt,
  }) {
    return UserProgress(
      wordId: wordId ?? this.wordId,
      isMemorized: isMemorized ?? this.isMemorized,
      isFavorite: isFavorite ?? this.isFavorite,
      reviewCount: reviewCount ?? this.reviewCount,
      lastReviewedAt: lastReviewedAt ?? this.lastReviewedAt,
    );
  }

  /// 두 UserProgress 객체가 동일한지 비교합니다.
  ///
  /// 모든 필드값이 동일해야 true를 반환합니다.
  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is UserProgress &&
        other.wordId == wordId &&
        other.isMemorized == isMemorized &&
        other.isFavorite == isFavorite &&
        other.reviewCount == reviewCount &&
        other.lastReviewedAt == lastReviewedAt;
  }

  /// UserProgress 객체의 해시 코드를 반환합니다.
  ///
  /// == 연산자와 일관성을 유지하기 위해 모든 필드를 사용합니다.
  @override
  int get hashCode {
    return Object.hash(
      wordId,
      isMemorized,
      isFavorite,
      reviewCount,
      lastReviewedAt,
    );
  }

  /// UserProgress 객체의 문자열 표현을 반환합니다.
  ///
  /// 주로 디버깅에 사용됩니다.
  @override
  String toString() {
    return 'UserProgress(wordId: $wordId, isMemorized: $isMemorized, isFavorite: $isFavorite, reviewCount: $reviewCount, lastReviewedAt: $lastReviewedAt)';
  }
}