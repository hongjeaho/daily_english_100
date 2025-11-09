import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import 'package:daily_english_100/providers/word_provider.dart';
import 'package:daily_english_100/providers/flashcard_provider.dart';
import 'package:daily_english_100/providers/flashcard_settings_provider.dart';
import 'package:daily_english_100/providers/tab_provider.dart';
import 'package:daily_english_100/providers/quiz_provider.dart';
import 'package:daily_english_100/repositories/word_repository.dart';
import 'package:daily_english_100/services/progress_service.dart';
import 'package:daily_english_100/services/search_service.dart';
import 'package:daily_english_100/services/category_service.dart';
import 'package:daily_english_100/services/favorite_service.dart';
import 'package:daily_english_100/services/flashcard_service.dart';
import 'package:daily_english_100/services/flashcard_settings_service.dart';
import 'package:daily_english_100/services/quiz_service.dart';
import 'package:daily_english_100/services/quiz_database_service.dart';
import 'package:daily_english_100/services/quiz_history_service.dart';
import 'package:daily_english_100/services/statistics_service.dart';
import 'package:daily_english_100/widgets/main_navigation.dart';
import 'package:daily_english_100/app_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final SharedPreferences prefs = await SharedPreferences.getInstance();

  // QuizDatabaseService 초기화
  final quizDatabaseService = QuizDatabaseService();
  final dbPath = join(await getDatabasesPath(), 'daily_english_quiz.db');
  await quizDatabaseService.init(dbPath);

  runApp(DailyEnglishApp(prefs: prefs, quizDatabaseService: quizDatabaseService));
}

class DailyEnglishApp extends StatelessWidget {
  final SharedPreferences prefs;
  final QuizDatabaseService quizDatabaseService;

  const DailyEnglishApp({
    super.key,
    required this.prefs,
    required this.quizDatabaseService
  });

  @override
  Widget build(BuildContext context) {
    final repository = WordRepository();

    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (context) => WordProvider(
            repository: repository,
            progressService: ProgressService(prefs),
            searchService: SearchService(repository: repository),
            categoryService: CategoryService(repository, ProgressService(prefs)),
            favoriteService: FavoriteService(prefs: prefs),
          ),
        ),
        ChangeNotifierProvider(
          create: (context) => FlashcardProvider(
            flashcardService: FlashcardService(
              repository: repository,
              progressService: ProgressService(prefs),
            ),
          ),
        ),
        ChangeNotifierProvider(
          create: (context) => FlashcardSettingsProvider(
            FlashcardSettingsService(prefs),
          ),
        ),
        ChangeNotifierProvider(
          create: (context) => TabProvider(),
        ),
        ChangeNotifierProvider(
          create: (context) => QuizProvider(
            quizService: QuizService(wordRepository: repository),
            databaseService: quizDatabaseService,
          ),
        ),
        Provider(
          create: (context) => QuizHistoryService(quizDatabaseService),
        ),
        Provider(
          create: (context) => StatisticsService(
            progressService: ProgressService(prefs),
            quizHistoryService: context.read<QuizHistoryService>(),
          ),
        ),
      ],
      child: MaterialApp(
        title: 'Daily English 100',
        theme: AppTheme.lightTheme,
        home: const MainNavigation(),
        debugShowCheckedModeBanner: false,
        // 테마 레벨 애니메이션 설정
        themeAnimationDuration: const Duration(milliseconds: 300),
      ),
    );
  }
}
