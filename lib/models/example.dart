import 'package:json_annotation/json_annotation.dart';
import 'package:flutter/foundation.dart';

part 'example.g.dart';

/// 영어 예문을 나타내는 불변 데이터 모델 클래스
///
/// 영어 예문과 한국어 번역을 포함하는 간단한 데이터 구조로서,
/// Word 모델의 examples 필드에서 사용됩니다.
@JsonSerializable()
class Example {
  final String english;
  final String korean;

  Example({
    required this.english,
    required this.korean,
  });

  factory Example.fromJson(Map<String, dynamic> json) => _$ExampleFromJson(json);
  Map<String, dynamic> toJson() => _$ExampleToJson(this);

  /// 일부 필드를 수정하여 새 Example 객체를 생성합니다
  Example copyWith({
    String? english,
    String? korean,
  }) {
    return Example(
      english: english ?? this.english,
      korean: korean ?? this.korean,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Example &&
        other.english == english &&
        other.korean == korean;
  }

  @override
  int get hashCode {
    return Object.hash(english, korean);
  }

  @override
  String toString() {
    return 'Example(english: $english, korean: $korean)';
  }
}