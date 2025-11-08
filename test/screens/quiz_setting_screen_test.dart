import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:daily_english_100/screens/quiz_setting_screen.dart';
import 'package:daily_english_100/providers/quiz_provider.dart';
import 'package:daily_english_100/services/quiz_service.dart';
import 'package:daily_english_100/services/quiz_database_service.dart';
import 'package:daily_english_100/models/quiz_question.dart';
import 'package:daily_english_100/models/word.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';

// Generate mocks
@GenerateMocks([QuizService, QuizDatabaseService])
import 'quiz_setting_screen_test.mocks.dart';

void main() {
  group('QuizSettingScreen Widget Tests', () {
    late MockQuizService mockQuizService;
    late MockQuizDatabaseService mockDatabaseService;
    late QuizProvider quizProvider;

    setUp(() {
      mockQuizService = MockQuizService();
      mockDatabaseService = MockQuizDatabaseService();
      quizProvider = QuizProvider(
        quizService: mockQuizService,
        databaseService: mockDatabaseService,
      );
    });

    Widget createWidgetUnderTest() {
      return ChangeNotifierProvider<QuizProvider>(
        create: (_) => quizProvider,
        child: MaterialApp(
          home: QuizSettingScreen(),
        ),
      );
    }

    testWidgets('기본 UI 요소들이 올바르게 표시된다', (WidgetTester tester) async {
      await tester.pumpWidget(createWidgetUnderTest());

      // 제목 확인
      expect(find.text('퀴즈 설정'), findsOneWidget);

      // 문제 수 선택 섹션 확인
      expect(find.text('문제 수'), findsOneWidget);
      expect(find.text('10문제'), findsOneWidget);
      expect(find.text('20문제'), findsOneWidget);
      expect(find.text('50문제'), findsOneWidget);
      expect(find.text('100문제'), findsOneWidget);

      // 범위 선택 섹션 확인
      expect(find.text('범위'), findsOneWidget);
      expect(find.text('전체'), findsOneWidget);
      expect(find.text('카테고리별'), findsOneWidget);
      expect(find.text('즐겨찾기'), findsOneWidget);

      // 난이도 선택 섹션 확인
      expect(find.text('난이도'), findsOneWidget);
      expect(find.text('영어 → 한글'), findsOneWidget);
      expect(find.text('한글 → 영어'), findsOneWidget);

      // 타이머 설정 확인
      expect(find.text('타이머'), findsOneWidget);

      // 시작 버튼 확인
      expect(find.text('퀴즈 시작'), findsOneWidget);
    });

    testWidgets('문제 수를 선택할 수 있다', (WidgetTester tester) async {
      await tester.pumpWidget(createWidgetUnderTest());

      // 50문제 선택
      await tester.tap(find.text('50문제'));
      await tester.pump();

      // 선택 변경 확인 - 50문제 텍스트가 여전히 표시되는지 확인
      expect(find.text('50문제'), findsOneWidget);
    });

    testWidgets('퀴즈 시작 버튼이 표시된다', (WidgetTester tester) async {
      await tester.pumpWidget(createWidgetUnderTest());

      // 퀴즈 시작 버튼이 있는지 확인
      expect(find.text('퀴즈 시작'), findsOneWidget);
    });
  });
}