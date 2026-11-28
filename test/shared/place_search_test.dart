import 'package:fastmob/shared/places/place.dart';
import 'package:fastmob/shared/places/place_search.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('DefaultPlaceSearch', () {
    const search = DefaultPlaceSearch();

    test('empty query lists every place of Palmas', () async {
      expect(await search.search(''), Palmas.places);
    });

    test('ignores case and accents', () async {
      final results = await search.search('girassois');
      expect(results.single.id, 'girassois');
      expect((await search.search('AEROPORTO')).single.id, 'airport');
    });

    test('matches the address too', () async {
      final results = await search.search('norte');
      expect(results.map((p) => p.id), containsAll(['uft', 'capim_dourado']));
    });
  });
}
