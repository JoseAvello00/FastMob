/// The passenger's rating of a completed ride (`POST /rides/{id}/rating`).
class RideRating {
  /// [comment] is trimmed; an empty comment becomes null.
  RideRating({required this.stars, String? comment})
    : assert(stars >= minStars && stars <= maxStars),
      comment = _clean(comment);

  static const minStars = 1;
  static const maxStars = 5;
  static const maxCommentLength = 280;

  final int stars;
  final String? comment;

  static String? _clean(String? text) {
    final trimmed = text?.trim() ?? '';
    if (trimmed.isEmpty) return null;
    return trimmed.length > maxCommentLength
        ? trimmed.substring(0, maxCommentLength)
        : trimmed;
  }

  Map<String, Object> toJson() => {'stars': stars, 'comment': ?comment};
}

/// Outcome of rating a ride. A [RideService] never throws.
sealed class RatingResult {
  const RatingResult();
}

final class RatingSent extends RatingResult {
  const RatingSent();
}

final class RatingFailure extends RatingResult {
  const RatingFailure(this.message);

  final String message;
}
