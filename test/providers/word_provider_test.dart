import 'package:flutter_test/flutter_test.dart';
import 'dart:async';
import 'package:mockito/mockito.dart';
import 'package:mockito/annotations.dart';
import 'package:daily_english_100/providers/word_provider.dart';
import 'package:daily_english_100/models/word.dart';
import 'package:daily_english_100/repositories/word_repository.dart';
import 'package:daily_english_100/services/progress_service.dart';
import 'package:daily_english_100/services/search_service.dart';
import 'package:daily_english_100/services/category_service.dart';
import 'package:daily_english_100/services/favorite_service.dart';

import 'word_provider_test.mocks.dart';

@GenerateMocks([WordRepository, ProgressService, SearchService, CategoryService, FavoriteService])
void main() {
  group('WordProvider', () {
    late WordProvider provider;
    late MockWordRepository mockRepository;
    late MockProgressService mockProgressService;
    late MockSearchService mockSearchService;
    late MockCategoryService mockCategoryService;
    late MockFavoriteService mockFavoriteService;

    setUp(() {
      mockRepository = MockWordRepository();
      mockProgressService = MockProgressService();
      mockSearchService = MockSearchService();
      mockCategoryService = MockCategoryService();
      mockFavoriteService = MockFavoriteService();

      // 기본 FavoriteService mock 설정
      when(mockFavoriteService.getFavoriteWordIds())
          .thenAnswer((_) async => <String>[]);
      when(mockFavoriteService.isFavorite(any))
          .thenAnswer((_) async => false);
      when(mockFavoriteService.toggleFavorite(any))
          .thenAnswer((_) async => true);

      provider = WordProvider(
        repository: mockRepository,
        progressService: mockProgressService,
        searchService: mockSearchService,
        categoryService: mockCategoryService,
        favoriteService: mockFavoriteService,
      );
    });

    group('초기화 테스트', () {
      test('WordProvider는 올바르게 초기화되어야 함', () {
        // Assert
        expect(provider.words, isEmpty);
        expect(provider.filteredWords, isEmpty);
        expect(provider.isLoading, false);
        expect(provider.memorizedCount, 0);
        expect(provider.progressPercentage, 0.0);
        expect(provider.searchQuery, isNull);
        expect(provider.selectedCategory, isNull);
      });

      test('WordProvider는 올바른 타입의 상태들을 가져야 함', () {
        // Assert
        expect(provider.words, isA<List<Word>>());
        expect(provider.filteredWords, isA<List<Word>>());
        expect(provider.isLoading, isA<bool>());
        expect(provider.memorizedCount, isA<int>());
        expect(provider.progressPercentage, isA<double>());
        expect(provider.searchQuery, isA<String?>());
        expect(provider.selectedCategory, isA<String?>());
      });
    });

    group('데이터 로딩 테스트', () {
      setUp(() {
        // 샘플 단어 데이터 준비
        final sampleWords = [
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
            english: 'world',
            pronunciation: '/wɜːrld/',
            meanings: ['세계'],
            partOfSpeech: 'noun',
            examples: [
              {
                'id': 'ex002',
                'english': 'Hello world!',
                'korean': '안녕하세요 세계!',
                'difficulty': 1
              }
            ],
            synonyms: ['earth'],
            antonyms: [],
          ),
        ];

        when(mockRepository.loadWords()).thenAnswer((_) async => sampleWords);
        when(mockProgressService.getMemorizedWordIds())
            .thenAnswer((_) async => <String>[]);
        when(mockProgressService.calculatePercentage(any))
            .thenAnswer((_) async => 0.0);
        when(mockSearchService.searchWords(''))
            .thenAnswer((_) async => sampleWords);
      });

      test('loadWords()는 단어 목록을 성공적으로 로드해야 함', () async {
        // Act
        await provider.loadWords();

        // Assert
        expect(provider.isLoading, false);
        expect(provider.words.length, 2);
        expect(provider.filteredWords.length, 2);
        expect(provider.words[0].english, 'hello');
        expect(provider.words[1].english, 'world');
        verify(mockRepository.loadWords()).called(1);
        verify(mockProgressService.getMemorizedWordIds()).called(1);
      });

      test('loadWords() 실패 시 에러 상태 처리', () async {
        // Arrange
        when(mockRepository.loadWords())
            .thenThrow(Exception('Failed to load words'));

        // Act & Assert
        expect(
          () => provider.loadWords(),
          throwsA(isA<Exception>()),
        );
        expect(provider.isLoading, false);
      });

      test('로딩 중 isLoading 상태 변경 확인', () async {
        // Arrange
        final completer = Completer<List<Word>>();
        when(mockRepository.loadWords()).thenAnswer((_) => completer.future);

        // Act
        final future = provider.loadWords();

        // Assert - 로딩 시작
        expect(provider.isLoading, true);

        // Complete loading
        completer.complete([]);
        await future;

        // Assert - 로딩 완료
        expect(provider.isLoading, false);
      });

      test('중복 로딩 방지 - 캐싱 동작', () async {
        // Act
        await provider.loadWords();
        await provider.loadWords(); // 두 번째 호출

        // Assert
        verify(mockRepository.loadWords()).called(1); // 한 번만 호출됨
      });
    });

    group('암기 상태 관리 테스트', () {
      setUp(() async {
        final sampleWords = [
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
        ];

        when(mockRepository.loadWords()).thenAnswer((_) async => sampleWords);
        when(mockProgressService.getMemorizedWordIds())
            .thenAnswer((_) async => <String>[]);
        when(mockProgressService.calculatePercentage(any))
            .thenAnswer((_) async => 0.0);
        when(mockSearchService.searchWords(''))
            .thenAnswer((_) async => sampleWords);
        when(mockProgressService.calculatePercentage(any))
            .thenAnswer((_) async => 0.0);
        when(mockProgressService.markAsMemorized('1'))
            .thenAnswer((_) async {});
        when(mockProgressService.unmarkAsMemorized('1'))
            .thenAnswer((_) async {});

        await provider.loadWords();
      });

      test('toggleMemorized()는 암기 상태를 토글해야 함', () async {
        // Act
        final listenerCalled = <bool>[];
        provider.addListener(() => listenerCalled.add(true));

        await provider.toggleMemorized('1');

        // Assert
        expect(listenerCalled.length, 1);
        verify(mockProgressService.markAsMemorized('1')).called(1);
      });

      test('암기 토글 시 notifyListeners 호출 확인', () async {
        // Act
        final listenerCalled = <bool>[];
        provider.addListener(() => listenerCalled.add(true));

        await provider.toggleMemorized('1');

        // Assert
        expect(listenerCalled.length, 1);
      });

      test('진도율 정확한 계산 확인', () async {
        // Arrange
        when(mockProgressService.calculatePercentage(any))
            .thenAnswer((_) async => 50.0);

        // Act
        await provider.toggleMemorized('1');

        // Assert
        expect(provider.progressPercentage, 50.0);
      });

      test('memorizedCount getter 정확성', () async {
        // Arrange - 새 provider 인스턴스 생성
        final newProvider = WordProvider(
          repository: mockRepository,
          progressService: mockProgressService,
          searchService: mockSearchService,
          categoryService: mockCategoryService,
          favoriteService: mockFavoriteService,
        );

        final sampleWords = [Word(
          id: 1,
          english: 'test',
          pronunciation: '/test/',
          meanings: ['테스트'],
          partOfSpeech: 'noun',
          examples: [
            {
              'id': 'ex001',
              'english': 'This is a test',
              'korean': '이것은 테스트입니다',
              'difficulty': 1
            }
          ],
          synonyms: [],
          antonyms: [],
        )];

        when(mockRepository.loadWords()).thenAnswer((_) async => sampleWords);
        when(mockProgressService.getMemorizedWordIds())
            .thenAnswer((_) async => <String>['1', '2']);
        when(mockProgressService.calculatePercentage(any))
            .thenAnswer((_) async => 0.0);
        when(mockSearchService.searchWords(''))
            .thenAnswer((_) async => sampleWords);

        // Act
        await newProvider.loadWords();

        // Assert
        expect(newProvider.memorizedCount, 2);
      });
    });

    group('검색 기능 테스트', () {
      setUp(() async {
        final sampleWords = [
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
            english: 'world',
            pronunciation: '/wɜːrld/',
            meanings: ['세계'],
            partOfSpeech: 'noun',
            examples: [
              {
                'id': 'ex002',
                'english': 'Hello world!',
                'korean': '안녕하세요 세계!',
                'difficulty': 1
              }
            ],
            synonyms: ['earth'],
            antonyms: [],
          ),
        ];

        when(mockRepository.loadWords()).thenAnswer((_) async => sampleWords);
        when(mockProgressService.getMemorizedWordIds())
            .thenAnswer((_) async => <String>[]);
        when(mockProgressService.calculatePercentage(any))
            .thenAnswer((_) async => 0.0);
        when(mockSearchService.searchWords(''))
            .thenAnswer((_) async => sampleWords);
        when(mockSearchService.searchWords('hello'))
            .thenAnswer((_) async => [sampleWords[0]]);
        when(mockSearchService.searchWords(''))
            .thenAnswer((_) async => sampleWords);

        await provider.loadWords();
      });

      test('검색어 입력 시 결과 필터링', () async {
        // Act
        await provider.searchWords('hello');

        // Assert
        expect(provider.filteredWords.length, 1);
        expect(provider.filteredWords[0].english, 'hello');
        expect(provider.searchQuery, 'hello');
        verify(mockSearchService.searchWords('hello')).called(1);
      });

      test('빈 검색어 시 전체 목록 표시', () async {
        // Act
        await provider.searchWords('');

        // Assert
        expect(provider.filteredWords.length, 2);
        expect(provider.searchQuery, '');
        verifyNever(mockSearchService.searchWords(''));
      });
    });

    group('카테고리 필터링 테스트', () {
      setUp(() async {
        final sampleWords = [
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
            english: 'book',
            pronunciation: '/bʊk/',
            meanings: ['책'],
            partOfSpeech: 'noun',
            examples: [
              {
                'id': 'ex002',
                'english': 'I read a book',
                'korean': '나는 책을 읽어요',
                'difficulty': 1
              }
            ],
            synonyms: ['novel'],
            antonyms: [],
          ),
        ];

        when(mockRepository.loadWords()).thenAnswer((_) async => sampleWords);
        when(mockProgressService.getMemorizedWordIds())
            .thenAnswer((_) async => <String>[]);
        when(mockProgressService.calculatePercentage(any))
            .thenAnswer((_) async => 0.0);
        when(mockSearchService.searchWords(''))
            .thenAnswer((_) async => sampleWords);

        await provider.loadWords();
      });

      test('카테고리 선택 시 필터링', () async {
        // Act
        provider.filterByPartOfSpeech('noun');

        // Assert
        expect(provider.filteredWords.length, 1);
        expect(provider.filteredWords[0].english, 'book');
        expect(provider.selectedCategory, 'noun');
      });

      test('카테고리 해제 시 전체 목록', () async {
        // Act
        provider.filterByPartOfSpeech('noun');
        provider.filterByPartOfSpeech(null); // 해제

        // Assert
        expect(provider.filteredWords.length, 2);
        expect(provider.selectedCategory, isNull);
      });
    });

    group('성능 및 에지 케이스 테스트', () {
      test('대용량 데이터 처리 성능 (<100ms)', () async {
        // Arrange - 100개 단어 데이터 생성
        final largeWordList = List.generate(100, (index) => Word(
          id: index + 1,
          english: 'word$index',
          pronunciation: '/wɜːrd$index/',
          meanings: ['단어$index'],
          partOfSpeech: 'noun',
          examples: [
            {
              'id': 'ex${index.toString().padLeft(3, '0')}',
              'english': 'This is word$index',
              'korean': '이것은 단어$index입니다',
              'difficulty': 1
            }
          ],
          synonyms: [],
          antonyms: [],
        ));

        when(mockRepository.loadWords()).thenAnswer((_) async => largeWordList);
        when(mockProgressService.getMemorizedWordIds())
            .thenAnswer((_) async => <String>[]);
        when(mockProgressService.calculatePercentage(any))
            .thenAnswer((_) async => 0.0);
        when(mockSearchService.searchWords(''))
            .thenAnswer((_) async => largeWordList);

        final stopwatch = Stopwatch()..start();

        // Act
        await provider.loadWords();

        // Assert
        stopwatch.stop();
        expect(stopwatch.elapsedMilliseconds, lessThan(100));
        expect(provider.words.length, 100);
      });

      test('동시 상태 변경 처리', () async {
        // Arrange
        final sampleWords = [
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
        ];

        when(mockRepository.loadWords()).thenAnswer((_) async => sampleWords);
        when(mockProgressService.getMemorizedWordIds())
            .thenAnswer((_) async => <String>[]);
        when(mockProgressService.calculatePercentage(any))
            .thenAnswer((_) async => 0.0);
        when(mockSearchService.searchWords(''))
            .thenAnswer((_) async => sampleWords);
        when(mockProgressService.markAsMemorized('1'))
            .thenAnswer((_) async {});
        when(mockProgressService.calculatePercentage(any))
            .thenAnswer((_) async => 100.0);

        await provider.loadWords();

        final listenerCallCount = <int>[];
        provider.addListener(() => listenerCallCount.add(listenerCallCount.length));

        // Act - 동시 상태 변경
        await Future.wait([
          provider.toggleMemorized('1'),
        ]);

        // Assert
        expect(listenerCallCount.length, greaterThan(0));
        expect(provider.progressPercentage, 100.0);
      });
    });

    group('Getter 테스트', () {
      test('words getter는 단어 목록을 반환해야 함', () {
        // Assert
        expect(provider.words, isA<List<Word>>());
        expect(provider.words, isEmpty);
      });

      test('filteredWords getter는 필터링된 단어 목록을 반환해야 함', () {
        // Assert
        expect(provider.filteredWords, isA<List<Word>>());
        expect(provider.filteredWords, isEmpty);
      });

      test('isLoading getter는 로딩 상태를 반환해야 함', () {
        // Assert
        expect(provider.isLoading, isA<bool>());
        expect(provider.isLoading, false);
      });

      test('memorizedCount getter는 암기된 단어 수를 반환해야 함', () {
        // Assert
        expect(provider.memorizedCount, isA<int>());
        expect(provider.memorizedCount, 0);
      });

      test('progressPercentage getter는 진도율을 반환해야 함', () {
        // Assert
        expect(provider.progressPercentage, isA<double>());
        expect(provider.progressPercentage, 0.0);
      });

      test('searchQuery getter는 검색어를 반환해야 함', () {
        // Assert
        expect(provider.searchQuery, isA<String?>());
        expect(provider.searchQuery, isNull);
      });

      test('selectedCategory getter는 선택된 카테고리를 반환해야 함', () {
        // Assert
        expect(provider.selectedCategory, isA<String?>());
        expect(provider.selectedCategory, isNull);
      });
    });

    group('카테고리 필터링', () {
      // 샘플 단어 데이터 정의
      final sampleWord1 = Word(
        id: 1,
        english: 'hello',
        pronunciation: '/həˈloʊ/',
        meanings: ['안녕하세요'],
        partOfSpeech: 'noun',
        examples: [
          {
            'english': 'Hello, how are you?',
            'korean': '안녕하세요, 어떻게 지내세요?'
          }
        ],
        synonyms: ['hi'],
        antonyms: ['goodbye'],
      );

      final sampleWord2 = Word(
        id: 2,
        english: 'business',
        pronunciation: '/ˈbɪznəs/',
        meanings: ['비즈니스', '업무'],
        partOfSpeech: 'business',
        examples: [
          {
            'english': 'He runs a small business.',
            'korean': '그는 작은 사업을 운영합니다.'
          }
        ],
        synonyms: ['commerce'],
        antonyms: [],
      );

      setUp(() {
        // 이미 provider에 mockCategoryService가 주입되어 있음
      });

      test('setCategory() 메서드로 카테고리 설정', () async {
        // arrange
        final categories = ['일상생활', '비즈니스/업무', '여행/관광'];
        when(mockCategoryService.getCategories()).thenReturn(categories);
        when(mockCategoryService.filterByCategory('일상생활'))
            .thenAnswer((_) async => [sampleWord1]);
        when(mockCategoryService.getCategoryProgress('일상생활'))
            .thenAnswer((_) async => 50.0);

        when(mockRepository.loadWords()).thenAnswer((_) async => [sampleWord1, sampleWord2]);
        when(mockProgressService.getMemorizedWordIds())
            .thenAnswer((_) async => <String>[]);
        when(mockProgressService.calculatePercentage(any))
            .thenAnswer((_) async => 0.0);

        // act
        await provider.loadWords();
        await provider.setCategory('일상생활');

        // assert
        expect(provider.selectedCategory, '일상생활');
        verify(mockCategoryService.filterByCategory('일상생활')).called(1);
      });

      test('getAvailableCategories()로 카테고리 목록 조회', () async {
        // arrange
        final categories = ['일상생활', '비즈니스/업무', '여행/관광'];
        when(mockCategoryService.getCategories()).thenReturn(categories);

        // act
        final result = await provider.getAvailableCategories();

        // assert
        expect(result, equals(categories));
        verify(mockCategoryService.getCategories()).called(1);
      });

      test('getCategoryProgress()로 진도율 계산', () async {
        // arrange
        when(mockCategoryService.getCategoryProgress('일상생활'))
            .thenAnswer((_) async => 75.0);

        // act
        final progress = await provider.getCategoryProgress('일상생활');

        // assert
        expect(progress, 75.0);
        verify(mockCategoryService.getCategoryProgress('일상생활')).called(1);
      });

      test('카테고리 설정 후 filteredWords 업데이트 확인', () async {
        // arrange
        final dailyWords = [sampleWord1, sampleWord2];
        when(mockCategoryService.filterByCategory('일상생활'))
            .thenAnswer((_) async => dailyWords);

        when(mockRepository.loadWords()).thenAnswer((_) async => dailyWords);
        when(mockProgressService.getMemorizedWordIds())
            .thenAnswer((_) async => <String>[]);
        when(mockProgressService.calculatePercentage(any))
            .thenAnswer((_) async => 0.0);

        // act
        await provider.loadWords();
        await provider.setCategory('일상생활');

        // assert
        expect(provider.filteredWords.length, 2); // 일상생활 카테고리 단어 모두 포함
        expect(provider.selectedCategory, '일상생활');
      });

      test('잘못된 카테고리 입력 처리', () async {
        // arrange
        when(mockCategoryService.filterByCategory('잘못된 카테고리'))
            .thenAnswer((_) async => <Word>[]);

        when(mockRepository.loadWords()).thenAnswer((_) async => [sampleWord1, sampleWord2]);
        when(mockProgressService.getMemorizedWordIds())
            .thenAnswer((_) async => <String>[]);
        when(mockProgressService.calculatePercentage(any))
            .thenAnswer((_) async => 0.0);

        // act
        await provider.loadWords();
        await provider.setCategory('잘못된 카테고리');

        // assert
        expect(provider.filteredWords, isEmpty);
        expect(provider.selectedCategory, '잘못된 카테고리');
      });

      test('빈 문자열 카테고리 처리', () async {
        // arrange
        when(mockRepository.loadWords()).thenAnswer((_) async => [sampleWord1, sampleWord2]);
        when(mockProgressService.getMemorizedWordIds())
            .thenAnswer((_) async => <String>[]);
        when(mockProgressService.calculatePercentage(any))
            .thenAnswer((_) async => 0.0);

        // act
        await provider.loadWords();
        await provider.setCategory('');

        // assert
        expect(provider.selectedCategory, isNull);
        expect(provider.filteredWords.length, 2); // 전체 목록
      });

      test('카테고리와 검색어 조합 필터링', () async {
        // arrange
        final allWords = [sampleWord1, sampleWord2];
        final searchResults = [sampleWord1];
        final categoryResults = [sampleWord1];

        when(mockCategoryService.filterByCategory('일상생활'))
            .thenAnswer((_) async => categoryResults);
        when(mockSearchService.searchWords('hello'))
            .thenAnswer((_) async => searchResults);

        when(mockRepository.loadWords()).thenAnswer((_) async => allWords);
        when(mockProgressService.getMemorizedWordIds())
            .thenAnswer((_) async => <String>[]);
        when(mockProgressService.calculatePercentage(any))
            .thenAnswer((_) async => 0.0);

        // act
        await provider.loadWords();
        await provider.setCategory('일상생활');
        await provider.searchWords('hello');

        // assert
        expect(provider.filteredWords.length, 1);
        expect(provider.filteredWords[0].english, 'hello');
        verify(mockCategoryService.filterByCategory('일상생활')).called(2); // searchWords에서도 호출
        verify(mockSearchService.searchWords('hello')).called(1);
      });

      test('동일 카테고리 재선택 시 불필요한 호출 방지', () async {
        // arrange
        when(mockCategoryService.filterByCategory('일상생활'))
            .thenAnswer((_) async => [sampleWord1]);

        when(mockRepository.loadWords()).thenAnswer((_) async => [sampleWord1]);
        when(mockProgressService.getMemorizedWordIds())
            .thenAnswer((_) async => <String>[]);
        when(mockProgressService.calculatePercentage(any))
            .thenAnswer((_) async => 0.0);

        // act
        await provider.loadWords();
        await provider.setCategory('일상생활');
        await provider.setCategory('일상생활'); // 동일 카테고리 재선택

        // assert
        verify(mockCategoryService.filterByCategory('일상생활')).called(1); // 한 번만 호출됨 (최적화)
        expect(provider.selectedCategory, '일상생활');
      });

      test('CategoryService 예외 발생 시 안정성 확보', () async {
        // arrange
        when(mockCategoryService.filterByCategory('일상생활'))
            .thenThrow(Exception('CategoryService error'));

        when(mockRepository.loadWords()).thenAnswer((_) async => [sampleWord1, sampleWord2]);
        when(mockProgressService.getMemorizedWordIds())
            .thenAnswer((_) async => <String>[]);
        when(mockProgressService.calculatePercentage(any))
            .thenAnswer((_) async => 0.0);

        // act
        await provider.loadWords();
        await provider.setCategory('일상생활');

        // assert
        expect(provider.filteredWords.length, 0); // CategoryService 에러 시 빈 리스트
        expect(provider.selectedCategory, '일상생활');
      });

      test('Backward compatibility - filterByPartOfSpeech 호환성', () async {
        // arrange
        final allWords = [sampleWord1, sampleWord2];
        when(mockRepository.loadWords()).thenAnswer((_) async => allWords);
        when(mockProgressService.getMemorizedWordIds())
            .thenAnswer((_) async => <String>[]);
        when(mockProgressService.calculatePercentage(any))
            .thenAnswer((_) async => 0.0);

        // CategoryService mock도 추가
        when(mockCategoryService.filterByCategory(any))
            .thenAnswer((_) async => []);

        // act & assert - 기존 메서드는 여전히 동작해야 함
        await provider.loadWords();
        provider.filterByPartOfSpeech('noun');
        expect(provider.filteredWords.length, 2); // sampleWord1과 sampleWord2 모두 noun 품사
        expect(provider.selectedCategory, 'noun');
      });
    });

    group('즐겨찾기 기능 테스트', () {

      test('toggleFavorite() 메서드로 즐겨찾기 상태를 토글할 수 있어야 함', () async {
        // arrange
        final sampleWord = Word(
          id: 1,
          english: 'test',
          pronunciation: '[test]',
          partOfSpeech: 'noun',
          meanings: ['테스트'],
          examples: [],
          synonyms: [],
          antonyms: [],
        );

        when(mockRepository.loadWords()).thenAnswer((_) async => [sampleWord]);
        when(mockProgressService.getMemorizedWordIds())
            .thenAnswer((_) async => <String>[]);
        when(mockProgressService.calculatePercentage(any))
            .thenAnswer((_) async => 0.0);
        when(mockFavoriteService.toggleFavorite('1'))
            .thenAnswer((_) async => true);

        // act
        await provider.loadWords();
        await provider.toggleFavorite('1');

        // assert
        verify(mockFavoriteService.toggleFavorite('1')).called(1);
      });

      test('isFavorite() 메서드로 즐겨찾기 상태를 확인할 수 있어야 함', () async {
        // arrange
        when(mockFavoriteService.isFavorite('1'))
            .thenAnswer((_) async => true);

        // act
        final result = await provider.isFavorite('1');

        // assert
        expect(result, isTrue);
        verify(mockFavoriteService.isFavorite('1')).called(1);
      });

      test('getFavoriteWords()로 즐겨찾기한 단어 목록을 가져올 수 있어야 함', () async {
        // arrange
        final favoriteWord1 = Word(
          id: 1,
          english: 'favorite1',
          pronunciation: '[favorite1]',
          partOfSpeech: 'noun',
          meanings: ['즐겨찾기1'],
          examples: [],
          synonyms: [],
          antonyms: [],
        );
        final favoriteWord2 = Word(
          id: 2,
          english: 'favorite2',
          pronunciation: '[favorite2]',
          partOfSpeech: 'noun',
          meanings: ['즐겨찾기2'],
          examples: [],
          synonyms: [],
          antonyms: [],
        );

        when(mockRepository.loadWords()).thenAnswer((_) async => [favoriteWord1, favoriteWord2]);
        when(mockProgressService.getMemorizedWordIds())
            .thenAnswer((_) async => <String>[]);
        when(mockProgressService.calculatePercentage(any))
            .thenAnswer((_) async => 0.0);
        when(mockFavoriteService.getFavoriteWordIds())
            .thenAnswer((_) async => ['1', '2']);

        // act
        await provider.loadWords();
        final favoriteWords = provider.favoriteWords;

        // assert
        expect(favoriteWords.length, 2);
        expect(favoriteWords[0].english, 'favorite1');
        expect(favoriteWords[1].english, 'favorite2');
      });

      test('즐겨찾기 상태 변경 시 notifyListeners()가 호출되어야 함', () async {
        // arrange
        final sampleWord = Word(
          id: 1,
          english: 'test',
          pronunciation: '[test]',
          partOfSpeech: 'noun',
          meanings: ['테스트'],
          examples: [],
          synonyms: [],
          antonyms: [],
        );

        when(mockRepository.loadWords()).thenAnswer((_) async => [sampleWord]);
        when(mockProgressService.getMemorizedWordIds())
            .thenAnswer((_) async => <String>[]);
        when(mockProgressService.calculatePercentage(any))
            .thenAnswer((_) async => 0.0);

        // act & assert - notifyListeners가 호출되는지 확인
        await provider.loadWords();

        // notifyListeners 호출 확인
        var listenerCalled = false;
        provider.addListener(() {
          listenerCalled = true;
        });

        when(mockFavoriteService.toggleFavorite('1'))
            .thenAnswer((_) async => true);

        await provider.toggleFavorite('1');

        expect(listenerCalled, isTrue);
      });
    });
  });
}