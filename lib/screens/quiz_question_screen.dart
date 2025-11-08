import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:daily_english_100/providers/quiz_provider.dart';
import 'package:daily_english_100/models/quiz_question.dart';
import 'package:daily_english_100/screens/quiz_result_screen.dart';

/// 퀴즈 문제 화면
///
/// 사용자가 퀴즈 문제를 풀고 정답/오답 피드백을 받는 화면입니다.
/// - 상단: 문제 번호, 타이머
/// - 중앙: 문제 텍스트
/// - 하단: 4지선다형 선택지 버튼
/// - 피드백: 정답/오답 시각적 피드백
class QuizQuestionScreen extends StatefulWidget {
  const QuizQuestionScreen({super.key});

  @override
  State<QuizQuestionScreen> createState() => _QuizQuestionScreenState();
}

class _QuizQuestionScreenState extends State<QuizQuestionScreen> {
  int? _selectedAnswerIndex;
  bool _showFeedback = false;

  @override
  Widget build(BuildContext context) {
    return Consumer<QuizProvider>(
      builder: (context, quizProvider, child) {
        // 퀴즈가 준비되지 않았거나 문제가 없는 경우
        if (quizProvider.status != QuizStatus.inProgress ||
            quizProvider.currentQuestion == null) {
          return Scaffold(
            appBar: AppBar(
              title: const Text('퀴즈'),
              backgroundColor: Theme.of(context).colorScheme.inversePrimary,
            ),
            body: const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.quiz_outlined,
                    size: 64,
                    color: Colors.grey,
                  ),
                  SizedBox(height: 16),
                  Text(
                    '문제가 없습니다',
                    style: TextStyle(
                      fontSize: 18,
                      color: Colors.grey,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          );
        }

        final currentQuestion = quizProvider.currentQuestion!;
        final isLastQuestion = quizProvider.currentQuestionIndex >=
                              quizProvider.questions.length - 1;

        return Scaffold(
          appBar: AppBar(
            title: Text('문제 ${quizProvider.currentQuestionIndex + 1}/${quizProvider.questions.length}'),
            backgroundColor: Theme.of(context).colorScheme.inversePrimary,
            actions: [
              Padding(
                padding: const EdgeInsets.only(right: 16),
                child: Center(
                  child: Text(
                    quizProvider.formattedTime,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
          body: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // 문제 텍스트 영역
                Expanded(
                  flex: 2,
                  child: Card(
                    elevation: 4,
                    child: Padding(
                      padding: const EdgeInsets.all(20.0),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            currentQuestion.questionText,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              height: 1.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                // 선택지 버튼 영역
                Expanded(
                  flex: 3,
                  child: Column(
                    children: [
                      Expanded(
                        child: GridView.builder(
                          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            childAspectRatio: 2.5,
                            crossAxisSpacing: 12,
                            mainAxisSpacing: 12,
                          ),
                          itemCount: currentQuestion.options.length,
                          itemBuilder: (context, index) {
                            final isSelected = _selectedAnswerIndex == index;
                            final isCorrect = index == currentQuestion.correctAnswerIndex;
                            final showCorrectAnswer = _showFeedback && isCorrect;
                            final showWrongAnswer = _showFeedback && isSelected && !isCorrect;

                            Color backgroundColor = Theme.of(context).primaryColor;
                            Color textColor = Colors.white;
                            Widget? trailingIcon;

                            if (_showFeedback) {
                              if (isCorrect) {
                                backgroundColor = Colors.green;
                                trailingIcon = const Icon(Icons.check_circle, color: Colors.white);
                              } else if (isSelected) {
                                backgroundColor = Colors.red;
                                trailingIcon = const Icon(Icons.cancel, color: Colors.white);
                              } else {
                                backgroundColor = Colors.grey.shade300;
                                textColor = Colors.grey.shade600;
                              }
                            }

                            return ElevatedButton(
                              onPressed: _showFeedback ? null : () => _selectAnswer(index),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: backgroundColor,
                                foregroundColor: textColor,
                                elevation: 2,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  side: BorderSide(
                                    color: isSelected && !_showFeedback
                                        ? Theme.of(context).primaryColor.withOpacity(0.5)
                                        : Colors.transparent,
                                    width: 2,
                                  ),
                                ),
                              ),
                              child: Stack(
                                children: [
                                  Center(
                                    child: Text(
                                      currentQuestion.options[index],
                                      textAlign: TextAlign.center,
                                      style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                  if (trailingIcon != null)
                                    Positioned(
                                      top: 4,
                                      right: 4,
                                      child: trailingIcon,
                                    ),
                                ],
                              ),
                            );
                          },
                        ),
                      ),

                      const SizedBox(height: 16),

                      // 피드백 영역
                      if (_showFeedback) ...[
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: _selectedAnswerIndex == currentQuestion.correctAnswerIndex
                                ? Colors.green.shade50
                                : Colors.red.shade50,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: _selectedAnswerIndex == currentQuestion.correctAnswerIndex
                                  ? Colors.green
                                  : Colors.red,
                              width: 1,
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Icon(
                                    _selectedAnswerIndex == currentQuestion.correctAnswerIndex
                                        ? Icons.check_circle
                                        : Icons.cancel,
                                    color: _selectedAnswerIndex == currentQuestion.correctAnswerIndex
                                        ? Colors.green
                                        : Colors.red,
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    _selectedAnswerIndex == currentQuestion.correctAnswerIndex
                                        ? '정답입니다!'
                                        : '오답입니다!',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                      color: _selectedAnswerIndex == currentQuestion.correctAnswerIndex
                                          ? Colors.green
                                          : Colors.red,
                                    ),
                                  ),
                                ],
                              ),
                              if (_selectedAnswerIndex != currentQuestion.correctAnswerIndex) ...[
                                const SizedBox(height: 8),
                                Text(
                                  '정답: ${currentQuestion.options[currentQuestion.correctAnswerIndex]}',
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.red.shade700,
                                  ),
                                ),
                              ],
                              const SizedBox(height: 8),
                              Text(
                                currentQuestion.explanation,
                                style: const TextStyle(
                                  fontSize: 14,
                                  height: 1.4,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],

                      const SizedBox(height: 16),

                      // 다음 문제 버튼
                      if (_showFeedback)
                        SizedBox(
                          width: double.infinity,
                          height: 56,
                          child: ElevatedButton(
                            onPressed: () async {
                              if (isLastQuestion) {
                                // 마지막 문제인 경우 퀴즈 종료하고 결과 화면으로 이동
                                await quizProvider.endQuiz();
                                if (mounted) {
                                  Navigator.of(context).pushReplacement(
                                    MaterialPageRoute(
                                      builder: (context) => const QuizResultScreen(),
                                    ),
                                  );
                                }
                              } else {
                                // 다음 문제로 이동
                                _goToNextQuestion();
                              }
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Theme.of(context).primaryColor,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              elevation: 2,
                            ),
                            child: Text(
                              isLastQuestion ? '결과 보기' : '다음 문제',
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  /// 선택지를 선택하는 메서드
  void _selectAnswer(int answerIndex) {
    setState(() {
      _selectedAnswerIndex = answerIndex;
      _showFeedback = true;
    });

    // Provider에 정답 제출
    final quizProvider = context.read<QuizProvider>();
    quizProvider.answerQuestion(answerIndex);
  }

  /// 다음 문제로 이동하는 메서드
  void _goToNextQuestion() {
    setState(() {
      _selectedAnswerIndex = null;
      _showFeedback = false;
    });

    final quizProvider = context.read<QuizProvider>();
    quizProvider.nextQuestion();
  }
}