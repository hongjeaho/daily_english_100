import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:daily_english_100/providers/tab_provider.dart';

/// 하단 네비게이션 바 위젯
///
/// TabProvider와 연동하여 현재 선택된 탭을 표시하고
/// 탭 전환을 처리합니다.
class BottomNavigation extends StatelessWidget {
  const BottomNavigation({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<TabProvider>(
      builder: (context, tabProvider, child) {
        return BottomNavigationBar(
          currentIndex: tabProvider.currentIndex,
          onTap: (index) {
            tabProvider.updateTabIndex(index);
          },
          type: BottomNavigationBarType.fixed,
          selectedItemColor: Theme.of(context).primaryColor,
          unselectedItemColor: Colors.grey,
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.home),
              activeIcon: Icon(Icons.home),
              label: '홈',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.style),
              activeIcon: Icon(Icons.style),
              label: '플래시카드',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.quiz),
              activeIcon: Icon(Icons.quiz),
              label: '퀴즈',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.bar_chart),
              activeIcon: Icon(Icons.bar_chart),
              label: '통계',
            ),
          ],
        );
      },
    );
  }
}