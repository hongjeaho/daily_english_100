import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:daily_english_100/models/flashcard_settings.dart';

class FlashcardSettingsService {
  final SharedPreferences _prefs;
  static const String _settingsKey = 'flashcard_settings';

  FlashcardSettingsService(SharedPreferences? prefs) : _prefs = prefs ?? (throw ArgumentError('SharedPreferences는 null일 수 없습니다'));

  /// SharedPreferences 접근자 (테스트용)
  SharedPreferences get prefs => _prefs;

  /// 설정 저장 키
  String get settingsKey => _settingsKey;

  /// 기본 설정 객체를 반환
  FlashcardSettings getDefaultSettings() {
    return const FlashcardSettings(
      isRandomOrder: false,
      excludeMemorized: false,
      selectedCategory: null,
    );
  }

  /// 설정 초기화 (기본 설정 저장)
  Future<void> initializeSettings() async {
    await saveSettings(getDefaultSettings());
  }

  /// 설정을 SharedPreferences에 저장
  Future<void> saveSettings(FlashcardSettings settings) async {
    try {
      final settingsJson = jsonEncode(settings.toJson());
      await _prefs.setString(_settingsKey, settingsJson);
    } catch (e) {
      throw Exception('설정 저장 실패: $e');
    }
  }

  /// SharedPreferences에서 설정 로드
  Future<FlashcardSettings> loadSettings() async {
    try {
      final settingsString = _prefs.getString(_settingsKey);

      if (settingsString == null || settingsString.isEmpty) {
        return getDefaultSettings();
      }

      final settingsJson = jsonDecode(settingsString) as Map<String, dynamic>;
      return FlashcardSettings.fromJson(settingsJson);
    } catch (e) {
      // JSON 파싱 실패 시 기본 설정 반환
      return getDefaultSettings();
    }
  }

  /// 특정 설정 값 업데이트
  Future<void> updateSettings({
    bool? isRandomOrder,
    bool? excludeMemorized,
    String? selectedCategory,
  }) async {
    try {
      // 현재 설정 로드
      final currentSettings = await loadSettings();

      // 새로운 설정 생성 - selectedCategory가 명시적으로 전달된 경우에만 설정
      final updatedSettings = currentSettings.copyWith(
        isRandomOrder: isRandomOrder,
        excludeMemorized: excludeMemorized,
        selectedCategory: selectedCategory,
      );

      await saveSettings(updatedSettings);
    } catch (e) {
      throw Exception('설정 업데이트 실패: $e');
    }
  }

  /// 설정을 기본값으로 리셋
  Future<void> resetSettings() async {
    await saveSettings(getDefaultSettings());
  }
}