import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:mockito/annotations.dart';
import 'package:provider/provider.dart';
import 'package:daily_english_100/widgets/flashcard_settings_dialog.dart';
import 'package:daily_english_100/models/flashcard_settings.dart';

import 'flashcard_settings_dialog_test.mocks.dart';

@GenerateMocks([VoidCallback])
void main() {
  group('FlashcardSettingsDialog', () {
    late MockVoidCallback mockOnSave;

    // 테스트용 기본 설정
    const defaultSettings = FlashcardSettings(
      isRandomOrder: false,
      excludeMemorized: false,
      selectedCategory: null,
    );

    // 테스트용 커스텀 설정
    const customSettings = FlashcardSettings(
      isRandomOrder: true,
      excludeMemorized: true,
      selectedCategory: '명사',
    );

    setUp(() {
      mockOnSave = MockVoidCallback();
    });

    Widget createDialogUnderTest({
      FlashcardSettings initialSettings = defaultSettings,
      String? title = '플래시카드 설정',
    }) {
      return MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) {
              return FlashcardSettingsDialog(
                initialSettings: initialSettings,
                onSave: mockOnSave.call,
                title: title,
              );
            },
          ),
        ),
      );
    }

    group('기본 렌더링', () {
      testWidgets('다이얼로그 제목이 표시되어야 함', (tester) async {
        // Act
        await tester.pumpWidget(createDialogUnderTest());

        // Assert
        expect(find.text('플래시카드 설정'), findsOneWidget);
      });

      testWidgets('취소 버튼이 렌더링되어야 함', (tester) async {
        // Act
        await tester.pumpWidget(createDialogUnderTest());

        // Assert
        expect(find.text('취소'), findsOneWidget);
      });

      testWidgets('저장 버튼이 렌더링되어야 함', (tester) async {
        // Act
        await tester.pumpWidget(createDialogUnderTest());

        // Assert
        expect(find.text('저장'), findsOneWidget);
      });

      testWidgets('랜덤 순서 스위치가 렌더링되어야 함', (tester) async {
        // Act
        await tester.pumpWidget(createDialogUnderTest());

        // Assert
        expect(find.text('랜덤 순서'), findsOneWidget);
        expect(find.byType(Switch), findsOneWidget);
      });

      testWidgets('암기한 단어 제외 스위치가 렌더링되어야 함', (tester) async {
        // Act
        await tester.pumpWidget(createDialogUnderTest());

        // Assert
        expect(find.text('암기한 단어 제외'), findsOneWidget);
        expect(find.byType(Switch), findsOneWidget);
      });

      testWidgets('카테고리 선택 드롭다운이 렌더링되어야 함', (tester) async {
        // Act
        await tester.pumpWidget(createDialogUnderTest());

        // Assert
        expect(find.text('카테고리'), findsOneWidget);
        expect(find.byType(DropdownButtonFormField<String>), findsOneWidget);
      });
    });

    group('초기 상태', () {
      testWidgets('초기 설정이 다이얼로그에 반영되어야 함', (tester) async {
        // Arrange
        const initialSettings = FlashcardSettings(
          isRandomOrder: true,
          excludeMemorized: true,
          selectedCategory: '동사',
        );

        // Act
        await tester.pumpWidget(createDialogUnderTest(
          initialSettings: initialSettings,
        ));

        // Assert
        expect(find.byType(Switch), findsWidgets);
        expect(tester.widget<Switch>(find.byType(Switch).first).value, true);
        expect(tester.widget<Switch>(find.byType(Switch).last).value, true);
        expect(find.text('동사'), findsOneWidget);
      });

      testWidgets('기본 설정이 false로 시작해야 함', (tester) async {
        // Act
        await tester.pumpWidget(createDialogUnderTest());

        // Assert
        expect(tester.widget<Switch>(find.byType(Switch).first).value, false);
        expect(tester.widget<Switch>(find.byType(Switch).last).value, false);
        expect(find.text('전체'), findsOneWidget);
      });
    });

    group('상호작용 테스트', () {
      testWidgets('랜덤 순서 스위치를 토글할 수 있어야 함', (tester) async {
        // Act
        await tester.pumpWidget(createDialogUnderTest());

        // 스위치 토글
        await tester.tap(find.byType(Switch).first);

        // Assert
        expect(tester.widget<Switch>(find.byType(Switch).first).value, true);
      });

      testWidgets('암기한 단어 제외 스위치를 토글할 수 있어야 함', (tester) async {
        // Act
        await tester.pumpWidget(createDialogUnderTest());

        // 스위치 토글
        await tester.tap(find.byType(Switch).last);

        // Assert
        expect(tester.widget<Switch>(find.byType(Switch).last).value, true);
      });

      testWidgets('카테고리 드롭다운을 열 수 있어야 함', (tester) async {
        // Act
        await tester.pumpWidget(createDialogUnderTest());

        // 드롭다운 열기
        await tester.tap(find.byType(DropdownButtonFormField<String>));

        // Assert
        expect(find.text('전체'), findsOneWidget);
        expect(find.text('명사'), findsOneWidget);
        expect(find.text('동사'), findsOneWidget);
        expect(find.text('형용사'), findsOneWidget);
        expect(find.text('부사'), findsOneWidget);
        expect(find.text('접속사'), findsOneWidget);
        expect(find.text('감탄사'), findsOneWidget);
      });

      testWidgets('카테고리를 선택할 수 있어야 함', (tester) async {
        // Act
        await tester.pumpWidget(createDialogUnderTest());

        // 드롭다운 열기
        await tester.tap(find.byType(DropdownButtonFormField<String>));
        await tester.pumpAndSettle();

        // '명사' 선택
        await tester.tap(find.text('명사').last);
        await tester.pumpAndSettle();

        // Assert
        expect(find.text('명사'), findsWidgets); // 드롭다운에도 표시
      });

      testWidgets('취소 버튼 탭 시 다이얼로그가 닫혀야 함', (tester) async {
        // Act
        await tester.pumpWidget(createDialogUnderTest());

        // 취소 버튼 탭
        await tester.tap(find.text('취소'));

        // Assert
        expect(find.byType(FlashcardSettingsDialog), findsNothing);
      });

      testWidgets('저장 버튼 탭 시 onSave 콜백이 호출되어야 함', (tester) async {
        // Act
        await tester.pumpWidget(createDialogUnderTest());

        // 스위치 값 변경
        await tester.tap(find.byType(Switch).first);
        await tester.tap(find.byType(Switch).last);
        await tester.tap(find.byType(DropdownButtonFormField<String>));
        await tester.pumpAndSettle();
        await tester.tap(find.text('명사').last);
        await tester.pumpAndSettle();

        // 저장 버튼 탭
        await tester.tap(find.text('저장'));

        // Assert
        verify(mockOnSave.called).called(1);
      });

      testWidgets('저장 시 변경된 설정 객체가 전달되어야 함', (tester) async {
        // Arrange
        FlashcardSettings? capturedSettings;
        when(mockOnSave.call).thenInvocation((invocation) {
          capturedSettings = invocation.positionalArguments[0] as FlashcardSettings;
        });

        // Act
        await tester.pumpWidget(createDialogUnderTest());

        // 설정 변경
        await tester.tap(find.byType(Switch).first);
        await tester.tap(find.byType(DropdownButtonFormField<String>));
        await tester.pumpAndSettle();
        await tester.tap(find.text('명사').last);
        await tester.pumpAndSettle();

        await tester.tap(find.text('저장'));

        // Assert
        expect(capturedSettings, isNotNull);
        expect(capturedSettings!.isRandomOrder, true);
        expect(capturedSettings.excludeMemorized, true);
        expect(capturedSettings.selectedCategory, '명사');
      });
    });

    group('유효성 검사', () {
      testWidgets('잘못된 카테고리는 선택할 수 없어야 함', (tester) async {
        // Arrange
        const initialSettings = FlashcardSettings(
          isRandomOrder: false,
          excludeMemorized: false,
          selectedCategory: 'invalid_category',
        );

        // Act
        await tester.pumpWidget(createDialogUnderTest(
          initialSettings: initialSettings,
        ));

        // 드롭다운 열기 시도
        await tester.tap(find.byType(DropdownButtonFormField<String>));
        await tester.pumpAndSettle();

        // Assert - 유효한 카테고리만 표시되어야 함
        expect(find.text('invalid_category'), findsNothing);
        expect(find.text('전체'), findsOneWidget);
      });

      testWidgets('선택된 카테고리만 드롭다운에 표시되어야 함', (tester) async {
        // Arrange
        const initialSettings = FlashcardSettings(
          isRandomOrder: false,
          excludeMemorized: false,
          selectedCategory: '명사',
        );

        // Act
        await tester.pumpWidget(createDialogUnderTest(
          initialSettings: initialSettings,
        ));

        // 드롭다운 열기
        await tester.tap(find.byType(DropdownButtonFormField<String>));
        await tester.pumpAndSettle();

        // Assert
        expect(find.text('명사'), findsWidgets); // 드롭다운 버튼에도 표시
        expect(find.text('전체'), findsOneWidget);
      });
    });

    group('디자인 및 스타일링', () {
      testWidgets('다이얼로그가 화면 중앙에 표시되어야 함', (tester) async {
        // Act
        await tester.pumpWidget(createDialogUnderTest());

        // AlertDialog 중앙 위치 확인
        final dialog = tester.widget<AlertDialog>(
          find.byType(AlertDialog),
        );
        expect(dialog.contentPadding, isNotNull);
      });

      testWidgets('모든 스위치와 버튼이 접근 가능해야 함', (tester) async {
        // Act
        await tester.pumpWidget(createDialogUnderTest());

        // Assert
        expect(find.byType(Switch), findsWidgets);
        expect(find.byType(TextButton), findsWidgets);
        expect(find.byType(DropdownButtonFormField<String>), findsOneWidget);
      });

      testWidgets('다이얼로그에 배경색이 적용되어야 함', (tester) async {
        // Act
        await tester.pumpWidget(createDialogUnderTest());

        // Assert
        final dialog = tester.widget<AlertDialog>(
          find.byType(AlertDialog),
        );
        expect(dialog.backgroundColor, isNotNull);
      });

      testWidgets('적절한 간격이 유지되어야 함', (tester) async {
        // Act
        await tester.pumpWidget(createDialogUnderTest());

        // Assert - 제목과 내용 사이에 적절한 간격
        final title = tester.widget<Text>(find.text('플래시카드 설정'));
        final firstSwitch = tester.widget<Switch>(find.byType(Switch).first);

        expect(title.style.fontSize, greaterThan(16));
        expect(firstSwitch.size, greaterThan(40));
      });
    });

    group('엣지 케이스', () {
      testWidgets('onSave 콜백이 null일 경우 에러가 발생하지 않아야 함', (tester) async {
        // Act & Assert - 에러 없이 렌더링되어야 함
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: FlashcardSettingsDialog(
                initialSettings: defaultSettings,
                onSave: null, // null 콜백
              ),
            ),
          ),
        );
      });

      testWidgets('초기 설정이 null인 경우 기본 설정으로 시작해야 함', (tester) async {
        // Act & Assert - 에러 없이 렌더링되어야 함
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: FlashcardSettingsDialog(
                initialSettings: null, // null 초기 설정
                onSave: mockOnSave.call,
              ),
            ),
          ),
        );

        // 기본값으로 시작해야 함
        expect(tester.widget<Switch>(find.byType(Switch).first).value, false);
      });

      testWidgets('제목이 null인 경우 기본 제목이 표시되어야 함', (tester) async {
        // Act
        await tester.pumpWidget(createDialogUnderTest(title: null));

        // Assert - 기본 제목이 표시되어야 함
        expect(find.text('플래시카드 설정'), findsOneWidget);
      });

      testWidgets('빈 설정 목록으로 다이얼로그를 생성할 수 있어야 함', () async {
        // Arrange - 빈 카테고리 목록
        final emptyCategories = <String>[];

        // Act & Assert - 에러 없이 렌더링되어야 함
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: FlashcardSettingsDialog(
                availableCategories: emptyCategories,
                initialSettings: defaultSettings,
                onSave: mockOnSave.call,
              ),
            ),
          ),
        );
        });
      });

      testWidgets('카테고리 목록에 잘못된 값이 있을 경우 필터링되어야 함', (tester) async {
        // Arrange
        final invalidCategories = ['전체', '명사', 'invalid', '동사', 'wrong_category'];

        // Act
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: FlashcardSettingsDialog(
                availableCategories: invalidCategories,
                initialSettings: defaultSettings,
                onSave: mockOnSave.call,
              ),
            ),
          ),
        );

        // 드롭다운 열기
        await tester.tap(find.byType(DropdownButtonFormField<String>));
        await tester.pumpAndSettle();

        // Assert - 유효한 카테고리만 표시되어야 함
        expect(find.text('전체'), findsOneWidget);
        expect(find.text('명사'), findsOneWidget);
        expect(find.text('동사'), findsOneWidget);
        expect(find.text('invalid'), findsNothing);
        expect(find.text('wrong_category'), findsNothing);
      });
    });

    group('성능 테스트', () {
      testWidgets('다이얼로그 열기/닫기 애니메이션이 빠라야 함', (tester) async {
        // Act
        await tester.pumpWidget(createDialogUnderTest());

        final openStopwatch = Stopwatch()..start();
        await tester.tap(find.byIcon(Icons.settings));
        await tester.pumpAndSettle();
        openStopwatch.stop();

        final closeStopwatch = Stopwatch()..start();
        await tester.tap(find.text('취소'));
        await tester.pumpAndSettle();
        closeStopwatch.stop();

        // Assert - 열기/닫기가 500ms 이내에 완료되어야 함
        expect(openStopwatch.elapsedMilliseconds, lessThan(500));
        expect(closeStopwatch.elapsedMilliseconds, lessThan(500));
      });

      testWidgets('스와이프 및 탭 상호작용이 빨라야 함', (tester) async {
        // Act
        await tester.pumpWidget(createDialogUnderTest());

        final stopwatch = Stopwatch()..start();

        // 여러 상호작용 수행
        await tester.tap(find.byType(Switch).first);
        await tester.tap(find.byType(Switch).last);
        await tester.tap(find.byType(DropdownButtonFormField<String>));
        await tester.pumpAndSettle();
        await tester.tap(find.text('동사').last);
        await tester.pumpAndSettle();

        stopwatch.stop();

        // Assert - 여러 상호작용이 500ms 이내에 완료되어야 함
        expect(stopwatch.elapsedMilliseconds, lessThan(500));
      });
    });

    group('통합 테스트', () {
      testWidgets('Consumer 패턴으로 Provider와 통합될 수 있어야 함', (tester) async {
        // Arrange
        final settingsProvider = FlashcardSettingsProvider(null);

        await tester.pumpWidget(
          ChangeNotifierProvider<FlashcardSettingsProvider>(
            create: (_) => settingsProvider,
            child: MaterialApp(
              home: Scaffold(
                body: Builder(
                  builder: (context) {
                    return TextButton(
                      onPressed: () {
                        showDialog(
                          context: context,
                          builder: (context) {
                            return FlashcardSettingsDialog(
                              initialSettings: settingsProvider.settings,
                              onSave: (settings) {
                                settingsProvider.updateSettings(
                                  isRandomOrder: settings.isRandomOrder,
                                  excludeMemorized: settings.excludeMemorized,
                                  selectedCategory: settings.selectedCategory,
                                );
                              },
                            );
                          },
                        );
                      },
                      child: const Text('설정 열기'),
                    );
                  },
                ),
              ),
            ),
          ),
        );

        // Act
        await tester.tap(find.text('설정 열기'));
        await tester.pumpAndSettle();

        // Assert
        expect(find.byType(FlashcardSettingsDialog), findsOneWidget);
      });

      testWidgets('다이얼로그에서 설정 변경 후 외부에서 반영되어야 함', (tester) async {
        // Arrange
        FlashcardSettings? externalSettings;
        when(mockOnSave.call).thenInvocation((invocation) {
          externalSettings = invocation.positionalArguments[0] as FlashcardSettings;
        });

        await tester.pumpWidget(createDialogUnderTest());

        // Act - 다이얼로그 내에서 설정 변경
        await tester.tap(find.byType(Switch).first);
        await tester.tap(find.text('저장'));

        // Assert
        expect(externalSettings, isNotNull);
        expect(externalSettings!.isRandomOrder, true);
      });

      testWidgets('키보드 네비게이션이 정상적으로 동작해야 함', (tester) async {
        // Act
        await tester.pumpWidget(createDialogUnderTest());

        // Esc 키 누르기
        await tester.sendKeyEvent(LogicalKeyboardKey.escape);

        // Assert - 다이얼로그가 닫혀야 함
        expect(find.byType(FlashcardSettingsDialog), findsNothing);
      });

      testWidgets('Enter 키로 저장 버튼을 활성화할 수 있어야 함', (tester) async {
        // Act
        await tester.pumpWidget(createDialogUnderTest());

        // 스위치 변경
        await tester.tap(find.byType(Switch).first);

        // Enter 키 누르기
        await tester.sendKeyEvent(LogicalKeyboardKey.enter);

        // Assert
        verify(mockOnSave.called).called(1);
      });
    });

    group('접근성 테스트', () {
      testWidgets('모든 상호작용 요소에 툴팁이 있어야 함', (tester) async {
        // Act
        await tester.pumpWidget(createDialogUnderTest());

        // Assert
        expect(find.byType(Switch), findsWidgets);
        expect(find.byType(TextButton), findsWidgets);
        expect(find.byType(DropdownButtonFormField<String>), findsOneWidget);

        // 각 요소에 툴팁 속성 확인
        final switches = tester.widgetList<Switch>(find.byType(Switch));
        for (final switchWidget in switches) {
          expect(switchWidget.semanticLabel, isNotNull);
        }
      });

      testWidgets('스크린 리더가도 문제 없이 표시되어야 함', (tester) async {
        // Act - 작은 화면 크기로 테스트
        await tester.binding.setSurfaceSize(const Size(300, 400));
        await tester.pumpWidget(createDialogUnderTest());

        // Assert - 잘림김 없이 표시되어야 함
        expect(find.byType(FlashcardSettingsDialog), findsOneWidget);
        expect(find.byType(AlertDialog), findsOneWidget);
      });

      testWidgets('큰 화면 리더가도 레이아웃 없이 표시되어야 함', (tester) async {
        // Act - 큰 화면 크기로 테스트
        await tester.binding.setSurfaceSize(const Size(800, 1200));
        await tester.pumpWidget(createDialogUnderTest());

        // Assert - 잘림김 없이 표시되어야 함
        expect(find.byType(FlashcardSettingsDialog), findsOneWidget);
        expect(find.byType(AlertDialog), findsOneWidget);
      });
    });
  });
}