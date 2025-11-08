// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'quiz_question.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

QuizQuestion _$QuizQuestionFromJson(Map<String, dynamic> json) => QuizQuestion(
      id: (json['id'] as num).toInt(),
      word: Word.fromJson(json['word'] as Map<String, dynamic>),
      questionText: json['questionText'] as String,
      options:
          (json['options'] as List<dynamic>).map((e) => e as String).toList(),
      correctAnswerIndex: (json['correctAnswerIndex'] as num).toInt(),
      explanation: json['explanation'] as String,
      difficulty: const QuizDifficultyConverter()
          .fromJson(json['difficulty'] as String),
      category: json['category'] as String,
      createdAt: json['createdAt'] == null
          ? null
          : DateTime.parse(json['createdAt'] as String),
    );

Map<String, dynamic> _$QuizQuestionToJson(QuizQuestion instance) =>
    <String, dynamic>{
      'id': instance.id,
      'word': instance.word,
      'questionText': instance.questionText,
      'options': instance.options,
      'correctAnswerIndex': instance.correctAnswerIndex,
      'explanation': instance.explanation,
      'difficulty': const QuizDifficultyConverter().toJson(instance.difficulty),
      'category': instance.category,
      'createdAt': instance.createdAt.toIso8601String(),
    };
