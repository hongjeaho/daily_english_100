import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:daily_english_100/providers/quiz_provider.dart';
import 'package:daily_english_100/models/quiz_question.dart';
import 'package:daily_english_100/screens/quiz_question_screen.dart';

/// 퀴즈 설정 화면
///
/// 사용자가 퀴즈를 시작하기 전에 다양한 설정을 할 수 있는 화면입니다:
/// - 문제 수 선택 (10, 20, 50, 100)
/// - 범위 선택 (전체, 카테고리별, 즐겨찾기)
/// - 난이도 선택 (영→한, 한→영)
/// - 타이머 ON/OFF
class QuizSettingScreen extends StatefulWidget {
  const QuizSettingScreen({super.key});

  @override
  State<QuizSettingScreen> createState() => _QuizSettingScreenState();
}

class _QuizSettingScreenState extends State<QuizSettingScreen> {
  // 설정 값들
  int _selectedQuestionCount = 20;
  String _selectedCategory = 'all';
  QuizDifficulty _selectedDifficulty = QuizDifficulty.medium;
  bool _timerEnabled = true;

  // 문제 수 옵션
  static const List<int> _questionCountOptions = [10, 20, 50, 100];

  // 카테고리 옵션
  static const List<Map<String, String>> _categoryOptions = [
    {'value': 'all', 'label': '전체'},
    {'value': 'category', 'label': '카테고리별'},
    {'value': 'favorites', 'label': '즐겨찾기'},
  ];

  // 난이도 옵션
  static const List<Map<String, dynamic>> _difficultyOptions = [
    {'value': QuizDifficulty.easy, 'label': '영어 → 한글', 'description': '영어 단어를 보고 한글 뜻을 선택'},
    {'value': QuizDifficulty.medium, 'label': '한글 → 영어', 'description': '한글 뜻을 보고 영어 단어를 선택'},
    {'value': QuizDifficulty.hard, 'label': '랜덤', 'description': '영어/한글 문제가 무작위로 출제'},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          '퀴즈 설정',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 16),
            _buildSectionTitle('문제 수'),
            _buildQuestionCountSelector(),
            const SizedBox(height: 32),
            _buildSectionTitle('범위'),
            _buildCategorySelector(),
            const SizedBox(height: 32),
            _buildSectionTitle('난이도'),
            _buildDifficultySelector(),
            const SizedBox(height: 32),
            _buildTimerSettings(),
            const SizedBox(height: 48),
            _buildStartButton(),
          ],
        ),
      ),
    );
  }

  /// 섹션 제목 위젯
  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  /// 문제 수 선택기
  Widget _buildQuestionCountSelector() {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Column(
        children: _questionCountOptions.map((count) {
          final isSelected = _selectedQuestionCount == count;
          return InkWell(
            onTap: () => setState(() => _selectedQuestionCount = count),
            borderRadius: BorderRadius.circular(12),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                children: [
                  Icon(
                    isSelected ? Icons.radio_button_checked : Icons.radio_button_unchecked,
                    color: isSelected ? Theme.of(context).primaryColor : Colors.grey,
                  ),
                  const SizedBox(width: 12),
                  Text(
                    '$count문제',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                      color: isSelected ? Theme.of(context).primaryColor : null,
                    ),
                  ),
                  const Spacer(),
                  if (isSelected)
                    Icon(
                      Icons.check,
                      color: Theme.of(context).primaryColor,
                      size: 20,
                    ),
                ],
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  /// 카테고리 선택기
  Widget _buildCategorySelector() {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Column(
        children: _categoryOptions.map((category) {
          final isSelected = _selectedCategory == category['value'];
          return InkWell(
            onTap: () => setState(() => _selectedCategory = category['value']!),
            borderRadius: BorderRadius.circular(12),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                children: [
                  Icon(
                    isSelected ? Icons.radio_button_checked : Icons.radio_button_unchecked,
                    color: isSelected ? Theme.of(context).primaryColor : Colors.grey,
                  ),
                  const SizedBox(width: 12),
                  Text(
                    category['label']!,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                      color: isSelected ? Theme.of(context).primaryColor : null,
                    ),
                  ),
                  const Spacer(),
                  if (isSelected)
                    Icon(
                      Icons.check,
                      color: Theme.of(context).primaryColor,
                      size: 20,
                    ),
                ],
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  /// 난이도 선택기
  Widget _buildDifficultySelector() {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Column(
        children: _difficultyOptions.map((difficulty) {
          final isSelected = _selectedDifficulty == difficulty['value'];
          return InkWell(
            onTap: () => setState(() => _selectedDifficulty = difficulty['value']),
            borderRadius: BorderRadius.circular(12),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        isSelected ? Icons.radio_button_checked : Icons.radio_button_unchecked,
                        color: isSelected ? Theme.of(context).primaryColor : Colors.grey,
                      ),
                      const SizedBox(width: 12),
                      Text(
                        difficulty['label']!,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                          color: isSelected ? Theme.of(context).primaryColor : null,
                        ),
                      ),
                      const Spacer(),
                      if (isSelected)
                        Icon(
                          Icons.check,
                          color: Theme.of(context).primaryColor,
                          size: 20,
                        ),
                    ],
                  ),
                  if (isSelected)
                    Padding(
                      padding: const EdgeInsets.only(left: 36, top: 4),
                      child: Text(
                        difficulty['description']!,
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  /// 타이머 설정
  Widget _buildTimerSettings() {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Icon(
              Icons.timer_outlined,
              color: Theme.of(context).primaryColor,
            ),
            const SizedBox(width: 12),
            const Text(
              '타이머',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
            const Spacer(),
            Text(
              _timerEnabled ? '켜짐' : '꺼짐',
              style: TextStyle(
                color: _timerEnabled ? Colors.green : Colors.grey,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(width: 8),
            Switch(
              value: _timerEnabled,
              onChanged: (value) => setState(() => _timerEnabled = value),
              activeColor: Theme.of(context).primaryColor,
            ),
          ],
        ),
      ),
    );
  }

  /// 퀴즈 시작 버튼
  Widget _buildStartButton() {
    return Consumer<QuizProvider>(
      builder: (context, quizProvider, child) {
        return SizedBox(
          width: double.infinity,
          height: 56,
          child: ElevatedButton(
            onPressed: quizProvider.status == QuizStatus.ready
                ? _startQuiz
                : null, // 퀴즈 진행 중이면 비활성화
            style: ElevatedButton.styleFrom(
              backgroundColor: Theme.of(context).primaryColor,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              elevation: 2,
            ),
            child: quizProvider.status == QuizStatus.ready
                ? const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.play_arrow_rounded, size: 24),
                      SizedBox(width: 8),
                      Text(
                        '퀴즈 시작',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  )
                : const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                        ),
                      ),
                      SizedBox(width: 12),
                      Text(
                        '퀴즈 로딩 중...',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
          ),
        );
      },
    );
  }

  /// 퀴즈 시작 메서드
  Future<void> _startQuiz() async {
    try {
      final quizProvider = context.read<QuizProvider>();

      await quizProvider.startQuiz(
        questionCount: _selectedQuestionCount,
        category: _selectedCategory,
        difficulty: _selectedDifficulty,
      );

      if (mounted) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(
            builder: (context) => const QuizQuestionScreen(),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('퀴즈 시작 실패: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }
}