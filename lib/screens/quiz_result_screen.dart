import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:daily_english_100/providers/quiz_provider.dart';
import 'package:daily_english_100/models/quiz_result.dart';
import 'package:daily_english_100/screens/quiz_setting_screen.dart';

/// 퀴즈 결과 화면
///
/// 퀴즈 완료 후 성적과 통계를 보여주는 화면입니다:
/// - 점수와 정답률 표시
/// - 성능 레벨 (Perfect/Good/Average/Poor)
/// - 소요 시간과 상세 통계
/// - 다시 퀴즈, 홈으로 버튼
class QuizResultScreen extends StatelessWidget {
  const QuizResultScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<QuizProvider>(
      builder: (context, quizProvider, child) {
        final result = quizProvider.result;

        if (result == null) {
          return Scaffold(
            appBar: AppBar(
              title: const Text('퀴즈 결과'),
            ),
            body: const Center(
              child: Text('결과가 없습니다'),
            ),
          );
        }

        return Scaffold(
          appBar: AppBar(
            title: const Text(
              '퀴즈 결과',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            backgroundColor: _getPerformanceLevelColor(result.performanceLevel),
            elevation: 0,
            automaticallyImplyLeading: false,
          ),
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 8), // 상단 공백 16 → 8로 감소
                  _buildScoreCard(context, result),
                  const SizedBox(height: 16), // 점수카드-평가 간격 32 → 16로 감소
                  _buildPerformanceLevel(context, result),
                  const SizedBox(height: 16), // 평가-상세통계 간격 32 → 16로 감소
                  _buildDetailedStats(result),
                  const SizedBox(height: 24), // 상세통계-버튼 간격 32 → 24로 감소
                  _buildActionButtons(context),
                  const SizedBox(height: 8), // 하단 여백 16 → 8로 감소
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  /// 점수 카드 위젯
  Widget _buildScoreCard(BuildContext context, QuizResult result) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withValues(alpha: 0.1),
            spreadRadius: 0,
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Text(
            '${result.accuracy.round()}점',
            style: const TextStyle(
              fontSize: 48,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '정답률: ${result.getAccuracyRate().toStringAsFixed(1)}%',
            style: TextStyle(
              fontSize: 18,
              color: Colors.grey.shade600,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.timer_outlined,
                color: Colors.grey.shade600,
                size: 20,
              ),
              const SizedBox(width: 8),
              Text(
                result.getTimeSpentFormatted(),
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.grey.shade600,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// 성능 레벨 표시 위젯
  Widget _buildPerformanceLevel(BuildContext context, QuizResult result) {
    final performanceLevel = result.performanceLevel;
    final levelData = _getPerformanceLevelData(performanceLevel);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: levelData['color'].withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: levelData['color']),
      ),
      child: Column(
        children: [
          Icon(
            levelData['icon'],
            color: levelData['color'],
            size: 48,
          ),
          const SizedBox(height: 12),
          Text(
            levelData['label'],
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: levelData['color'],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            levelData['message'],
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey.shade700,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  /// 상세 통계 정보 위젯
  Widget _buildDetailedStats(QuizResult result) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '상세 통계',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '전체 문제: ${result.questions.length}',
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.grey.shade700,
                ),
              ),
              Text(
                '정답: ${result.getCorrectAnswerCount()}',
                style: const TextStyle(
                  fontSize: 16,
                  color: Colors.green,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '카테고리: ${result.category}',
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.grey.shade700,
                ),
              ),
              Text(
                '오답: ${result.getIncorrectAnswerCount()}',
                style: const TextStyle(
                  fontSize: 16,
                  color: Colors.red,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// 액션 버튼 위젯
  Widget _buildActionButtons(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          width: double.infinity,
          height: 56,
          child: ElevatedButton(
            onPressed: () {
              // TODO: 다시 퀴즈 기능 구현
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Theme.of(context).primaryColor,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              elevation: 2,
            ),
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.refresh_rounded, size: 20),
                SizedBox(width: 8),
                Text(
                  '다시 퀴즈',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        SizedBox(
          width: double.infinity,
          height: 56,
          child: OutlinedButton(
            onPressed: () {
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(
                  builder: (context) => const QuizSettingScreen(),
                ),
                (Route<dynamic> route) => false,
              );
            },
            style: OutlinedButton.styleFrom(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              side: BorderSide(
                color: Theme.of(context).primaryColor,
                width: 2,
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.home_outlined,
                  size: 20,
                  color: Theme.of(context).primaryColor,
                ),
                const SizedBox(width: 8),
                Text(
                  '홈으로',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).primaryColor,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  /// 성능 레벨에 따른 색상 반환
  Color _getPerformanceLevelColor(QuizPerformanceLevel level) {
    switch (level) {
      case QuizPerformanceLevel.perfect:
        return Colors.green.shade100;
      case QuizPerformanceLevel.good:
        return Colors.blue.shade100;
      case QuizPerformanceLevel.average:
        return Colors.orange.shade100;
      case QuizPerformanceLevel.poor:
        return Colors.red.shade100;
    }
  }

  /// 성능 레벨 데이터 반환
  Map<String, dynamic> _getPerformanceLevelData(QuizPerformanceLevel level) {
    switch (level) {
      case QuizPerformanceLevel.perfect:
        return {
          'label': 'Perfect',
          'message': '완벽합니다! 모든 문제를 맞혔습니다.',
          'icon': Icons.emoji_events,
          'color': Colors.green,
        };
      case QuizPerformanceLevel.good:
        return {
          'label': 'Good',
          'message': '잘했습니다! 높은 점수를 얻었습니다.',
          'icon': Icons.thumb_up,
          'color': Colors.blue,
        };
      case QuizPerformanceLevel.average:
        return {
          'label': 'Average',
          'message': '괜찮습니다. 더 연습해봅시다.',
          'icon': Icons.sentiment_neutral,
          'color': Colors.orange,
        };
      case QuizPerformanceLevel.poor:
        return {
          'label': 'Poor',
          'message': '더 노력해봅시다. 포기하지 마세요!',
          'icon': Icons.sentiment_dissatisfied,
          'color': Colors.red,
        };
    }
  }
}