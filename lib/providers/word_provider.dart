import 'package:flutter/foundation.dart';
import 'package:daily_english_100/models/word.dart';
import 'package:daily_english_100/repositories/word_repository.dart';
import 'package:daily_english_100/services/progress_service.dart';
import 'package:daily_english_100/services/search_service.dart';
import 'package:daily_english_100/services/category_service.dart';
import 'package:daily_english_100/services/favorite_service.dart';

/// 단어 목록과 상태를 관리하는 Provider 클래스
///
/// 비즈니스 로직 중심으로서 다음 기능들을 제공합니다:
/// - 단어 데이터 로딩 및 캐싱
/// - 암기 상태 관리 및 진도율 계산
/// - 검색 및 필터링 기능 조합
/// - UI 상태 변경 알림 (ChangeNotifier)
class WordProvider extends ChangeNotifier {
  final WordRepository repository;
  final ProgressService progressService;
  final SearchService searchService;
  final CategoryService categoryService;
  final FavoriteService favoriteService;

  // 상태 변수들
  List<Word> _words = [];
  List<Word> _filteredWords = [];
  bool _isLoading = false;
  String? _searchQuery;
  String? _selectedCategory;
  Set<String> _memorizedIds = {};
  Set<String> _favoriteWordIds = {};
  double _progressPercentage = 0.0;
  bool _disposed = false;

  // 즐겨찾기 목록 캐시 (성능 최적화)
  List<Word>? _cachedFavoriteWords;
  bool _favoriteWordsCacheDirty = true;

  WordProvider({
    required this.repository,
    required this.progressService,
    required this.searchService,
    required this.categoryService,
    required this.favoriteService,
  }) {
    // 생성 시 자동으로 데이터 로드
    _initializeData();
  }

  // Getters
  List<Word> get words => List.unmodifiable(_words);
  List<Word> get filteredWords => List.unmodifiable(_filteredWords);
  bool get isLoading => _isLoading;
  String? get searchQuery => _searchQuery;
  String? get selectedCategory => _selectedCategory;
  int get memorizedCount => _memorizedIds.length;
  double get progressPercentage => _progressPercentage;
  Set<String> get memorizedWords => Set.unmodifiable(_memorizedIds);
  Set<String> get favoriteWordIds => Set.unmodifiable(_favoriteWordIds);
  int get favoriteCount => _favoriteWordIds.length;

  /// 즐겨찾기한 단어 목록을 반환합니다.
  ///
  /// 성능 최적화를 위해 캐싱을 사용합니다. 즐겨찾기 상태가 변경될 때만
  /// 다시 계산합니다.
  List<Word> get favoriteWords {
    if (_favoriteWordsCacheDirty || _cachedFavoriteWords == null) {
      _cachedFavoriteWords = _words
          .where((word) => _favoriteWordIds.contains(word.id.toString()))
          .toList();
      _favoriteWordsCacheDirty = false;
    }
    return List.unmodifiable(_cachedFavoriteWords!);
  }

  /// Provider 초기화 시 데이터를 자동으로 로드합니다.
  ///
  /// 생성자에서 호출되며 비동기 작업을 안전하게 처리합니다.
  Future<void> _initializeData() async {
    try {
      await loadWords();
    } catch (e) {
      debugPrint('WordProvider initialization failed: $e');
      // 초기화 실패 시에도 Provider는 계속 동작해야 함
      // 나중에 수동으로 loadWords()를 호출할 수 있음
    }
  }

  /// 초기화가 완료될 때까지 기다립니다.
  ///
  /// 테스트에서 데이터 로드가 완료되었는지 확인할 때 사용합니다.
  Future<void> waitForInitialization() async {
    while (_words.isEmpty && !_disposed) {
      await Future.delayed(const Duration(milliseconds: 100));
    }
  }

  /// 단어 목록을 로드합니다.
  ///
  /// 데이터 로딩, 암기 상태 복원, 진도율 계산을 수행합니다.
  /// 이미 로드된 경우 중복 실행을 방지합니다 (캐싱).
  ///
  /// Throws:
  /// - [Exception] - Repository 또는 ProgressService 접근 오류 시
  Future<void> loadWords() async {
    if (_words.isNotEmpty) return; // 이미 로드된 경우 중복 실행 방지

    _setLoading(true);
    try {
      _words = await repository.loadWords();
      final memorizedList = await progressService.getMemorizedWordIds();
      _memorizedIds = memorizedList.toSet();
      await _loadFavoriteWords(); // 즐겨찾기 목록 로드
      _progressPercentage = await progressService.calculatePercentage(_words.length);
      await _applyCurrentFilters();
      _setLoading(false);
    } on Exception catch (e) {
      _setLoading(false);
      debugPrint('Error loading words: $e');
      rethrow;
    } catch (e) {
      _setLoading(false);
      debugPrint('Unexpected error loading words: $e');
      rethrow;
    }
  }

