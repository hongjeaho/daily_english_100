import 'package:json_annotation/json_annotation.dart';
import 'package:daily_english_100/models/word.dart';

part 'quiz_question.g.dart';

/// 퀴즈 난이도를 나타내는 enum
enum QuizDifficulty {
  easy,
  medium,
  hard,
}

/// QuizDifficulty 확장 메서드
extension QuizDifficultyExtension on QuizDifficulty {
  /// JSON으로 직렬화
  String toJson() => name;

  /// JSON에서 역직렬화
  static QuizDifficulty fromJson(String json) {
    switch (json.toLowerCase()) {
      case 'easy':
        return QuizDifficulty.easy;
      case 'medium':
        return QuizDifficulty.medium;
      case 'hard':
        return QuizDifficulty.hard;
      default:
        throw ArgumentError('Invalid QuizDifficulty: $json');
    }
  }
}

/// 퀴즈 문제를 나타내는 불변 데이터 모델 클래스
///
/// 영어 단어 학습 퀴즈의 개별 문제를 나타냅니다.
/// JSON 직렬화/역직렬화를 지원하며, 다양한 유틸리티 메서드를 제공합니다.
@JsonSerializable()
class QuizQuestion {
  final int id;
  final Word word;
  final String questionText;
  final List<String> options;
  final int correctAnswerIndex;
  final String explanation;
  @QuizDifficultyConverter()
  final QuizDifficulty difficulty;
  final String category;
  final DateTime createdAt;

  QuizQuestion({
    required this.id,
    required this.word,
    required this.questionText,
    required this.options,
    required this.correctAnswerIndex,
    required this.explanation,
    required this.difficulty,
    required this.category,
    DateTime? createdAt,
  })  : createdAt = createdAt ?? DateTime.now(),
        assert(options.isNotEmpty, 'Options cannot be empty'),
        assert(
          correctAnswerIndex >= 0 && correctAnswerIndex < options.length,
          'Correct answer index must be within options range',
        );

  /// JSON에서 QuizQuestion 객체 생성
  factory QuizQuestion.fromJson(Map<String, dynamic> json) =>
      _$QuizQuestionFromJson(json);

  /// QuizQuestion 객체를 JSON으로 변환
  Map<String, dynamic> toJson() => _$QuizQuestionToJson(this);

  /// 정답 텍스트 반환
  String getCorrectAnswer() {
    return options[correctAnswerIndex];
  }

  /// 특정 인덱스가 정답인지 확인
  bool isCorrectAnswer(int selectedIndex) {
    return selectedIndex == correctAnswerIndex;
  }

  /// 텍스트로 정답 확인 (대소문자 구분 없음, 공백 제거)
  bool isCorrectAnswerByText(String answer) {
    if (answer.trim().isEmpty) return false;

    final normalizedAnswer = answer.trim().toLowerCase();
    final correctAnswer = getCorrectAnswer().toLowerCase();

    return normalizedAnswer == correctAnswer;
  }

  /// 일부 필드를 수정한 새 객체 생성
  QuizQuestion copyWith({
    int? id,
    Word? word,
    String? questionText,
    List<String>? options,
    int? correctAnswerIndex,
    String? explanation,
    QuizDifficulty? difficulty,
    String? category,
    DateTime? createdAt,
  }) {
    return QuizQuestion(
      id: id ?? this.id,
      word: word ?? this.word,
      questionText: questionText ?? this.questionText,
      options: options ?? this.options,
      correctAnswerIndex: correctAnswerIndex ?? this.correctAnswerIndex,
      explanation: explanation ?? this.explanation,
      difficulty: difficulty ?? this.difficulty,
      category: category ?? this.category,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  /// 객체 동등성 비교
  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is QuizQuestion &&
        other.id == id &&
        other.word == word &&
        other.questionText == questionText &&
        _listEquals(other.options, options) &&
        other.correctAnswerIndex == correctAnswerIndex &&
        other.explanation == explanation &&
        other.difficulty == difficulty &&
        other.category == category;
  }

  /// 해시 코드 생성
  @override
  int get hashCode {
    return Object.hashAll([
      id,
      word,
      questionText,
      Object.hashAll(options),
      correctAnswerIndex,
      explanation,
      difficulty,
      category,
    ]);
  }

  /// 문자열 표현
  @override
  String toString() {
    return 'QuizQuestion(id: $id, word: ${word.english}, difficulty: $difficulty)';
  }

  /// 두 리스트가 동등한지 비교하는 헬퍼 메서드
  bool _listEquals<T>(List<T> a, List<T> b) {
    if (a.length != b.length) return false;
    for (int i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }
}

/// QuizDifficulty를 위한 JSON 직렬화 컨버터
class QuizDifficultyConverter implements JsonConverter<QuizDifficulty, String> {
  const QuizDifficultyConverter();

  @override
  QuizDifficulty fromJson(String json) => QuizDifficultyExtension.fromJson(json);

  @override
  String toJson(QuizDifficulty object) => object.toJson();
}