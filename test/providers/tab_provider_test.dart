import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:daily_english_100/providers/tab_provider.dart';

void main() {
  group('TabProvider', () {
    late TabProvider provider;

    setUp(() {
      provider = TabProvider();
    });

    group('초기화', () {
      test('provider 생성 시 초기 탭 인덱스는 0이어야 함', () {
        // Act & Assert
        expect(provider.currentIndex, 0);
      });

      test('탭 개수는 4개여야 함', () {
        // Act & Assert
        expect(provider.tabCount, 4);
      });
    });

    group('탭 전환', () {
      test('탭 인덱스를 변경할 수 있어야 함', () {
        // Act
        provider.updateTabIndex(1);

        // Assert
        expect(provider.currentIndex, 1);
      });

      test('유효한 범위의 탭 인덱스만 변경할 수 있어야 함', () {
        // Arrange
        final initialIndex = provider.currentIndex;

        // Act & Assert - 음수 인덱스는 거부되어야 함
        provider.updateTabIndex(-1);
        expect(provider.currentIndex, initialIndex);

        // Act & Assert - 탭 개수 이상의 인덱스는 거부되어야 함
        provider.updateTabIndex(4);
        expect(provider.currentIndex, initialIndex);
      });

      test('동일한 탭 인덱스로 변경해도 notifyListeners가 호출되어야 함', () async {
        // Arrange
        bool notified = false;
        provider.addListener(() {
          notified = true;
        });

        // Act
        provider.updateTabIndex(0);

        // Assert
        expect(notified, true);
      });
    });

    group('탭 정보 조회', () {
      test('현재 탭이 홈인지 확인할 수 있어야 함', () {
        // Arrange
        provider.updateTabIndex(0);

        // Act & Assert
        expect(provider.isHomeTab, true);
        expect(provider.isFlashcardTab, false);
        expect(provider.isQuizTab, false);
        expect(provider.isStatsTab, false);
      });

      test('현재 탭이 플래시카드인지 확인할 수 있어야 함', () {
        // Arrange
        provider.updateTabIndex(1);

        // Act & Assert
        expect(provider.isHomeTab, false);
        expect(provider.isFlashcardTab, true);
        expect(provider.isQuizTab, false);
        expect(provider.isStatsTab, false);
      });

      test('현재 탭이 퀴즈인지 확인할 수 있어야 함', () {
        // Arrange
        provider.updateTabIndex(2);

        // Act & Assert
        expect(provider.isHomeTab, false);
        expect(provider.isFlashcardTab, false);
        expect(provider.isQuizTab, true);
        expect(provider.isStatsTab, false);
      });

      test('현재 탭이 통계인지 확인할 수 있어야 함', () {
        // Arrange
        provider.updateTabIndex(3);

        // Act & Assert
        expect(provider.isHomeTab, false);
        expect(provider.isFlashcardTab, false);
        expect(provider.isQuizTab, false);
        expect(provider.isStatsTab, true);
      });
    });

    group('탭 네비게이션 유틸리티', () {
      test('홈 탭으로 이동할 수 있어야 함', () {
        // Arrange
        provider.updateTabIndex(2);

        // Act
        provider.goToHome();

        // Assert
        expect(provider.currentIndex, 0);
        expect(provider.isHomeTab, true);
      });

      test('플래시카드 탭으로 이동할 수 있어야 함', () {
        // Arrange
        provider.updateTabIndex(0);

        // Act
        provider.goToFlashcard();

        // Assert
        expect(provider.currentIndex, 1);
        expect(provider.isFlashcardTab, true);
      });

      test('퀴즈 탭으로 이동할 수 있어야 함', () {
        // Arrange
        provider.updateTabIndex(0);

        // Act
        provider.goToQuiz();

        // Assert
        expect(provider.currentIndex, 2);
        expect(provider.isQuizTab, true);
      });

      test('통계 탭으로 이동할 수 있어야 함', () {
        // Arrange
        provider.updateTabIndex(0);

        // Act
        provider.goToStats();

        // Assert
        expect(provider.currentIndex, 3);
        expect(provider.isStatsTab, true);
      });
    });

    group('상태 관리', () {
      test('updateTabIndex 호출 시 notifyListeners가 호출되어야 함', () async {
        // Arrange
        bool notified = false;
        provider.addListener(() {
          notified = true;
        });

        // Act
        provider.updateTabIndex(2);

        // Assert
        expect(notified, true);
      });

      test('모든 네비게이션 메서드가 notifyListeners를 호출해야 함', () async {
        // Arrange
        int notificationCount = 0;
        provider.addListener(() {
          notificationCount++;
        });

        // Act
        provider.goToHome();
        provider.goToFlashcard();
        provider.goToQuiz();
        provider.goToStats();

        // Assert
        expect(notificationCount, 4);
      });
    });

    group('UI 통합 테스트', () {
      testWidgets('Consumer<TabProvider>로 상태 변경을 감지할 수 있어야 함', (WidgetTester tester) async {
        // Arrange
        await tester.pumpWidget(
          ChangeNotifierProvider<TabProvider>(
            create: (_) => TabProvider(),
            child: Builder(
              builder: (context) {
                return MaterialApp(
                  home: Scaffold(
                    body: Consumer<TabProvider>(
                      builder: (context, tabProvider, child) {
                        return Text(
                          'Tab: ${tabProvider.currentIndex}',
                          key: Key('tab_text'),
                        );
                      },
                    ),
                    bottomNavigationBar: Consumer<TabProvider>(
                      builder: (context, tabProvider, child) {
                        return BottomNavigationBar(
                          currentIndex: tabProvider.currentIndex,
                          onTap: (index) => tabProvider.updateTabIndex(index),
                          items: const [
                            BottomNavigationBarItem(
                              icon: Icon(Icons.home),
                              label: '홈',
                            ),
                            BottomNavigationBarItem(
                              icon: Icon(Icons.style),
                              label: '플래시카드',
                            ),
                            BottomNavigationBarItem(
                              icon: Icon(Icons.quiz),
                              label: '퀴즈',
                            ),
                            BottomNavigationBarItem(
                              icon: Icon(Icons.bar_chart),
                              label: '통계',
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                );
              },
            ),
          ),
        );

        // 초기 상태 확인
        expect(find.text('Tab: 0'), findsOneWidget);

        // Act - 두 번째 탭 터치
        await tester.tap(find.text('플래시카드'));
        await tester.pump();

        // Assert
        expect(find.text('Tab: 1'), findsOneWidget);
      });

      testWidgets('TabProvider 상태 변경 시 여러 위젯이 동시에 업데이트되어야 함', (WidgetTester tester) async {
        // Arrange
        await tester.pumpWidget(
          ChangeNotifierProvider<TabProvider>(
            create: (_) => TabProvider(),
            child: Builder(
              builder: (context) {
                return MaterialApp(
                  home: Scaffold(
                    appBar: AppBar(
                      title: Consumer<TabProvider>(
                        builder: (context, tabProvider, child) {
                          return Text('Tab ${tabProvider.currentIndex}');
                        },
                      ),
                    ),
                    body: Consumer<TabProvider>(
                      builder: (context, tabProvider, child) {
                        return Column(
                          children: [
                            Text(
                              'Is Home: ${tabProvider.isHomeTab}',
                              key: Key('is_home'),
                            ),
                            Text(
                              'Is Flashcard: ${tabProvider.isFlashcardTab}',
                              key: Key('is_flashcard'),
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                );
              },
            ),
          ),
        );

        // 초기 상태 확인
        expect(find.text('Tab 0'), findsOneWidget);
        expect(find.text('Is Home: true'), findsOneWidget);
        expect(find.text('Is Flashcard: false'), findsOneWidget);

        // Act
        final tabProvider = Provider.of<TabProvider>(tester.element(find.byType(Scaffold)), listen: false);
        tabProvider.updateTabIndex(1);
        await tester.pump();

        // Assert
        expect(find.text('Tab 1'), findsOneWidget);
        expect(find.text('Is Home: false'), findsOneWidget);
        expect(find.text('Is Flashcard: true'), findsOneWidget);
      });
    });

    group('경계값 테스트', () {
      test('모든 유효한 탭 인덱스로 변경할 수 있어야 함', () {
        // Act & Assert
        for (int i = 0; i < 4; i++) {
          provider.updateTabIndex(i);
          expect(provider.currentIndex, i);
        }
      });

      test('경계값 테스트 - 첫 탭과 마지막 탭', () {
        // Act & Assert - 첫 탭
        provider.updateTabIndex(0);
        expect(provider.currentIndex, 0);
        expect(provider.isHomeTab, true);

        // Act & Assert - 마지막 탭
        provider.updateTabIndex(3);
        expect(provider.currentIndex, 3);
        expect(provider.isStatsTab, true);
      });

      test('잘못된 탭 인덱스는 무시되어야 함', () {
        // Arrange
        final initialIndex = provider.currentIndex;

        // Act & Assert
        provider.updateTabIndex(-100);
        expect(provider.currentIndex, initialIndex);

        provider.updateTabIndex(100);
        expect(provider.currentIndex, initialIndex);

        provider.updateTabIndex(-1);
        expect(provider.currentIndex, initialIndex);

        provider.updateTabIndex(4);
        expect(provider.currentIndex, initialIndex);
      });
    });

    group('성능 테스트', () {
      test('대량의 탭 변경도 성능에 영향이 없어야 함', () {
        // Arrange
        final stopwatch = Stopwatch()..start();

        // Act - 1000번의 탭 변경
        for (int i = 0; i < 1000; i++) {
          provider.updateTabIndex(i % 4);
        }

        stopwatch.stop();

        // Assert - 1000번 변경이 100ms 이내에 완료되어야 함
        expect(stopwatch.elapsedMilliseconds, lessThan(100));
      });

      test('대량의 리스너 등록도 성능에 영향이 없어야 함', () {
        // Arrange
        final stopwatch = Stopwatch()..start();

        // Act - 1000개의 리스너 등록
        for (int i = 0; i < 1000; i++) {
          provider.addListener(() {});
        }

        stopwatch.stop();

        // Assert - 1000개 리스너 등록이 50ms 이내에 완료되어야 함
        expect(stopwatch.elapsedMilliseconds, lessThan(50));
      });
    });
  });
}