  /// 단어의 암기 상태를 토글합니다.
  ///
  /// [wordId] 암기 상태를 토글할 단어의 ID
  ///
  /// 빈 문자열이거나 null인 경우 아무 동작도 수행하지 않습니다.
  /// 암기 상태 변경 후 진도율을 다시 계산하고 리스너에게 알립니다.
  Future<void> toggleMemorized(String wordId) async {
    if (wordId.trim().isEmpty) return;
    if (_disposed) return; // disposed 상태에서는 동작하지 않음

    try {
      if (_memorizedIds.contains(wordId)) {
        await progressService.unmarkAsMemorized(wordId);
        _memorizedIds.remove(wordId);
      } else {
        await progressService.markAsMemorized(wordId);
        _memorizedIds.add(wordId);
      }
      _progressPercentage = await progressService.calculatePercentage(_words.length);
      if (!_disposed) {
        notifyListeners();
      }
    } catch (e) {
      // ProgressService 오류 발생 시에도 UI consistency 유지
      debugPrint('Error toggling memorized status for word $wordId: $e');
      rethrow;
    }
  }

  /// 단어를 검색합니다.
  ///
  /// [query] 검색어 (영어 또는 한글)
  ///
  /// 검색어를 설정하고 필터를 재적용합니다.
  /// 빈 검색어인 경우 전체 목록을 표시합니다.
  Future<void> searchWords(String query) async {
    if (_disposed) return; // disposed 상태에서는 동작하지 않음

    _searchQuery = query;
    await _applyCurrentFilters();
  }

  /// 품사별로 단어를 필터링합니다.
  ///
  /// [partOfSpeech] 필터링할 품사 (예: 'noun', 'verb', 'adjective')
  /// null인 경우 모든 품사를 표시합니다.
  ///
  /// 품사 필터를 설정하고 필터를 재적용합니다.
  void filterByPartOfSpeech(String? partOfSpeech) {
    if (_disposed) return; // disposed 상태에서는 동작하지 않음
    if (_selectedCategory == partOfSpeech) return; // 동일한 값이면 무시
    _selectedCategory = partOfSpeech;
    _applyCurrentFilters();
  }

  /// 현재 필터 조건을 적용합니다.
  ///
  /// 검색어와 카테고리 필터를 조합하여 필터링된 결과를 계산합니다.
  /// 카테고리 필터링 시 CategoryService를 활용합니다.
  /// 결과가 변경된 경우에만 리스너에게 알립니다.
  Future<void> _applyCurrentFilters() async {
    if (_disposed) return; // disposed 상태에서는 동작하지 않음

    List<Word> result;

    // 검색 필터링
    if (_searchQuery != null && _searchQuery!.trim().isNotEmpty) {
      result = await searchService.searchWords(_searchQuery!);
    } else {
      result = List.from(_words);
    }

    // 카테고리 필터링 (CategoryService와 연동)
    if (_selectedCategory != null && _selectedCategory!.isNotEmpty) {
      try {
        // CategoryService를 통한 카테고리 필터링
        final categoryWords = await categoryService.filterByCategory(_selectedCategory!);

        // 검색 결과와 카테고리 결과의 교집합
        final categoryIds = categoryWords.map((word) => word.id).toSet();
        result = result.where((word) => categoryIds.contains(word.id)).toList();
      } catch (e) {
        debugPrint('Error applying category filter: $e');
        // CategoryService 오류 시 빈 리스트 반환
        result = <Word>[];
      }
    }

    // 변경된 경우에만 업데이트 (불필요한 리렌더링 방지)
    if (!_listsEqual(_filteredWords, result)) {
      _filteredWords = result;
      notifyListeners();
    }
  }

  /// 두 단어 리스트가 동등한지 확인합니다 (순서 무시).
  bool _listsEqual(List<Word> a, List<Word> b) {
    if (a.length != b.length) return false;
    for (int i = 0; i < a.length; i++) {
      if (a[i].id != b[i].id) return false;
    }
    return true;
  }

  void _setLoading(bool loading) {
    if (_disposed) return; // disposed 상태에서는 동작하지 않음

    _isLoading = loading;
    if (!loading) {
      notifyListeners();
    }
  }

