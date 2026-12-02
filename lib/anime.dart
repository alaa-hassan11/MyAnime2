
class Anime {
  final String id;
  final String name;
  final String desc;
  final String image;
  final String rating;
  final int? episodeCount;

  const Anime({
    required this.id,
    required this.name,
    required this.desc,
    required this.image,
    required this.rating,
    this.episodeCount,
  });

  factory Anime.fromJson(Map<String, dynamic> data) {
    final attributes = data['attributes'] is Map
        ? data['attributes'] as Map
        : <dynamic, dynamic>{};

    final posterImage = attributes['posterImage'] is Map
        ? attributes['posterImage'] as Map
        : <dynamic, dynamic>{};

    final id = data['id']?.toString() ?? 'unknown';

    final title = attributes['canonicalTitle']?.toString().trim();
    final slug = attributes['slug']?.toString().trim();
    final description = attributes['description']?.toString().trim();

    final ratingValue = attributes['averageRating'];
    final imageUrl = posterImage['medium']?.toString();

    final episodes = attributes['episodeCount'];

    return Anime(
      id: id,
      name: title?.isNotEmpty == true
          ? title!
          : (slug?.isNotEmpty == true ? slug! : 'Unknown title'),
      desc: description?.isNotEmpty == true
          ? description!
          : 'No description',
      image: imageUrl?.isNotEmpty == true ? imageUrl! : '',
      rating: ratingValue == null
          ? 'N/A'
          : ratingValue.toString(),
      episodeCount: episodes is num ? episodes.toInt() : null,
    );
  }
}
