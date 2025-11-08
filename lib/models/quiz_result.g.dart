// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'quiz_result.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

QuizResult _$QuizResultFromJson(Map<String, dynamic> json) => QuizResult(
      id: json['id'] as String,
      quizTitle: json['quizTitle'] as String,
      questions: (json['questions'] as List<dynamic>)
          .map((e) => QuizQuestion.fromJson(e as Map<String, dynamic>))
          .toList(),
      userAnswers: (json['userAnswers'] as List<dynamic>)
          .map((e) => (e as num).toInt())
          .toList(),
      correctAnswers: (json['correctAnswers'] as List<dynamic>)
          .map((e) => (e as num).toInt())
          .toList(),
      startedAt: DateTime.parse(json['startedAt'] as String),
      completedAt: DateTime.parse(json['completedAt'] as String),
      timeSpentInSeconds: (json['timeSpentInSeconds'] as num).toInt(),
      category: json['category'] as String,
      difficulty: const QuizDifficultyConverter()
          .fromJson(json['difficulty'] as String),
      accuracy: (json['accuracy'] as num?)?.toDouble(),
      performanceLevel: _$JsonConverterFromJson<String, QuizPerformanceLevel>(
          json['performanceLevel'],
          const QuizPerformanceLevelConverter().fromJson),
    );

Map<String, dynamic> _$QuizResultToJson(QuizResult instance) =>
    <String, dynamic>{
      'id': instance.id,
      'quizTitle': instance.quizTitle,
      'questions': instance.questions,
      'userAnswers': instance.userAnswers,
      'correctAnswers': instance.correctAnswers,
      'startedAt': instance.startedAt.toIso8601String(),
      'completedAt': instance.completedAt.toIso8601String(),
      'timeSpentInSeconds': instance.timeSpentInSeconds,
      'category': instance.category,
      'difficulty': const QuizDifficultyConverter().toJson(instance.difficulty),
      'accuracy': instance.accuracy,
      'performanceLevel': const QuizPerformanceLevelConverter()
          .toJson(instance.performanceLevel),
    };

Value? _$JsonConverterFromJson<Json, Value>(
  Object? json,
  Value? Function(Json json) fromJson,
) =>
    json == null ? null : fromJson(json as Json);
