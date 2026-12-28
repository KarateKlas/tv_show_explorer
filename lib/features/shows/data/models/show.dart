import 'package:equatable/equatable.dart';

class Show extends Equatable {
  const Show({
    required this.id,
    required this.name,
    this.summary,
    this.genres = const [],
    this.rating,
    this.premiered,
    this.status,
    this.mediumImageUrl,
    this.originalImageUrl,
  });

  factory Show.fromJson(Map<String, dynamic> json) {
    final ratingMap = json['rating'] as Map<String, dynamic>?;
    final imageMap = json['image'] as Map<String, dynamic>?;
    final cleanedSummary = _stripHtml(json['summary'] as String?);

    return Show(
      id: json['id'] as int,
      name: (json['name'] as String?) ?? 'Untitled',
      summary: cleanedSummary.isEmpty ? null : cleanedSummary,
      genres: (json['genres'] as List<dynamic>?)
              ?.whereType<String>()
              .toList() ??
          const [],
      rating: (ratingMap?['average'] as num?)?.toDouble(),
      premiered: json['premiered'] as String?,
      status: json['status'] as String?,
      mediumImageUrl: imageMap?['medium'] as String?,
      originalImageUrl: imageMap?['original'] as String?,
    );
  }

  final int id;
  final String name;
  final String? summary;
  final List<String> genres;
  final double? rating;
  final String? premiered;
  final String? status;
  final String? mediumImageUrl;
  final String? originalImageUrl;

  @override
  List<Object?> get props => [
        id,
        name,
        summary,
        genres,
        rating,
        premiered,
        status,
        mediumImageUrl,
        originalImageUrl,
      ];
}

String _stripHtml(String? html) {
  if (html == null || html.trim().isEmpty) return '';

  return html
      .replaceAll(RegExp(r'<[^>]*>'), '')
      .replaceAll('&nbsp;', ' ')
      .replaceAll('&amp;', '&')
      .replaceAll('&quot;', '"')
      .replaceAll('&#39;', "'")
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();
}
