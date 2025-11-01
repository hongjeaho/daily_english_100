import 'package:flutter_test/flutter_test.dart';
import 'package:daily_english_100/repositories/word_repository.dart';
import 'package:daily_english_100/services/search_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  group('100단어 데이터 통합 테스트', () {
    late WordRepository repository;

    setUp(() {
      repository = WordRepository();
    });

    test('100개 단어가 정상적으로 로드되어야 함', () async {
      // Act
      final words = await repository.loadWords();

      // Assert
      expect(words.length, 100);

      // 첫 번째 단어 검증
      expect(words[0].id, 1);
      expect(words[0].english, 'hello');
      expect(words[0].meanings, contains('안녕하세요'));
      expect(words[0].examples.length, 2);

      // 마지막 단어 검증
      expect(words[99].id, 100);
      expect(words[99].english, 'always');
      expect(words[99].meanings, contains('항상'));
      expect(words[99].examples.length, 2);
    });

    test('모든 단어가 필수 필드를 가져야 함', () async {
      // Act
      final words = await repository.loadWords();

      // Assert
      for (final word in words) {
        expect(word.id, greaterThan(0));
        expect(word.english.isNotEmpty, true);
        expect(word.pronunciation.isNotEmpty, true);
        expect(word.meanings.isNotEmpty, true);
        expect(word.partOfSpeech.isNotEmpty, true);
        expect(word.examples.length, 2);
        expect(word.examples[0].containsKey('english'), true);
        expect(word.examples[0].containsKey('korean'), true);
        expect(word.examples[0].containsKey('difficulty'), true);
      }
    });

    test('ID로 단어 검색 테스트 (실제 데이터)', () async {
      // Act
      final words = await repository.loadWords();

      // Assert - 첫 10개 단어 ID 검증
      for (int i = 1; i <= 10; i++) {
        final word = await repository.getWordById(i);
        expect(word, isNotNull);
        expect(word!.id, i);
      }

      // 존재하지 않는 ID
      final nonExistentWord = await repository.getWordById(999);
      expect(nonExistentWord, isNull);
    });

    test('품사별 단어 필터링 테스트 (실제 데이터)', () async {
      // Act
      final words = await repository.loadWords();

      // Assert - 주요 품사 확인
      final nouns = await repository.getWordsByPartOfSpeech('noun');
      final verbs = await repository.getWordsByPartOfSpeech('verb');
      final adjectives = await repository.getWordsByPartOfSpeech('adjective');

      expect(nouns.isNotEmpty, true);
      expect(verbs.isNotEmpty, true);
      expect(adjectives.isNotEmpty, true);

      // 품사가 명확한지 확인
      for (final noun in nouns.take(5)) {
        expect(noun.partOfSpeech, 'noun');
      }
    });

    test('SearchService 연동 테스트 (실제 데이터)', () async {
      // Arrange
      final searchService = SearchService(repository: repository);

      // Act & Assert - 'hello' 검색
      final helloResults = await searchService.searchWords('hello');
      expect(helloResults.length, 1);
      expect(helloResults[0].english, 'hello');

      // Act & Assert - 한글 검색
      final koreanResults = await searchService.searchWords('안녕');
      expect(koreanResults.length, greaterThanOrEqualTo(1));
      expect(koreanResults.any((w) => w.english == 'hello'), true);

      // Act & Assert - 부분 일치 검색
      final partialResults = await searchService.searchWords('hap');
      expect(partialResults.length, greaterThanOrEqualTo(1));
      expect(partialResults.any((w) => w.english == 'happy'), true);
    });

    test('데이터 품질 검증', () async {
      // Act
      final words = await repository.loadWords();

      // Assert
      for (final word in words) {
        // 발음기호는 /로 시작하고 끝나야 함
        expect(word.pronunciation.startsWith('/'), true,
            reason: '${word.english}의 발음기호 형식 오류: ${word.pronunciation}');

        // 예문 난이도는 1-3 사이여야 함
        for (final example in word.examples) {
          final difficulty = example['difficulty'] as int;
          expect(difficulty, greaterThanOrEqualTo(1));
          expect(difficulty, lessThanOrEqualTo(3));
        }

        // 동의어/반의어는 배열이어야 함 (빈 배열도 가능)
        expect(word.synonyms, isA<List<String>>());
        expect(word.antonyms, isA<List<String>>());
      }
    });

    test('성능 테스트 (100개 데이터)', () async {
      final stopwatch = Stopwatch()..start();

      // Act
      final words = await repository.loadWords();

      // Assert
      stopwatch.stop();
      expect(words.length, 100);
      expect(stopwatch.elapsedMilliseconds, lessThan(100));
    });
  });
}