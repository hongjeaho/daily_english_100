import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:mockito/annotations.dart';
import 'package:daily_english_100/models/word.dart';
import 'package:daily_english_100/repositories/word_repository.dart';

import 'word_repository_test.mocks.dart';

@GenerateMocks([AssetBundle])
void main() {
  group('WordRepository', () {
    late WordRepository repository;
    late MockAssetBundle mockAssetBundle;

    setUp(() {
      mockAssetBundle = MockAssetBundle();
      repository = WordRepository(assetBundle: mockAssetBundle);
    });

    group('loadWords', () {
      test('should load words from JSON file successfully', () async {
        // Arrange
        final jsonData = '''
        [
          {
            "id": 1,
            "english": "hello",
            "pronunciation": "/həˈloʊ/",
            "meanings": ["안녕하세요"],
            "partOfSpeech": "interjection",
            "examples": [
              {
                "id": "ex001",
                "english": "Hello, how are you?",
                "korean": "안녕하세요, 어떻게 지내세요?",
                "difficulty": 1
              }
            ],
            "synonyms": [],
            "antonyms": []
          }
        ]
        ''';

        when(mockAssetBundle.loadString('assets/data/words.json'))
            .thenAnswer((_) async => jsonData);

        // Act
        final words = await repository.loadWords();

        // Assert
        expect(words.length, 1);
        expect(words[0].id, 1);
        expect(words[0].english, 'hello');
        expect(words[0].meanings, contains('안녕하세요'));
        expect(words[0].examples.length, 1);
        verify(mockAssetBundle.loadString('assets/data/words.json')).called(1);
      });

      test('should return empty list when JSON file is empty', () async {
        // Arrange
        when(mockAssetBundle.loadString('assets/data/words.json'))
            .thenAnswer((_) async => '[]');

        // Act
        final words = await repository.loadWords();

        // Assert
        expect(words.isEmpty, true);
      });

      test('should throw FormatException when JSON is malformed', () async {
        // Arrange
        when(mockAssetBundle.loadString('assets/data/words.json'))
            .thenAnswer((_) async => '{"invalid": "json"}');

        // Act & Assert
        expect(
          () => repository.loadWords(),
          throwsA(isA<FormatException>()),
        );
      });

      test('should throw Exception when asset file is not found', () async {
        // Arrange
        when(mockAssetBundle.loadString('assets/data/words.json'))
            .thenThrow(Exception('Unable to load asset: assets/data/words.json'));

        // Act & Assert
        expect(
          () => repository.loadWords(),
          throwsA(isA<Exception>()),
        );
      });

      test('should cache loaded words for subsequent calls', () async {
        // Arrange
        final jsonData = '''
        [
          {
            "id": 1,
            "english": "hello",
            "pronunciation": "/həˈloʊ/",
            "meanings": ["안녕하세요"],
            "partOfSpeech": "interjection",
            "examples": [],
            "synonyms": [],
            "antonyms": []
          }
        ]
        ''';

        when(mockAssetBundle.loadString('assets/data/words.json'))
            .thenAnswer((_) async => jsonData);

        // Act
        final words1 = await repository.loadWords();
        final words2 = await repository.loadWords();

        // Assert
        expect(words1, equals(words2));
        verify(mockAssetBundle.loadString('assets/data/words.json')).called(1);
      });
    });

    group('getWordById', () {
      setUp(() async {
        final jsonData = '''
        [
          {
            "id": 1,
            "english": "hello",
            "pronunciation": "/həˈloʊ/",
            "meanings": ["안녕하세요"],
            "partOfSpeech": "interjection",
            "examples": [],
            "synonyms": [],
            "antonyms": []
          },
          {
            "id": 2,
            "english": "goodbye",
            "pronunciation": "/ˌɡʊdˈbaɪ/",
            "meanings": ["안녕히 계세요"],
            "partOfSpeech": "interjection",
            "examples": [],
            "synonyms": [],
            "antonyms": []
          }
        ]
        ''';

        when(mockAssetBundle.loadString('assets/data/words.json'))
            .thenAnswer((_) async => jsonData);
        await repository.loadWords();
      });

      test('should return word when valid ID is provided', () async {
        // Act
        final word = await repository.getWordById(1);

        // Assert
        expect(word?.id, 1);
        expect(word?.english, 'hello');
        expect(word?.meanings, contains('안녕하세요'));
      });

      test('should return null when invalid ID is provided', () async {
        // Act
        final word = await repository.getWordById(999);

        // Assert
        expect(word, isNull);
      });

      test('should return null when empty ID is provided', () async {
        // Act
        final word = await repository.getWordById(0);

        // Assert
        expect(word, isNull);
      });
    });

    group('getWordsByPartOfSpeech', () {
      setUp(() async {
        final jsonData = '''
        [
          {
            "id": 1,
            "english": "hello",
            "pronunciation": "/həˈloʊ/",
            "meanings": ["안녕하세요"],
            "partOfSpeech": "interjection",
            "examples": [],
            "synonyms": [],
            "antonyms": []
          },
          {
            "id": 2,
            "english": "book",
            "pronunciation": "/bʊk/",
            "meanings": ["책"],
            "partOfSpeech": "noun",
            "examples": [],
            "synonyms": [],
            "antonyms": []
          },
          {
            "id": 3,
            "english": "goodbye",
            "pronunciation": "/ˌɡʊdˈbaɪ/",
            "meanings": ["안녕히 계세요"],
            "partOfSpeech": "interjection",
            "examples": [],
            "synonyms": [],
            "antonyms": []
          }
        ]
        ''';

        when(mockAssetBundle.loadString('assets/data/words.json'))
            .thenAnswer((_) async => jsonData);
        await repository.loadWords();
      });

      test('should return words filtered by part of speech', () async {
        // Act
        final interjections = await repository.getWordsByPartOfSpeech('interjection');

        // Assert
        expect(interjections.length, 2);
        expect(interjections[0].partOfSpeech, 'interjection');
        expect(interjections[1].partOfSpeech, 'interjection');
      });

      test('should return empty list when part of speech has no words', () async {
        // Act
        final words = await repository.getWordsByPartOfSpeech('nonexistent');

        // Assert
        expect(words.isEmpty, true);
      });

      test('should return empty list when empty part of speech is provided', () async {
        // Act
        final words = await repository.getWordsByPartOfSpeech('');

        // Assert
        expect(words.isEmpty, true);
      });

      test('should be case sensitive', () async {
        // Act
        final words = await repository.getWordsByPartOfSpeech('Interjection');

        // Assert
        expect(words.isEmpty, true);
      });
    });

    group('performance', () {
      test('should load words within performance requirement (< 100ms)', () async {
        // Arrange
        final jsonData = '''
        [
          {
            "id": 1,
            "english": "hello",
            "pronunciation": "/həˈloʊ/",
            "meanings": ["안녕하세요"],
            "partOfSpeech": "interjection",
            "examples": [],
            "synonyms": [],
            "antonyms": []
          }
        ]
        ''';

        when(mockAssetBundle.loadString('assets/data/words.json'))
            .thenAnswer((_) async => jsonData);

        final stopwatch = Stopwatch()..start();

        // Act
        await repository.loadWords();

        // Assert
        stopwatch.stop();
        expect(stopwatch.elapsedMilliseconds, lessThan(100));
      });
    });
  });
}