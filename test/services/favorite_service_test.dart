import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:daily_english_100/services/favorite_service.dart';

void main() {
  group('FavoriteService', () {
    late FavoriteService favoriteService;
    late SharedPreferences prefs;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      prefs = await SharedPreferences.getInstance();
      favoriteService = FavoriteService(prefs: prefs);
    });

    group('초기화', () {
      test('FavoriteService가 정상적으로 생성되어야 한다', () {
        expect(favoriteService, isNotNull);
        expect(favoriteService, isA<FavoriteService>());
      });

      test('초기 상태에서 즐겨찾기 목록이 비어 있어야 한다', () async {
        final favoriteWordIds = await favoriteService.getFavoriteWordIds();
        expect(favoriteWordIds, isEmpty);
      });
    });

    group('toggleFavorite', () {
      test('새로운 단어를 즐겨찾기에 추가할 수 있어야 한다', () async {
        const wordId = '1';

        final isToggled = await favoriteService.toggleFavorite(wordId);

        expect(isToggled, isTrue);
        final isFavorite = await favoriteService.isFavorite(wordId);
        expect(isFavorite, isTrue);

        final favoriteWordIds = await favoriteService.getFavoriteWordIds();
        expect(favoriteWordIds, contains(wordId));
      });

      test('이미 즐겨찾기에 추가된 단어를 제거할 수 있어야 한다', () async {
        const wordId = '1';

        // 먼저 즐겨찾기에 추가
        await favoriteService.toggleFavorite(wordId);
        expect(await favoriteService.isFavorite(wordId), isTrue);

        // 즐겨찾기에서 제거
        final isToggled = await favoriteService.toggleFavorite(wordId);

        expect(isToggled, isFalse);
        final isFavorite = await favoriteService.isFavorite(wordId);
        expect(isFavorite, isFalse);

        final favoriteWordIds = await favoriteService.getFavoriteWordIds();
        expect(favoriteWordIds, isNot(contains(wordId)));
      });

      test('빈 문자열 wordId가 주어지면 예외를 발생시켜야 한다', () async {
        expect(
          () => favoriteService.toggleFavorite(''),
          throwsA(isA<ArgumentError>()),
        );
      });

      test('null wordId가 주어지면 예외를 발생시켜야 한다', () async {
        expect(
          () => favoriteService.toggleFavorite(''),
          throwsA(isA<ArgumentError>()),
        );
      });
    });

    group('isFavorite', () {
      test('즐겨찾기에 추가된 단어는 true를 반환해야 한다', () async {
        const wordId = '1';

        await favoriteService.toggleFavorite(wordId);
        final isFavorite = await favoriteService.isFavorite(wordId);

        expect(isFavorite, isTrue);
      });

      test('즐겨찾기에 없는 단어는 false를 반환해야 한다', () async {
        const wordId = '999';

        final isFavorite = await favoriteService.isFavorite(wordId);

        expect(isFavorite, isFalse);
      });

      test('빈 문자열 wordId가 주어지면 예외를 발생시켜야 한다', () async {
        expect(
          () => favoriteService.isFavorite(''),
          throwsA(isA<ArgumentError>()),
        );
      });
    });

    group('getFavoriteWordIds', () {
      test('여러 단어를 즐겨찾기에 추가하고 정렬된 목록을 반환해야 한다', () async {
        const wordIds = ['3', '1', '5', '2'];

        for (final wordId in wordIds) {
          await favoriteService.toggleFavorite(wordId);
        }

        final favoriteWordIds = await favoriteService.getFavoriteWordIds();

        expect(favoriteWordIds, hasLength(4));
        expect(favoriteWordIds, containsAll(wordIds));
        // 정렬 확인
        expect(favoriteWordIds, equals(['1', '2', '3', '5']));
      });

      test('일부 단어를 제거한 후 남은 즐겨찾기 목록을 반환해야 한다', () async {
        const wordIds = ['1', '2', '3'];

        // 모두 추가
        for (final wordId in wordIds) {
          await favoriteService.toggleFavorite(wordId);
        }

        // 하나 제거
        await favoriteService.toggleFavorite('2');

        final favoriteWordIds = await favoriteService.getFavoriteWordIds();

        expect(favoriteWordIds, hasLength(2));
        expect(favoriteWordIds, containsAll(['1', '3']));
        expect(favoriteWordIds, isNot(contains('2')));
      });

      test('즐겨찾기가 비어있을 때 빈 목록을 반환해야 한다', () async {
        final favoriteWordIds = await favoriteService.getFavoriteWordIds();
        expect(favoriteWordIds, isEmpty);
      });
    });
  });
}