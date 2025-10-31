import 'package:json_annotation/json_annotation.dart';
import 'package:flutter/foundation.dart';

part 'word.g.dart';

/// 영어 단어를 나타내는 불변 데이터 모델 클래스
///
/// 100개 필수 영어 단어 학습 앱의 핵심 데이터 구조로서,
/// 영어 단어, 발음, 의미, 품사, 예문, 동의어, 반의어 정보를 포함합니다.
@JsonSerializable()
class Word {
  final int id;
  final String english;
  final String pronunciation;
  final List<String> meanings;
  final String partOfSpeech;
  final List<Map<String, dynamic>> examples;
  final List<String> synonyms;
  final List<String> antonyms;

  Word({
    required this.id,
    required this.english,
    required this.pronunciation,
    required this.meanings,
    required this.partOfSpeech,
    required this.examples,
    required this.synonyms,
    required this.antonyms,
  });

  factory Word.fromJson(Map<String, dynamic> json) => _$WordFromJson(json);
  Map<String, dynamic> toJson() => _$WordToJson(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Word &&
        other.id == id &&
        other.english == english &&
        other.pronunciation == pronunciation &&
        other.partOfSpeech == partOfSpeech &&
        _listEquals(other.meanings, meanings) &&
        _mapListEquals(other.examples, examples) &&
        _listEquals(other.synonyms, synonyms) &&
        _listEquals(other.antonyms, antonyms);
  }

  /// 두 리스트가 동등한지 비교하는 헬퍼 메서드
  bool _listEquals<T>(List<T> a, List<T> b) {
    if (a.length != b.length) return false;
    for (int i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }

  /// 두 맵 리스트가 동등한지 비교하는 헬퍼 메서드
  bool _mapListEquals(List<Map<String, dynamic>> a, List<Map<String, dynamic>> b) {
    if (a.length != b.length) return false;
    for (int i = 0; i < a.length; i++) {
      if (!_mapEquals(a[i], b[i])) return false;
    }
    return true;
  }

  /// 두 맵이 동등한지 비교하는 헬퍼 메서드
  bool _mapEquals(Map<String, dynamic> a, Map<String, dynamic> b) {
    if (a.length != b.length) return false;
    for (final key in a.keys) {
      if (!b.containsKey(key) || a[key] != b[key]) return false;
    }
    return true;
  }

  @override
  int get hashCode {
    return Object.hashAll([
      id,
      english,
      pronunciation,
      partOfSpeech,
      Object.hashAll(meanings),
      Object.hashAll(examples.map(_mapHash)),
      Object.hashAll(synonyms),
      Object.hashAll(antonyms),
    ]);
  }

  /// 맵 객체의 일관된 해시 코드를 생성하는 헬퍼 메서드
  int _mapHash(Map<String, dynamic> map) {
    final sortedKeys = map.keys.toList()..sort();
    return Object.hashAll(sortedKeys.map((key) => Object.hash(key, map[key])));
  }

  @override
  String toString() {
    return 'Word(id: $id, english: $english, pronunciation: $pronunciation, meanings: $meanings, partOfSpeech: $partOfSpeech)';
  }
}