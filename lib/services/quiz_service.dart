import 'dart:math';
import 'package:daily_english_100/models/word.dart';
import 'package:daily_english_100/repositories/word_repository.dart';

/// 퀴즈 생성, 정답 검증, 결과 계산을 담당하는 서비스
///
/// 이 클래스는 영어 단어 학습을 위한 퀴즈 기능을 제공합니다.
/// - 랜덤 퀴즈 생성
/// - 사용자 답변 검증
/// - 퀴즈 결과 및 점수 계산
class QuizService {
  final WordRepository wordRepository;
  final Random _random = Random();

  /// QuizService 생성자
  ///
  /// [wordRepository] 단어 데이터 제공자 (필수)
  QuizService({required this.wordRepository});

  /// 영어 단어 퀴즈를 생성합니다
  ///
  /// [quizLength] 생성할 퀴즈 문제 수 (기본값: 10)
  ///
  /// 반환값: 생성된 퀴즈 객체
  ///
  /// 예외:
  /// - Exception: 단어 목록이 비어있을 경우
  ///
  /// 예시:
  /// ```dart
  /// final quiz = await quizService.generateQuiz(5);
  /// print('퀴즈 문제 수: ${quiz.questions.length}');
  /// ```
  Future<Quiz> generateQuiz(int quizLength) async {
    final words = await wordRepository.loadWords();

    if (words.isEmpty) {
      throw Exception('단어 목록이 비어있습니다. 퀴즈를 생성할 수 없습니다.');
    }

    // 실제 생성할 퀴즈 수 계산 (전체 단어 수를 초과하지 않도록)
    final actualLength = quizLength <= words.length ? quizLength : words.length;

    // 랜덤으로 단어 선택
    final selectedWords = _selectRandomWords(words, actualLength);

    // 퀴즈 문제 생성
    final questions = selectedWords.map((word) => _createQuizQuestion(word, words)).toList();

    return Quiz(
      questions: questions,
      createdAt: DateTime.now(),
    );
  }

  /// 사용자 답변을 검증합니다
  ///
  /// [userAnswer] 사용자가 입력한 답변
  /// [correctAnswer] 정답
  ///
  /// 반환값: 정답이면 true, 오답이면 false
  ///
  /// 검증 규칙:
  /// - 대소문자 구분 없음
  /// - 앞뒤 공백 제거
  ///
  /// 예시:
  /// ```dart
  /// final isCorrect = quizService.validateAnswer('Hello', 'hello'); // true
  /// ```
  bool validateAnswer(String userAnswer, String correctAnswer) {
    final normalizedUserAnswer = userAnswer.trim().toLowerCase();
    final normalizedCorrectAnswer = correctAnswer.trim().toLowerCase();

    return normalizedUserAnswer == normalizedCorrectAnswer;
  }

  /// 퀴즈 결과를 계산합니다
  ///
  /// [userAnswers] 사용자 답변 목록
  /// [correctAnswers] 정답 목록
  ///
  /// 반환값: 퀴즈 점수 객체
  ///
  /// 계산 방식:
  /// - 정답 수 계산
  /// - 백분율 점수 계산 (소수점 첫째 자리까지)
  ///
  /// 예시:
  /// ```dart
  /// final score = quizService.calculateScore(userAnswers, correctAnswers);
  /// print('정답률: ${score.percentage}%');
  /// ```
  QuizScore calculateScore(List<String> userAnswers, List<String> correctAnswers) {
    if (userAnswers.isEmpty || correctAnswers.isEmpty) {
      return QuizScore(
        correctAnswers: 0,
        totalQuestions: correctAnswers.length,
        percentage: 0.0,
      );
    }

    int correctCount = 0;
    final minLength = userAnswers.length < correctAnswers.length
        ? userAnswers.length
        : correctAnswers.length;

    for (int i = 0; i < minLength; i++) {
      if (validateAnswer(userAnswers[i], correctAnswers[i])) {
        correctCount++;
      }
    }

    final rawPercentage = correctAnswers.isNotEmpty
        ? (correctCount / correctAnswers.length * 100)
        : 0.0;

    // 소수점 첫째 자리까지 반올림 (66.666... → 66.7)
    final percentage = double.parse((rawPercentage).toStringAsFixed(1));

    return QuizScore(
      correctAnswers: correctCount,
      totalQuestions: correctAnswers.length,
      percentage: percentage,
    );
  }

  /// 단어 목록에서 랜덤으로 지정된 수만큼 단어를 선택합니다
  ///
  /// [words] 전체 단어 목록
  /// [count] 선택할 단어 수
  ///
  /// 반환값: 랜덤으로 선택된 단어 목록 (중복 없음)
  List<Word> _selectRandomWords(List<Word> words, int count) {
    final shuffled = List<Word>.from(words)..shuffle(_random);
    return shuffled.take(count).toList();
  }

  /// 단어로부터 퀴즈 문제를 생성합니다
  ///
  /// [word] 퀴즈 문제로 사용할 단어
  /// [allWords] 전체 단어 목록 (보기 생성용)
  ///
  /// 반환값: 생성된 퀴즈 문제
  QuizQuestion _createQuizQuestion(Word word, List<Word> allWords) {
    // 정답과 3개의 오답 보기 생성
    final otherWords = allWords.where((w) => w.id != word.id).toList();
    final distractorCount = otherWords.length >= 3 ? 3 : otherWords.length;
    final distractors = _selectRandomWords(otherWords, distractorCount);

    final options = <String>[word.english, ...distractors.map((w) => w.english)];

    // 4개 보기가 안될 경우, 남은 보기를 채우기 위해 중복을 허용하되 무한 루프 방지
    while (options.length < 4 && options.length < allWords.length) {
      final randomWord = allWords[_random.nextInt(allWords.length)];
      if (!options.contains(randomWord.english)) {
        options.add(randomWord.english);
      }
    }

    // 그래도 4개가 안되면, 기본 보기 추가
    while (options.length < 4) {
      if (!options.contains('None')) {
        options.add('None');
      } else if (!options.contains('Unknown')) {
        options.add('Unknown');
      } else {
        options.add('Option ${options.length + 1}');
      }
    }

    options.shuffle(_random);

    return QuizQuestion(
      word: word,
      question: '다음 영어 단어의 뜻은 무엇일까요?\n\n"${word.english}"',
      options: options,
      correctAnswer: word.english,
    );
  }
}

/// 퀴즈를 나타내는 데이터 클래스
class Quiz {
  final List<QuizQuestion> questions;
  final DateTime createdAt;

  Quiz({
    required this.questions,
    required this.createdAt,
  });
}

/// 퀴즈 문제를 나타내는 데이터 클래스
class QuizQuestion {
  final Word word;
  final String question;
  final List<String> options;
  final String correctAnswer;

  QuizQuestion({
    required this.word,
    required this.question,
    required this.options,
    required this.correctAnswer,
  });
}

/// 퀴즈 점수를 나타내는 데이터 클래스
class QuizScore {
  final int correctAnswers;
  final int totalQuestions;
  final double percentage;

  QuizScore({
    required this.correctAnswers,
    required this.totalQuestions,
    required this.percentage,
  });
}