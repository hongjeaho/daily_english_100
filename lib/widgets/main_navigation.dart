import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:daily_english_100/providers/tab_provider.dart';
import 'package:daily_english_100/screens/word_list_screen.dart';
import 'package:daily_english_100/screens/flashcard_screen.dart';
import 'package:daily_english_100/screens/quiz_setting_screen.dart';
import 'package:daily_english_100/screens/statistics_screen.dart';
import 'package:daily_english_100/widgets/bottom_navigation.dart';

/// 애플리케이션의 메인 네비게이션을 관리하는 위젯
///
/// 이 위젯은 TabProvider와 함께 작동하여
/// 하단 네비게이션 바와 화면 전환을 관리합니다.
class MainNavigation extends StatelessWidget {
  const MainNavigation({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Consumer<TabProvider>(
        builder: (context, tabProvider, child) {
          return IndexedStack(
            index: tabProvider.currentIndex,
            children: const [
              WordListScreen(),
              FlashcardScreen(),
              QuizSettingScreen(),
              StatisticsScreen(),
            ],
          );
        },
      ),
      bottomNavigationBar: const BottomNavigation(),
    );
  }
}