  /// 카테고리를 설정하고 필터링을 적용합니다.
  ///
  /// [category] 설정할 카테고리 이름
  ///
  /// CategoryService와 연동하여 카테고리별 필터링을 수행합니다.
  /// 빈 문자열이나 null인 경우 카테고리 필터를 해제합니다.
  /// 동일한 카테고리 재선택 시 CategoryService 호출을 방지하여 성능 최적화합니다.
  ///
  /// 예시:
  /// ```dart
  /// await provider.setCategory('일상생활');
  /// print(provider.selectedCategory); // '일상생활'
  /// ```
  Future<void> setCategory(String? category) async {
    if (_disposed) return; // disposed 상태에서는 동작하지 않음

    // 카테고리가 실제로 변경된 경우에만 처리
    final newCategory = (category?.trim().isEmpty ?? true) ? null : category;
    if (_selectedCategory == newCategory) return; // 동일한 카테고리면 무시

    _selectedCategory = newCategory;
    await _applyCurrentFilters();
  }

  /// 사용 가능한 카테고리 목록을 반환합니다.
  ///
  /// CategoryService.getCategories()를 통해 6개 학습 카테고리를 반환합니다.
  ///
  /// 반환값: 카테고리 이름 리스트
  Future<List<String>> getAvailableCategories() async {
    if (_disposed) return <String>[];

    try {
      return await categoryService.getCategories();
    } catch (e) {
      debugPrint('Error getting available categories: $e');
      return <String>[];
    }
  }

  /// 지정된 카테고리의 학습 진도율을 계산합니다.
  ///
  /// [category] 진도율을 계산할 카테고리 이름
  ///
  /// 반환값: 카테고리별 학습 진도율 (0.0 ~ 100.0)
  ///
  /// CategoryService.getCategoryProgress()를 통해 진도율을 계산합니다.
  Future<double> getCategoryProgress(String category) async {
    if (_disposed) return 0.0;
    if (category.trim().isEmpty) return 0.0;

    try {
      return await categoryService.getCategoryProgress(category);
    } catch (e) {
      debugPrint('Error calculating category progress for $category: $e');
      return 0.0;
    }
  }

  /// 카테고리가 유효한지 확인합니다.
  ///
  /// [category] 확인할 카테고리 이름
  ///
  /// 반환값: 유효한 카테고리면 true, 아니면 false
  bool isValidCategory(String category) {
    if (_disposed) return false;
    return categoryService.isValidCategory(category);
  }

  /// 단어를 즐겨찾기에 추가하거나 제거합니다.
  ///
  /// [wordId] 즐겨찾기에 추가하거나 제거할 단어의 ID
  ///
  /// 반환값: 즐겨찾기에 추가되면 true, 제거되면 false
  ///
  /// FavoriteService.toggleFavorite()를 통해 즐겨찾기 상태를 변경하고,
  /// 내부 캐시를 업데이트한 후 UI에 알립니다.
  Future<bool> toggleFavorite(String wordId) async {
    if (_disposed) return false;
    if (wordId.trim().isEmpty) return false;

    try {
      final isAdded = await favoriteService.toggleFavorite(wordId);

      if (isAdded) {
        _favoriteWordIds.add(wordId);
      } else {
        _favoriteWordIds.remove(wordId);
      }

      // 캐시 무효화 (성능 최적화)
      _favoriteWordsCacheDirty = true;

      notifyListeners();
      return isAdded;
    } catch (e) {
      debugPrint('Error toggling favorite for word $wordId: $e');
      return false;
    }
  }

  /// 단어가 즐겨찾기에 있는지 확인합니다.
  ///
  /// [wordId] 확인할 단어의 ID
  ///
  /// 반환값: 즐겨찾기에 있으면 true, 없으면 false
  ///
  /// FavoriteService.isFavorite()를 통해 즐겨찾기 상태를 확인합니다.
  Future<bool> isFavorite(String wordId) async {
    if (_disposed) return false;
    if (wordId.trim().isEmpty) return false;

    try {
      return await favoriteService.isFavorite(wordId);
    } catch (e) {
      debugPrint('Error checking favorite status for word $wordId: $e');
      return false;
    }
  }

  /// 즐겨찾기 단어 ID 목록을 로드합니다.
  ///
  /// FavoriteService.getFavoriteWordIds()를 통해 즐겨찾기 목록을 가져와
  /// 내부 캐시를 업데이트합니다.
  Future<void> _loadFavoriteWords() async {
    if (_disposed) return;

    try {
      final favoriteIds = await favoriteService.getFavoriteWordIds();
      _favoriteWordIds = Set.from(favoriteIds);
      // 캐시 무효화 (새로운 데이터 로드)
      _favoriteWordsCacheDirty = true;
    } catch (e) {
      debugPrint('Error loading favorite words: $e');
      _favoriteWordIds = {};
      _favoriteWordsCacheDirty = true;
    }
  }

  @override
  void dispose() {
    _disposed = true;

    // 캐시 정리로 메모리 누수 방지
    _cachedFavoriteWords?.clear();
    _cachedFavoriteWords = null;

    // 데이터 정리
    _words.clear();
    _filteredWords.clear();
    _memorizedIds.clear();
    _favoriteWordIds.clear();

    super.dispose();
  }
}