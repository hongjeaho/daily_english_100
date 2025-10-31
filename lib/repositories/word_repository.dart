import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:daily_english_100/models/word.dart';

class WordRepository {
  final AssetBundle assetBundle;
  List<Word>? _cachedWords;

  WordRepository({AssetBundle? assetBundle})
      : assetBundle = assetBundle ?? rootBundle;

  /// JSON 파일에서 단어 목록을 로드합니다
  Future<List<Word>> loadWords() async {
    if (_cachedWords != null) {
      return _cachedWords!;
    }

    try {
      final jsonString = await assetBundle.loadString('assets/data/words.json');
      final dynamic jsonData = json.decode(jsonString);

      if (jsonData is! List) {
        throw FormatException('JSON이 배열 형식이어야 합니다');
      }

      _cachedWords = jsonData.map((json) => Word.fromJson(json)).toList();
      return _cachedWords!;
    } on Exception catch (e) {
      if (e.toString().contains('AssetBundleAssetNotFoundException') ||
          e.toString().contains('Unable to load asset')) {
        throw Exception('단어 데이터 파일을 찾을 수 없습니다: assets/data/words.json');
      }
      if (e is FormatException) {
        rethrow;
      }
      throw FormatException('JSON 형식이 잘못되었습니다: $e');
    }
  }

  /// ID로 특정 단어를 찾습니다
  Future<Word?> getWordById(int id) async {
    if (id <= 0) return null;

    final words = await loadWords();
    try {
      return words.firstWhere((word) => word.id == id);
    } catch (e) {
      return null;
    }
  }

  /// 품사별로 단어 목록을 필터링합니다
  Future<List<Word>> getWordsByPartOfSpeech(String partOfSpeech) async {
    if (partOfSpeech.isEmpty) return [];

    final words = await loadWords();
    return words.where((word) => word.partOfSpeech == partOfSpeech).toList();
  }

  /// 캐시를 비웁니다 (테스트용)
  void clearCache() {
    _cachedWords = null;
  }
}