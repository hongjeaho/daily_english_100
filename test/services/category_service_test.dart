import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:mockito/annotations.dart';
import 'package:daily_english_100/services/category_service.dart';
import 'package:daily_english_100/repositories/word_repository.dart';
import 'package:daily_english_100/services/progress_service.dart';
import 'package:daily_english_100/models/word.dart';

import 'category_service_test.mocks.dart';

@GenerateMocks([WordRepository, ProgressService])
void main() {
  group('CategoryService', () {
    late MockWordRepository mockWordRepository;
    late MockProgressService mockProgressService;
    late CategoryService categoryService;

    // 테스트용 샘플 단어 데이터
    final List<Word> sampleWords = [
      Word(
        id: 1,
        english: 'hello',
        pronunciation: '/həˈloʊ/',
        meanings: ['안녕'],
        partOfSpeech: 'noun',
        examples: [
          {'english': 'Hello, how are you?', 'korean': '안녕하세요, 어떻게 지내세요?'},
          {'english': 'Say hello to your parents.', 'korean': '부모님께 안부 인사를 전하세요.'}
        ],
        synonyms: ['hi', 'greetings'],
        antonyms: ['goodbye'],
      ),
      Word(
        id: 2,
        english: 'business',
        pronunciation: '/ˈbɪznəs/',
        meanings: ['비즈니스', '업무'],
        partOfSpeech: 'business',
        examples: [
          {'english': 'He runs a small business.', 'korean': '그는 작은 사업을 운영합니다.'},
          {'english': 'Business is booming these days.', 'korean': '요즘 비즈니스가 호황입니다.'}
        ],
        synonyms: ['commerce', 'trade'],
        antonyms: [],
      ),
      Word(
        id: 3,
        english: 'travel',
        pronunciation: '/ˈtrævəl/',
        meanings: ['여행'],
        partOfSpeech: 'travel',
        examples: [
          {'english': 'I love to travel abroad.', 'korean': '나는 해외여행을 좋아합니다.'},
          {'english': 'Travel broadens the mind.', 'korean': '여행은 마음을 넓혀줍니다.'}
        ],
        synonyms: ['journey', 'trip'],
        antonyms: [],
      ),
      Word(
        id: 4,
        english: 'restaurant',
        pronunciation: '/ˈrestrɑːnt/',
        meanings: ['식당'],
        partOfSpeech: 'restaurant',
        examples: [
          {'english': 'Let\'s go to a restaurant.', 'korean': '식당에 갑시다.'},
          {'english': 'This restaurant serves Italian food.', 'korean': '이 식당은 이탈리아 음식을 제공합니다.'}
        ],
        synonyms: ['eatery'],
        antonyms: [],
      ),
      Word(
        id: 5,
        english: 'happy',
        pronunciation: '/ˈhæpi/',
        meanings: ['행복한'],
        partOfSpeech: 'feeling',
        examples: [
          {'english': 'She looks very happy today.', 'korean': '그녀는 오늘 매우 행복해 보입니다.'},
          {'english': 'I am happy to see you.', 'korean': '당신을 만나서 기뻐요.'}
        ],
        synonyms: ['joyful', 'pleased'],
        antonyms: ['sad', 'unhappy'],
      ),
      Word(
        id: 6,
        english: 'weather',
        pronunciation: '/ˈweðər/',
        meanings: ['날씨'],
        partOfSpeech: 'other',
        examples: [
          {'english': 'The weather is nice today.', 'korean': '오늘 날씨가 좋습니다.'},
          {'english': 'Check the weather forecast.', 'korean': '일기 예보를 확인하세요.'}
        ],
        synonyms: ['climate'],
        antonyms: [],
      ),
    ];

    setUp(() {
      mockWordRepository = MockWordRepository();
      mockProgressService = MockProgressService();
      categoryService = CategoryService(mockWordRepository, mockProgressService);
    });

    // getCategories() 테스트 (3개)
    group('getCategories', () {
      test('6개의 기본 카테고리를 반환해야 함', () {
        final categories = categoryService.getCategories();

        expect(categories, contains('일상생활'));
        expect(categories, contains('비즈니스/업무'));
        expect(categories, contains('여행/관광'));
        expect(categories, contains('쇼핑/식사'));
        expect(categories, contains('감정/상태'));
        expect(categories, contains('기타'));
        expect(categories.length, 6);
      });

      test('카테고리 순서가 일관되어야 함', () {
        final categories1 = categoryService.getCategories();
        final categories2 = categoryService.getCategories();

        expect(categories1, equals(categories2));
      });

      test('빈 리스트가 아니어야 함', () {
        final categories = categoryService.getCategories();

        expect(categories, isNotEmpty);
        expect(categories.length, greaterThan(0));
      });
    });

    // filterByCategory() 테스트 (8개)
    group('filterByCategory', () {
      test('일상생활 카테고리 필터링', () async {
        when(mockWordRepository.getWordsByPartOfSpeech('noun'))
            .thenAnswer((_) async => [sampleWords[0]]);

        final result = await categoryService.filterByCategory('일상생활');

        expect(result.length, 1);
        expect(result.first.english, 'hello');
        verify(mockWordRepository.getWordsByPartOfSpeech('noun')).called(1);
      });

      test('비즈니스/업무 카테고리 필터링', () async {
        when(mockWordRepository.getWordsByPartOfSpeech('business'))
            .thenAnswer((_) async => [sampleWords[1]]);

        final result = await categoryService.filterByCategory('비즈니스/업무');

        expect(result.length, 1);
        expect(result.first.english, 'business');
        verify(mockWordRepository.getWordsByPartOfSpeech('business')).called(1);
      });

      test('여행/관광 카테고리 필터링', () async {
        when(mockWordRepository.getWordsByPartOfSpeech('travel'))
            .thenAnswer((_) async => [sampleWords[2]]);

        final result = await categoryService.filterByCategory('여행/관광');

        expect(result.length, 1);
        expect(result.first.english, 'travel');
        verify(mockWordRepository.getWordsByPartOfSpeech('travel')).called(1);
      });

      test('쇼핑/식사 카테고리 필터링', () async {
        when(mockWordRepository.getWordsByPartOfSpeech('restaurant'))
            .thenAnswer((_) async => [sampleWords[3]]);

        final result = await categoryService.filterByCategory('쇼핑/식사');

        expect(result.length, 1);
        expect(result.first.english, 'restaurant');
        verify(mockWordRepository.getWordsByPartOfSpeech('restaurant')).called(1);
      });

      test('감정/상태 카테고리 필터링', () async {
        when(mockWordRepository.getWordsByPartOfSpeech('feeling'))
            .thenAnswer((_) async => [sampleWords[4]]);

        final result = await categoryService.filterByCategory('감정/상태');

        expect(result.length, 1);
        expect(result.first.english, 'happy');
        verify(mockWordRepository.getWordsByPartOfSpeech('feeling')).called(1);
      });

      test('기타 카테고리 필터링', () async {
        when(mockWordRepository.getWordsByPartOfSpeech('other'))
            .thenAnswer((_) async => [sampleWords[5]]);

        final result = await categoryService.filterByCategory('기타');

        expect(result.length, 1);
        expect(result.first.english, 'weather');
        verify(mockWordRepository.getWordsByPartOfSpeech('other')).called(1);
      });

      test('잘못된 카테고리 입력 시 빈 리스트 반환', () async {
        final result = await categoryService.filterByCategory('잘못된 카테고리');

        expect(result, isEmpty);
        verifyNever(mockWordRepository.getWordsByPartOfSpeech(any));
      });

      test('빈 문자열 입력 시 빈 리스트 반환', () async {
        final result = await categoryService.filterByCategory('');

        expect(result, isEmpty);
        verifyNever(mockWordRepository.getWordsByPartOfSpeech(any));
      });
    });

    // getCategoryProgress() 테스트 (6개)
    group('getCategoryProgress', () {
      test('일상생활 카테고리 진도율 계산', () async {
        when(mockWordRepository.getWordsByPartOfSpeech('noun'))
            .thenAnswer((_) async => [sampleWords[0]]);
        when(mockProgressService.isMemorized('1'))
            .thenAnswer((_) async => true);

        final result = await categoryService.getCategoryProgress('일상생활');

        expect(result, 100.0);
        verify(mockWordRepository.getWordsByPartOfSpeech('noun')).called(1);
        verify(mockProgressService.isMemorized('1')).called(1);
      });

      test('비즈니스/업무 카테고리 진도율 계산', () async {
        // 비즈니스 카테고리에 두 개의 다른 단어 생성
        final businessWord1 = Word(
          id: 2,
          english: 'business',
          pronunciation: '/ˈbɪznəs/',
          meanings: ['비즈니스', '업무'],
          partOfSpeech: 'business',
          examples: [
            {'english': 'He runs a small business.', 'korean': '그는 작은 사업을 운영합니다.'}
          ],
          synonyms: ['commerce'],
          antonyms: [],
        );
        final businessWord2 = Word(
          id: 7,
          english: 'meeting',
          pronunciation: '/ˈmiːtɪŋ/',
          meanings: ['회의'],
          partOfSpeech: 'business',
          examples: [
            {'english': 'We have a meeting at 3 PM.', 'korean': '우리는 오후 3시에 회의가 있습니다.'}
          ],
          synonyms: ['conference'],
          antonyms: [],
        );

        when(mockWordRepository.getWordsByPartOfSpeech('business'))
            .thenAnswer((_) async => [businessWord1, businessWord2]);
        when(mockProgressService.isMemorized('2'))
            .thenAnswer((_) async => true);
        when(mockProgressService.isMemorized('7'))
            .thenAnswer((_) async => false);

        final result = await categoryService.getCategoryProgress('비즈니스/업무');

        expect(result, 50.0); // 1/2 * 100
        verify(mockWordRepository.getWordsByPartOfSpeech('business')).called(1);
        verify(mockProgressService.isMemorized('2')).called(1);
        verify(mockProgressService.isMemorized('7')).called(1);
      });

      test('여행/관광 카테고리 진도율 계산 (암기된 단어 없음)', () async {
        when(mockWordRepository.getWordsByPartOfSpeech('travel'))
            .thenAnswer((_) async => [sampleWords[2]]);
        when(mockProgressService.isMemorized('3'))
            .thenAnswer((_) async => false);

        final result = await categoryService.getCategoryProgress('여행/관광');

        expect(result, 0.0);
        verify(mockWordRepository.getWordsByPartOfSpeech('travel')).called(1);
        verify(mockProgressService.isMemorized('3')).called(1);
      });

      test('잘못된 카테고리 진도율 계산 시 0.0 반환', () async {
        final result = await categoryService.getCategoryProgress('잘못된 카테고리');

        expect(result, 0.0);
        verifyNever(mockWordRepository.getWordsByPartOfSpeech(any));
        verifyNever(mockProgressService.isMemorized(any));
      });

      test('빈 문자열 카테고리 진도율 계산 시 0.0 반환', () async {
        final result = await categoryService.getCategoryProgress('');

        expect(result, 0.0);
        verifyNever(mockWordRepository.getWordsByPartOfSpeech(any));
        verifyNever(mockProgressService.isMemorized(any));
      });

      test('카테고리에 단어가 없을 때 0.0 반환', () async {
        when(mockWordRepository.getWordsByPartOfSpeech('noun'))
            .thenAnswer((_) async => []);

        final result = await categoryService.getCategoryProgress('일상생활');

        expect(result, 0.0);
        verify(mockWordRepository.getWordsByPartOfSpeech('noun')).called(1);
        verifyNever(mockProgressService.isMemorized(any));
      });
    });
  });
}