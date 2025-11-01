import 'package:daily_english_100/models/word.dart';
import 'package:daily_english_100/repositories/word_repository.dart';

/// 단어 검색 기능을 제공하는 서비스 클래스
///
/// 영어 단어와 한글 뜻을 검색할 수 있으며,
/// 대소문자를 무시하고 부분 일치 검색을 지원합니다.
class SearchService {
  final WordRepository repository;

  SearchService({required this.repository});

  /// 단어를 검색합니다.
  ///
  /// [query] 검색어 (영어 또는 한글)
  ///
  /// 검색 기능:
  /// - 영어 단어: 대소문자 무시, 부분 일치
  /// - 한글 뜻: 부분 일치
  /// - 발음기호: 정확 일치
  ///
  /// 성능 요구사항: 50ms 이내 검색 완료
  ///
  /// 빈 검색어나 공백만 있는 경우 빈 리스트를 반환합니다.
  Future<List<Word>> searchWords(String query) async {
    if (_isEmptyOrWhitespace(query)) {
      return [];
    }

    try {
      final words = await repository.loadWords();
      return _searchWordsInList(words, query);
    } catch (e) {
      // Repository 에러 발생 시 예외 다시 던지기
      rethrow;
    }
  }

  /// 검색어가 비어있거나 공백만 있는지 확인
  bool _isEmptyOrWhitespace(String query) {
    return query.trim().isEmpty;
  }

  /// 단어 리스트에서 검색을 수행
  List<Word> _searchWordsInList(List<Word> words, String query) {
    final lowerQuery = query.toLowerCase().trim();

    return words.where((word) => _matchesSearchQuery(word, lowerQuery, query))
        .toList();
  }

  /// 단어가 검색어와 일치하는지 확인
  bool _matchesSearchQuery(Word word, String lowerQuery, String originalQuery) {
    return _matchesEnglish(word, lowerQuery) ||
           _matchesKoreanMeanings(word, originalQuery) ||
           _matchesPronunciation(word, originalQuery);
  }

  /// 영어 단어 일치 확인 (대소문자 무시)
  bool _matchesEnglish(Word word, String lowerQuery) {
    return word.english.toLowerCase().contains(lowerQuery);
  }

  /// 한글 뜻 일치 확인 (부분 일치)
  bool _matchesKoreanMeanings(Word word, String query) {
    return word.meanings.any((meaning) => meaning.contains(query));
  }

  /// 발음기호 일치 확인
  bool _matchesPronunciation(Word word, String query) {
    return word.pronunciation.contains(query);
  }
}