import 'package:mockito/annotations.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/services.dart';

// 아직 생성되지 않은 클래스들을 임시로 import 해서 컴파일 에러 방지
// 클래스들이 생성되면 아래 import들을 업데이트해야 합니다

// 향후 생성될 클래스들의 Mock 설정
// import '../lib/repositories/word_repository.dart';
// import '../lib/services/progress_service.dart';
// import '../lib/services/search_service.dart';
// import '../lib/services/category_service.dart';
// import '../lib/services/favorite_service.dart';
// import '../lib/services/flashcard_service.dart';
// import '../lib/services/quiz_service.dart';
// import '../lib/services/statistics_service.dart';

@GenerateMocks([
  // Flutter core mocks
  SharedPreferences,
  AssetBundle,

  // Repository layer mocks (주석 해제 필요)
  // WordRepository,

  // Service layer mocks (주석 해제 필요)
  // ProgressService,
  // SearchService,
  // CategoryService,
  // FavoriteService,
  // FlashcardService,
  // QuizService,
  // StatisticsService,
])
void main() {
  // 이 파일은 Mock 생성을 위한 파일로, 실제 실행되지 않습니다
  // build_runner가 이 파일을 읽어 Mock 클래스들을 생성합니다
}