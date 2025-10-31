import 'package:flutter_test/flutter_test.dart';
import 'package:daily_english_100/models/word.dart';

void main() {
  group('Word Model Tests', () {
    group('Word.fromJson()', () {
      test('유효한 JSON으로 Word 객체 생성 성공', () {
        // Arrange
        final json = {
          'id': 1,
          'english': 'hello',
          'pronunciation': '/həˈloʊ/',
          'meanings': ['안녕'],
          'partOfSpeech': 'interjection',
          'examples': [
            {'english': 'Hello, how are you?', 'korean': '안녕하세요, 어떻게 지내세요?'},
            {'english': 'Say hello to everyone', 'korean': '모두에게 안녕이라고 말해봐'}
          ],
          'synonyms': ['hi', 'greetings'],
          'antonyms': ['goodbye', 'farewell']
        };

        // Act
        final word = Word.fromJson(json);

        // Assert
        expect(word.id, equals(1));
        expect(word.english, equals('hello'));
        expect(word.pronunciation, equals('/həˈloʊ/'));
        expect(word.meanings, contains('안녕'));
        expect(word.partOfSpeech, equals('interjection'));
        expect(word.examples.length, equals(2));
        expect(word.synonyms, contains('hi'));
        expect(word.antonyms, contains('goodbye'));
      });

      test('모든 필드 값 정확하게 매핑 확인', () {
        // Arrange
        final json = {
          'id': 42,
          'english': 'important',
          'pronunciation': '/ɪmˈpɔːrtnt/',
          'meanings': ['중요한', '긴급한'],
          'partOfSpeech': 'adjective',
          'examples': [
            {'english': 'This is an important meeting', 'korean': '이것은 중요한 회의입니다'},
            {'english': 'Time is important', 'korean': '시간은 중요합니다'}
          ],
          'synonyms': ['significant', 'crucial'],
          'antonyms': ['unimportant', 'trivial']
        };

        // Act
        final word = Word.fromJson(json);

        // Assert
        expect(word.id, equals(42));
        expect(word.english, equals('important'));
        expect(word.pronunciation, equals('/ɪmˈpɔːrtnt/'));
        expect(word.meanings, equals(['중요한', '긴급한']));
        expect(word.partOfSpeech, equals('adjective'));
        expect(word.examples.length, equals(2));
        expect(word.examples[0]['english'], equals('This is an important meeting'));
        expect(word.synonyms, equals(['significant', 'crucial']));
        expect(word.antonyms, equals(['unimportant', 'trivial']));
      });

      test('필수 필드 누락 시 예외 발생', () {
        // Arrange
        final jsonWithoutId = {
          'english': 'test',
          'pronunciation': '/test/',
          'meanings': ['테스트'],
          'partOfSpeech': 'noun',
          'examples': [],
          'synonyms': [],
          'antonyms': []
        };

        final jsonWithoutEnglish = {
          'id': 1,
          'pronunciation': '/test/',
          'meanings': ['테스트'],
          'partOfSpeech': 'noun',
          'examples': [],
          'synonyms': [],
          'antonyms': []
        };

        // Act & Assert
        expect(() => Word.fromJson(jsonWithoutId), throwsA(isA<TypeError>()));
        expect(() => Word.fromJson(jsonWithoutEnglish), throwsA(isA<TypeError>()));
      });

      test('빈 리스트 필드 처리 확인', () {
        // Arrange
        final json = {
          'id': 3,
          'english': 'simple',
          'pronunciation': '/ˈsɪmpəl/',
          'meanings': ['간단한'],
          'partOfSpeech': 'adjective',
          'examples': [],
          'synonyms': [],
          'antonyms': []
        };

        // Act
        final word = Word.fromJson(json);

        // Assert
        expect(word.examples, isEmpty);
        expect(word.synonyms, isEmpty);
        expect(word.antonyms, isEmpty);
      });
    });

    group('Word.toJson()', () {
      test('Word 객체를 JSON으로 변환 성공', () {
        // Arrange
        final word = Word(
          id: 10,
          english: 'computer',
          pronunciation: '/kəmˈpjuːtər/',
          meanings: ['컴퓨터'],
          partOfSpeech: 'noun',
          examples: [
            {'english': 'I use a computer every day', 'korean': '나는 매일 컴퓨터를 사용합니다'}
          ],
          synonyms: ['PC', 'laptop'],
          antonyms: []
        );

        // Act
        final json = word.toJson();

        // Assert
        expect(json, isA<Map<String, dynamic>>());
        expect(json['id'], equals(10));
        expect(json['english'], equals('computer'));
        expect(json['pronunciation'], equals('/kəmˈpjuːtər/'));
        expect(json['meanings'], equals(['컴퓨터']));
        expect(json['partOfSpeech'], equals('noun'));
        expect(json['examples'], isA<List>());
        expect(json['synonyms'], equals(['PC', 'laptop']));
        expect(json['antonyms'], equals([]));
      });

      test('JSON 구조와 데이터 일치 확인', () {
        // Arrange
        final originalJson = {
          'id': 99,
          'english': 'language',
          'pronunciation': '/ˈlæŋɡwɪdʒ/',
          'meanings': ['언어'],
          'partOfSpeech': 'noun',
          'examples': [
            {'english': 'English is a global language', 'korean': '영어는 세계적인 언어입니다'}
          ],
          'synonyms': ['tongue', 'speech'],
          'antonyms': ['silence']
        };

        // Act
        final word = Word.fromJson(originalJson);
        final convertedJson = word.toJson();

        // Assert
        expect(convertedJson['id'], equals(originalJson['id']));
        expect(convertedJson['english'], equals(originalJson['english']));
        expect(convertedJson['pronunciation'], equals(originalJson['pronunciation']));
        expect(convertedJson['meanings'], equals(originalJson['meanings']));
        expect(convertedJson['partOfSpeech'], equals(originalJson['partOfSpeech']));
        expect(convertedJson['examples'], equals(originalJson['examples']));
        expect(convertedJson['synonyms'], equals(originalJson['synonyms']));
        expect(convertedJson['antonyms'], equals(originalJson['antonyms']));
      });
    });

    group('Equality Tests', () {
      test('동일한 데이터의 Word 객체 동등성 확인', () {
        // Arrange
        final word1 = Word(
          id: 1,
          english: 'test',
          pronunciation: '/test/',
          meanings: ['테스트'],
          partOfSpeech: 'noun',
          examples: [],
          synonyms: [],
          antonyms: []
        );

        final word2 = Word(
          id: 1,
          english: 'test',
          pronunciation: '/test/',
          meanings: ['테스트'],
          partOfSpeech: 'noun',
          examples: [],
          synonyms: [],
          antonyms: []
        );

        // Act & Assert
        expect(word1, equals(word2));
        expect(word1.hashCode, equals(word2.hashCode));
      });

      test('다른 데이터의 Word 객체 비동등성 확인', () {
        // Arrange
        final word1 = Word(
          id: 1,
          english: 'test',
          pronunciation: '/test/',
          meanings: ['테스트'],
          partOfSpeech: 'noun',
          examples: [],
          synonyms: [],
          antonyms: []
        );

        final word2 = Word(
          id: 2,
          english: 'test',
          pronunciation: '/test/',
          meanings: ['테스트'],
          partOfSpeech: 'noun',
          examples: [],
          synonyms: [],
          antonyms: []
        );

        // Act & Assert
        expect(word1, isNot(equals(word2)));
        expect(word1.hashCode, isNot(equals(word2.hashCode)));
      });

      test('hashCode 일치 확인', () {
        // Arrange
        final word1 = Word(
          id: 5,
          english: 'mobile',
          pronunciation: '/ˈmoʊbaɪl/',
          meanings: ['이동하는', '휴대폰'],
          partOfSpeech: 'adjective',
          examples: [],
          synonyms: [],
          antonyms: []
        );

        final word2 = Word(
          id: 5,
          english: 'mobile',
          pronunciation: '/ˈmoʊbaɪl/',
          meanings: ['이동하는', '휴대폰'],
          partOfSpeech: 'adjective',
          examples: [],
          synonyms: [],
          antonyms: []
        );

        // Act & Assert
        expect(word1.hashCode, equals(word2.hashCode));
      });
    });
  });
}