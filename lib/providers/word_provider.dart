import 'package:flutter/foundation.dart';
import 'package:daily_english_100/models/word.dart';
import 'package:daily_english_100/repositories/word_repository.dart';
import 'package:daily_english_100/services/progress_service.dart';
import 'package:daily_english_100/services/search_service.dart';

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

  // 상태 변수들
  List<Word> _words = [];
  List<Word> _filteredWords = [];
  bool _isLoading = false;
  String? _searchQuery;
  String? _selectedCategory;
  Set<String> _memorizedIds = {};
  double _progressPercentage = 0.0;
  bool _disposed = false;

  WordProvider({
    required this.repository,
    required this.progressService,
    required this.searchService,
  });

  // Getters
  List<Word> get words => List.unmodifiable(_words);
  List<Word> get filteredWords => List.unmodifiable(_filteredWords);
  bool get isLoading => _isLoading;
  String? get searchQuery => _searchQuery;
  String? get selectedCategory => _selectedCategory;
  int get memorizedCount => _memorizedIds.length;
  double get progressPercentage => _progressPercentage;
  Set<String> get memorizedWords => Set.unmodifiable(_memorizedIds);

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

    // 카테고리 필터링
    if (_selectedCategory != null) {
      result = result.where((word) => word.partOfSpeech == _selectedCategory).toList();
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

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}