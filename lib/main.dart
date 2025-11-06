import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:daily_english_100/providers/word_provider.dart';
import 'package:daily_english_100/providers/flashcard_provider.dart';
import 'package:daily_english_100/providers/flashcard_settings_provider.dart';
import 'package:daily_english_100/providers/tab_provider.dart';
import 'package:daily_english_100/repositories/word_repository.dart';
import 'package:daily_english_100/services/progress_service.dart';
import 'package:daily_english_100/services/search_service.dart';
import 'package:daily_english_100/services/category_service.dart';
import 'package:daily_english_100/services/favorite_service.dart';
import 'package:daily_english_100/services/flashcard_service.dart';
import 'package:daily_english_100/services/flashcard_settings_service.dart';
import 'package:daily_english_100/widgets/main_navigation.dart';
import 'package:daily_english_100/app_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final SharedPreferences prefs = await SharedPreferences.getInstance();

  runApp(DailyEnglishApp(prefs: prefs));
}

class DailyEnglishApp extends StatelessWidget {
  final SharedPreferences prefs;

  const DailyEnglishApp({super.key, required this.prefs});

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
      ],
      child: MaterialApp(
        title: 'Daily English 100',
        theme: AppTheme.lightTheme,
        home: const MainNavigation(),
        debugShowCheckedModeBanner: false,
      ),
    );
  }
}
