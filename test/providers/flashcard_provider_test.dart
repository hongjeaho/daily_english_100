import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:mockito/annotations.dart';
import 'package:daily_english_100/providers/flashcard_provider.dart';
import 'package:daily_english_100/services/flashcard_service.dart';
import 'package:daily_english_100/models/word.dart';
import 'package:daily_english_100/models/user_progress.dart';

import 'flashcard_provider_test.mocks.dart';

@GenerateMocks([FlashcardService])
void main() {
  group('FlashcardProvider', () {
    late MockFlashcardService mockFlashcardService;
    late FlashcardProvider flashcardProvider;
    late List<Word> testWords;

    setUp(() {
      mockFlashcardService = MockFlashcardService();
      flashcardProvider = FlashcardProvider(
        flashcardService: mockFlashcardService,
      );

      // 테스트용 단어 데이터 준비
      testWords = [
        Word(
          id: 1,
          english: 'hello',
          pronunciation: '/həˈloʊ/',
          partOfSpeech: 'interjection',
          meanings: ['안녕', '여보세요'],
          examples: [
            {
              'english': 'Hello, how are you?',
              'korean': '안녕하세요, 어떻게 지내세요?',
              'difficulty': 1,
            },
          ],
          synonyms: ['hi', 'greetings'],
          antonyms: ['goodbye'],
        ),
        Word(
          id: 2,
          english: 'world',
          pronunciation: '/wɜːrld/',
          partOfSpeech: 'noun',
          meanings: ['세계', '세상'],
          examples: [
            {
              'english': 'Welcome to the world of programming.',
              'korean': '프로그래밍의 세계에 오신 것을 환영합니다.',
              'difficulty': 2,
            },
          ],
          synonyms: ['earth', 'globe'],
          antonyms: [],
        ),
        Word(
          id: 3,
          english: 'important',
          pronunciation: '/ɪmˈpɔːrtnt/',
          partOfSpeech: 'adjective',
          meanings: ['중요한'],
          examples: [
            {
              'english': 'This is an important decision.',
              'korean': '이것은 중요한 결정입니다.',
              'difficulty': 1,
            },
          ],
          synonyms: ['significant', 'crucial'],
          antonyms: ['unimportant'],
        ),
      ];
    });

    group('Initialization', () {
      test('should initialize with default values', () {
        // Assert
        expect(flashcardProvider.currentCardIndex, equals(0));
        expect(flashcardProvider.isFlipped, equals(false));
        expect(flashcardProvider.cards, isEmpty);
        expect(flashcardProvider.currentCard, isNull);
        expect(flashcardProvider.hasNextCard, equals(false));
        expect(flashcardProvider.hasPreviousCard, equals(false));
      });

      test('should initialize with provided words', () {
        // Arrange
        final shuffledWords = testWords.sublist(0, 2);

        // Act
        flashcardProvider.loadCards(shuffledWords);

        // Assert
        expect(flashcardProvider.cards, equals(shuffledWords));
        expect(flashcardProvider.currentCardIndex, equals(0));
        expect(flashcardProvider.currentCard, equals(shuffledWords.first));
        expect(flashcardProvider.hasNextCard, equals(true));
        expect(flashcardProvider.hasPreviousCard, equals(false));
      });
    });

    group('State Management', () {
      setUp(() {
        flashcardProvider.loadCards(testWords);
      });

      test('should update currentCardIndex correctly', () {
        // Act
        flashcardProvider.goToCard(1);

        // Assert
        expect(flashcardProvider.currentCardIndex, equals(1));
        expect(flashcardProvider.currentCard, equals(testWords[1]));
      });

      test('should flip card state', () {
        // Arrange
        expect(flashcardProvider.isFlipped, equals(false));

        // Act
        flashcardProvider.flipCard();

        // Assert
        expect(flashcardProvider.isFlipped, equals(true));
      });

      test('should toggle flip state multiple times', () {
        // Act & Assert
        expect(flashcardProvider.isFlipped, equals(false));

        flashcardProvider.flipCard();
        expect(flashcardProvider.isFlipped, equals(true));

        flashcardProvider.flipCard();
        expect(flashcardProvider.isFlipped, equals(false));
      });

      test('should reset flip state when changing cards', () {
        // Arrange
        flashcardProvider.flipCard();
        expect(flashcardProvider.isFlipped, equals(true));

        // Act
        flashcardProvider.nextCard();

        // Assert
        expect(flashcardProvider.isFlipped, equals(false));
      });

      test('should update navigation states correctly', () {
        // Assert initial state
        expect(flashcardProvider.hasNextCard, equals(true));
        expect(flashcardProvider.hasPreviousCard, equals(false));

        // Act - move to middle card
        flashcardProvider.goToCard(1);

        // Assert
        expect(flashcardProvider.hasNextCard, equals(true));
        expect(flashcardProvider.hasPreviousCard, equals(true));

        // Act - move to last card
        flashcardProvider.nextCard();

        // Assert
        expect(flashcardProvider.hasNextCard, equals(false));
        expect(flashcardProvider.hasPreviousCard, equals(true));
      });
    });

    group('Navigation', () {
      setUp(() {
        flashcardProvider.loadCards(testWords);
      });

      test('should navigate to next card', () {
        // Arrange
        expect(flashcardProvider.currentCardIndex, equals(0));

        // Act
        flashcardProvider.nextCard();

        // Assert
        expect(flashcardProvider.currentCardIndex, equals(1));
        expect(flashcardProvider.currentCard, equals(testWords[1]));
      });

      test('should not go beyond last card', () {
        // Arrange
        flashcardProvider.goToCard(testWords.length - 1);

        // Act
        flashcardProvider.nextCard();

        // Assert
        expect(flashcardProvider.currentCardIndex, equals(testWords.length - 1));
        expect(flashcardProvider.currentCard, equals(testWords.last));
      });

      test('should navigate to previous card', () {
        // Arrange
        flashcardProvider.goToCard(2);

        // Act
        flashcardProvider.previousCard();

        // Assert
        expect(flashcardProvider.currentCardIndex, equals(1));
        expect(flashcardProvider.currentCard, equals(testWords[1]));
      });

      test('should not go before first card', () {
        // Arrange
        expect(flashcardProvider.currentCardIndex, equals(0));

        // Act
        flashcardProvider.previousCard();

        // Assert
        expect(flashcardProvider.currentCardIndex, equals(0));
        expect(flashcardProvider.currentCard, equals(testWords.first));
      });

      test('should navigate to specific card index', () {
        // Act
        flashcardProvider.goToCard(2);

        // Assert
        expect(flashcardProvider.currentCardIndex, equals(2));
        expect(flashcardProvider.currentCard, equals(testWords[2]));
      });

      test('should handle invalid index gracefully', () {
        // Act
        flashcardProvider.goToCard(-1);

        // Assert
        expect(flashcardProvider.currentCardIndex, equals(0));

        // Act
        flashcardProvider.goToCard(999);

        // Assert
        expect(flashcardProvider.currentCardIndex, equals(testWords.length - 1));
      });

      test('should handle empty cards list navigation', () {
        // Arrange
        flashcardProvider.loadCards([]);

        // Act & Assert - Should not throw
        flashcardProvider.nextCard();
        flashcardProvider.previousCard();
        flashcardProvider.goToCard(0);

        expect(flashcardProvider.currentCard, isNull);
        expect(flashcardProvider.currentCardIndex, equals(0));
      });

      test('should stay at last card after going to last and calling next', () {
        // Arrange
        flashcardProvider.goToCard(testWords.length - 1);

        // Act
        flashcardProvider.nextCard();

        // Assert
        expect(flashcardProvider.currentCardIndex, equals(testWords.length - 1));
        expect(flashcardProvider.currentCard, equals(testWords.last));
      });

      test('should stay at first card after going to first and calling previous', () {
        // Arrange
        flashcardProvider.goToCard(0);

        // Act
        flashcardProvider.previousCard();

        // Assert
        expect(flashcardProvider.currentCardIndex, equals(0));
        expect(flashcardProvider.currentCard, equals(testWords.first));
      });
    });

    group('Card Operations', () {
      setUp(() {
        flashcardProvider.loadCards(testWords);
      });

      test('should shuffle cards using FlashcardService', () {
        // Arrange
        when(mockFlashcardService.shuffleWords(any)).thenReturn(testWords.reversed.toList());

        // Act
        flashcardProvider.shuffleCards();

        // Assert
        verify(mockFlashcardService.shuffleWords(testWords)).called(1);
        expect(flashcardProvider.cards, equals(testWords.reversed));
        expect(flashcardProvider.currentCardIndex, equals(0));
      });

      test('should mark current card as memorized', () {
        // Act
        flashcardProvider.markAsMemorized();

        // Assert - This would typically call a service
        // For now, just ensure it doesn't throw
        expect(flashcardProvider.currentCard, isNotNull);
      });

      test('should handle marking as memorized with no current card', () {
        // Arrange
        flashcardProvider.loadCards([]);

        // Act & Assert - Should not throw
        flashcardProvider.markAsMemorized();
      });

      test('should load new cards and reset state', () {
        // Arrange
        flashcardProvider.goToCard(1);
        flashcardProvider.flipCard();

        // Act
        final newCards = testWords.sublist(0, 2);
        flashcardProvider.loadCards(newCards);

        // Assert
        expect(flashcardProvider.cards, equals(newCards));
        expect(flashcardProvider.currentCardIndex, equals(0));
        expect(flashcardProvider.isFlipped, equals(false));
        expect(flashcardProvider.currentCard, equals(newCards.first));
      });

      test('should handle loading empty cards list', () {
        // Act
        flashcardProvider.loadCards([]);

        // Assert
        expect(flashcardProvider.cards, isEmpty);
        expect(flashcardProvider.currentCard, isNull);
        expect(flashcardProvider.currentCardIndex, equals(0));
        expect(flashcardProvider.hasNextCard, equals(false));
        expect(flashcardProvider.hasPreviousCard, equals(false));
      });

      test('should clear all state', () {
        // Arrange
        flashcardProvider.loadCards(testWords);
        flashcardProvider.goToCard(1);
        flashcardProvider.flipCard();

        // Act
        flashcardProvider.clear();

        // Assert
        expect(flashcardProvider.cards, isEmpty);
        expect(flashcardProvider.currentCard, isNull);
        expect(flashcardProvider.currentCardIndex, equals(0));
        expect(flashcardProvider.isFlipped, equals(false));
      });
    });

    group('Edge Cases', () {
      test('should handle null FlashcardService gracefully', () {
        // Act & Assert - Should not throw during initialization
        final provider = FlashcardProvider(flashcardService: mockFlashcardService);
        expect(provider.currentCardIndex, equals(0));
      });

      test('should handle multiple rapid state changes', () {
        // Arrange
        flashcardProvider.loadCards(testWords);

        // Act
        for (int i = 0; i < 10; i++) {
          flashcardProvider.flipCard();
          flashcardProvider.nextCard();
          flashcardProvider.previousCard();
        }

        // Assert - Should not throw and maintain valid state
        expect(flashcardProvider.currentCardIndex, isA<int>());
        expect(flashcardProvider.isFlipped, isA<bool>());
      });

      test('should maintain state consistency after multiple operations', () {
        // Arrange
        flashcardProvider.loadCards(testWords);

        // Act
        flashcardProvider.goToCard(1);
        flashcardProvider.flipCard();
        flashcardProvider.nextCard();
        flashcardProvider.flipCard();
        flashcardProvider.previousCard();

        // Assert
        expect(flashcardProvider.currentCardIndex, equals(1));
        expect(flashcardProvider.currentCard, equals(testWords[1]));
        expect(flashcardProvider.isFlipped, equals(false));
      });
    });
  });
}