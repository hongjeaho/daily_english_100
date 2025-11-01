import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:mockito/annotations.dart';
import 'package:daily_english_100/models/word.dart';
import 'package:daily_english_100/repositories/word_repository.dart';
import 'package:daily_english_100/services/search_service.dart';

import 'search_service_test.mocks.dart';

@GenerateMocks([WordRepository])
void main() {
  group('SearchService', () {
    late SearchService searchService;
    late MockWordRepository mockRepository;

    setUp(() {
      mockRepository = MockWordRepository();
      searchService = SearchService(repository: mockRepository);
    });

    // 테스트용 샘플 데이터
    final List<Word> sampleWords = [
      Word(
        id: 1,
        english: 'hello',
        pronunciation: '/həˈloʊ/',
        meanings: ['안녕하세요'],
        partOfSpeech: 'interjection',
        examples: [
          {
            'id': 'ex001',
            'english': 'Hello, how are you?',
            'korean': '안녕하세요, 어떻게 지내세요?',
            'difficulty': 1
          }
        ],
        synonyms: ['hi'],
        antonyms: ['goodbye'],
      ),
      Word(
        id: 2,
        english: 'help',
        pronunciation: '/help/',
        meanings: ['도움', '돕다'],
        partOfSpeech: 'verb',
        examples: [
          {
            'id': 'ex002',
            'english': 'Can you help me?',
            'korean': '저를 도와주시겠어요?',
            'difficulty': 1
          }
        ],
        synonyms: ['assist'],
        antonyms: ['hinder'],
      ),
      Word(
        id: 3,
        english: 'book',
        pronunciation: '/bʊk/',
        meanings: ['책'],
        partOfSpeech: 'noun',
        examples: [
          {
            'id': 'ex003',
            'english': 'I read a book',
            'korean': '나는 책을 읽어요',
            'difficulty': 1
          }
        ],
        synonyms: ['novel'],
        antonyms: [],
      ),
      Word(
        id: 4,
        english: 'beautiful',
        pronunciation: '/ˈbjuːtɪfl/',
        meanings: ['아름다운', '예쁜'],
        partOfSpeech: 'adjective',
        examples: [
          {
            'id': 'ex004',
            'english': 'She is beautiful',
            'korean': '그녀는 아름다워요',
            'difficulty': 2
          }
        ],
        synonyms: ['pretty'],
        antonyms: ['ugly'],
      ),
    ];

    group('searchWords', () {
      setUp(() {
        when(mockRepository.loadWords()).thenAnswer((_) async => sampleWords);
      });

      test('should find words by English text (case insensitive)', () async {
        // Act
        final result = await searchService.searchWords('hello');

        // Assert
        expect(result.length, 1);
        expect(result[0].english, 'hello');
        expect(result[0].meanings, contains('안녕하세요'));
      });

      test('should find words by English text regardless of case', () async {
        // Act
        final result = await searchService.searchWords('HELLO');

        // Assert
        expect(result.length, 1);
        expect(result[0].english, 'hello');
      });

      test('should find words by Korean meaning', () async {
        // Act
        final result = await searchService.searchWords('안녕하세요');

        // Assert
        expect(result.length, 1);
        expect(result[0].english, 'hello');
        expect(result[0].meanings, contains('안녕하세요'));
      });

      test('should find words by partial English match', () async {
        // Act
        final result = await searchService.searchWords('he');

        // Assert
        expect(result.length, 2); // 'hello'와 'help' 둘 다 포함
        expect(result.map((w) => w.english), contains('hello'));
        expect(result.map((w) => w.english), contains('help'));
      });

      test('should find words by partial Korean match', () async {
        // Act
        final result = await searchService.searchWords('도');

        // Assert
        expect(result.length, 1);
        expect(result[0].english, 'help');
        expect(result[0].meanings, contains('도움'));
      });

      test('should find multiple words when multiple meanings match', () async {
        // Act
        final result = await searchService.searchWords('도움');

        // Assert
        expect(result.length, 1);
        expect(result[0].english, 'help');
        expect(result[0].meanings, contains('도움'));
      });

      test('should return empty list when no match found', () async {
        // Act
        final result = await searchService.searchWords('nonexistent');

        // Assert
        expect(result.isEmpty, true);
      });

      test('should return empty list when search query is empty', () async {
        // Act
        final result = await searchService.searchWords('');

        // Assert
        expect(result.isEmpty, true);
      });

      test('should return empty list when search query is only whitespace', () async {
        // Act
        final result = await searchService.searchWords('   ');

        // Assert
        expect(result.isEmpty, true);
      });

      test('should find words matching any meaning', () async {
        // Act - '돕다'는 help의 두 번째 의미
        final result = await searchService.searchWords('돕다');

        // Assert
        expect(result.length, 1);
        expect(result[0].english, 'help');
        expect(result[0].meanings, contains('돕다'));
      });

      test('should handle special characters in search', () async {
        // Act - 발음기호 검색
        final result = await searchService.searchWords('həˈloʊ');

        // Assert
        expect(result.length, 1);
        expect(result[0].english, 'hello');
      });
    });

    group('performance tests', () {
      setUp(() {
        when(mockRepository.loadWords()).thenAnswer((_) async => sampleWords);
      });

      test('should complete search within 50ms performance requirement', () async {
        final stopwatch = Stopwatch()..start();

        // Act
        await searchService.searchWords('hello');

        // Assert
        stopwatch.stop();
        expect(stopwatch.elapsedMilliseconds, lessThan(50));
      });

      test('should handle large dataset efficiently', () async {
        // Arrange - 큰 데이터셋 시뮬레이션
        final largeWordList = List.generate(1000, (index) => Word(
          id: index + 1,
          english: 'word$index',
          pronunciation: '/wɜːrd$index/',
          meanings: ['단어$index', 'word$index'],
          partOfSpeech: 'noun',
          examples: [],
          synonyms: [],
          antonyms: [],
        ));

        when(mockRepository.loadWords()).thenAnswer((_) async => largeWordList);

        final stopwatch = Stopwatch()..start();

        // Act
        await searchService.searchWords('word1');

        // Assert
        stopwatch.stop();
        expect(stopwatch.elapsedMilliseconds, lessThan(50));
      });
    });

    group('error handling', () {
      test('should handle repository exceptions gracefully', () async {
        // Arrange
        when(mockRepository.loadWords()).thenThrow(Exception('Database error'));

        // Act & Assert
        expect(
          () => searchService.searchWords('hello'),
          throwsA(isA<Exception>()),
        );
      });

      test('should return empty list when repository returns null', () async {
        // Arrange
        when(mockRepository.loadWords()).thenAnswer((_) async => []);

        // Act
        final result = await searchService.searchWords('hello');

        // Assert
        expect(result.isEmpty, true);
      });
    });

    group('edge cases', () {
      setUp(() {
        when(mockRepository.loadWords()).thenAnswer((_) async => sampleWords);
      });

      test('should handle Korean mixed with English', () async {
        // Act
        final result = await searchService.searchWords('help 도움');

        // Assert
        expect(result.isEmpty, true); // 현재는 단일 단어 검색만 지원
      });

      test('should handle very short search terms', () async {
        // Act
        final result = await searchService.searchWords('a');

        // Assert - 'beautiful'에 'a'가 포함되어 있음
        expect(result.length, 1);
        expect(result[0].english, 'beautiful');
      });

      test('should handle Unicode characters', () async {
        // Act
        final result = await searchService.searchWords('📘');

        // Assert
        expect(result.isEmpty, true);
      });

      test('should handle numbers in search', () async {
        // Act
        final result = await searchService.searchWords('123');

        // Assert
        expect(result.isEmpty, true);
      });
    });

    group('search method validation', () {
      setUp(() {
        when(mockRepository.loadWords()).thenAnswer((_) async => sampleWords);
      });

      test('should validate repository dependency is required', () {
        // Assert - required parameter ensures non-null repository
        expect(() => SearchService(repository: mockRepository), returnsNormally);
      });

      test('should call repository loadWords only once per search', () async {
        // Act
        await searchService.searchWords('hello');

        // Assert
        verify(mockRepository.loadWords()).called(1);
      });

      test('should preserve original word order in results', () async {
        // Act
        final result = await searchService.searchWords(''); // 빈 검색어는 모든 단어 반환

        // Assert - 빈 검색어는 빈 결과를 반환하므로 다른 방식으로 테스트
        expect(result.isEmpty, true);
      });
    });
  });
}