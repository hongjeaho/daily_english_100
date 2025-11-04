import 'package:flutter/foundation.dart';
import 'package:daily_english_100/services/flashcard_settings_service.dart';
import 'package:daily_english_100/models/flashcard_settings.dart';

class FlashcardSettingsProvider extends ChangeNotifier {
  final FlashcardSettingsService _service;
  FlashcardSettings _settings;

  FlashcardSettingsProvider(this._service)
      : _settings = _service.getDefaultSettings();

  /// 현재 설정 객체
  FlashcardSettings get settings => _settings;

  /// 랜덤 순서 상태
  bool get isRandomOrder => _settings.isRandomOrder;

  /// 암기한 단어 제외 상태
  bool get excludeMemorized => _settings.excludeMemorized;

  /// 선택된 카테고리
  String? get selectedCategory => _settings.selectedCategory;

  /// 카테고리 선택 여부
  bool get hasSelectedCategory => _settings.selectedCategory != null;

  /// 설정 초기화
  Future<void> initializeSettings() async {
    try {
      await _service.initializeSettings();
      _settings = _service.getDefaultSettings();
      notifyListeners();
    } catch (e) {
      debugPrint('설정 초기화 실패: $e');
      rethrow;
    }
  }

  /// 설정 로드
  Future<void> loadSettings() async {
    try {
      _settings = await _service.loadSettings();
      notifyListeners();
    } catch (e) {
      debugPrint('설정 로드 실패: $e');
      // 실패 시 기본 설정으로 유지
    }
  }

  /// 설정 업데이트
  Future<void> updateSettings({
    bool? isRandomOrder,
    bool? excludeMemorized,
    String? selectedCategory,
  }) async {
    try {
      await _service.updateSettings(
        isRandomOrder: isRandomOrder,
        excludeMemorized: excludeMemorized,
        selectedCategory: selectedCategory,
      );

      // 서비스에서 다시 로드하여 동기화
      _settings = await _service.loadSettings();
      notifyListeners();
    } catch (e) {
      debugPrint('설정 업데이트 실패: $e');
      rethrow;
    }
  }

  /// 현재 설정 저장
  Future<void> saveSettings() async {
    try {
      await _service.saveSettings(_settings);
      notifyListeners();
    } catch (e) {
      debugPrint('설정 저장 실패: $e');
      rethrow;
    }
  }

  /// 설정을 기본값으로 리셋
  Future<void> resetSettings() async {
    try {
      await _service.resetSettings();
      _settings = _service.getDefaultSettings();
      notifyListeners();
    } catch (e) {
      debugPrint('설정 리셋 실패: $e');
      rethrow;
    }
  }

  /// 랜덤 순서 토글
  Future<void> toggleRandomOrder() async {
    await updateSettings(isRandomOrder: !_settings.isRandomOrder);
  }

  /// 암기한 단어 제외 토글
  Future<void> toggleExcludeMemorized() async {
    await updateSettings(excludeMemorized: !_settings.excludeMemorized);
  }

  /// 카테고리 설정
  Future<void> setCategory(String? category) async {
    if (category != null && !_settings.isValidCategory(category)) {
      throw ArgumentError('유효하지 않은 카테고리: $category');
    }

    await updateSettings(selectedCategory: category);
  }
}