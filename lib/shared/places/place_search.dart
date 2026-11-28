import 'place.dart';

/// Finds places by text. Strategy: the local catalog today; a geocoder such
/// as Nominatim (free, OpenStreetMap) later, without touching the scenes.
abstract interface class PlaceSearch {
  Future<List<Place>> search(String query);
}

/// Searches the [Palmas.places] catalog, ignoring case and accents.
class DefaultPlaceSearch implements PlaceSearch {
  const DefaultPlaceSearch();

  static String normalize(String value) {
    const from = 'áàâãäéèêëíìîïóòôõöúùûüç';
    const to = 'aaaaaeeeeiiiiooooouuuuc';
    final lower = value.toLowerCase().trim();
    final buffer = StringBuffer();
    for (final char in lower.split('')) {
      final index = from.indexOf(char);
      buffer.write(index == -1 ? char : to[index]);
    }
    return buffer.toString();
  }

  @override
  Future<List<Place>> search(String query) async {
    final q = normalize(query);
    if (q.isEmpty) return Palmas.places;
    return [
      for (final place in Palmas.places)
        if (normalize(place.name).contains(q) ||
            normalize(place.address).contains(q))
          place,
    ];
  }
}
