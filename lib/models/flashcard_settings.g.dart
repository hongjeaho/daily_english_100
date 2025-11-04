// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'flashcard_settings.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

FlashcardSettings _$FlashcardSettingsFromJson(Map<String, dynamic> json) =>
    FlashcardSettings(
      isRandomOrder: json['isRandomOrder'] as bool,
      excludeMemorized: json['excludeMemorized'] as bool,
      selectedCategory: json['selectedCategory'] as String?,
    );

Map<String, dynamic> _$FlashcardSettingsToJson(FlashcardSettings instance) =>
    <String, dynamic>{
      'isRandomOrder': instance.isRandomOrder,
      'excludeMemorized': instance.excludeMemorized,
      'selectedCategory': instance.selectedCategory,
    };
