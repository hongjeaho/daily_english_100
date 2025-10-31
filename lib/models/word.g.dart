// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'word.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Word _$WordFromJson(Map<String, dynamic> json) => Word(
      id: (json['id'] as num).toInt(),
      english: json['english'] as String,
      pronunciation: json['pronunciation'] as String,
      meanings:
          (json['meanings'] as List<dynamic>).map((e) => e as String).toList(),
      partOfSpeech: json['partOfSpeech'] as String,
      examples: (json['examples'] as List<dynamic>)
          .map((e) => e as Map<String, dynamic>)
          .toList(),
      synonyms:
          (json['synonyms'] as List<dynamic>).map((e) => e as String).toList(),
      antonyms:
          (json['antonyms'] as List<dynamic>).map((e) => e as String).toList(),
    );

Map<String, dynamic> _$WordToJson(Word instance) => <String, dynamic>{
      'id': instance.id,
      'english': instance.english,
      'pronunciation': instance.pronunciation,
      'meanings': instance.meanings,
      'partOfSpeech': instance.partOfSpeech,
      'examples': instance.examples,
      'synonyms': instance.synonyms,
      'antonyms': instance.antonyms,
    };
