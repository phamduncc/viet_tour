class Itinerary {
  final int id;
  final String title;
  final int? provinceId;
  final int days;
  final DateTime createdAt;
  final DateTime updatedAt;

  const Itinerary({
    required this.id,
    required this.title,
    required this.provinceId,
    required this.days,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Itinerary.fromMap(Map<String, Object?> map) {
    return Itinerary(
      id: map['id'] as int,
      title: map['title'] as String,
      provinceId: map['provinceId'] as int?,
      days: map['days'] as int,
      createdAt: DateTime.fromMillisecondsSinceEpoch(map['createdAt'] as int),
      updatedAt: DateTime.fromMillisecondsSinceEpoch(map['updatedAt'] as int),
    );
  }
}

class ItineraryItemView {
  final int id;
  final int itineraryId;
  final int day;
  final int position;
  final int placeId;
  final String note;

  final String placeName;
  final String provinceName;
  final String thumbnailAsset;
  final String category;

  const ItineraryItemView({
    required this.id,
    required this.itineraryId,
    required this.day,
    required this.position,
    required this.placeId,
    required this.note,
    required this.placeName,
    required this.provinceName,
    required this.thumbnailAsset,
    required this.category,
  });

  factory ItineraryItemView.fromJoinedMap(Map<String, Object?> map) {
    return ItineraryItemView(
      id: map['id'] as int,
      itineraryId: map['itineraryId'] as int,
      day: map['day'] as int,
      position: map['position'] as int,
      placeId: map['placeId'] as int,
      note: (map['note'] as String?) ?? '',
      placeName: (map['placeName'] as String?) ?? '',
      provinceName: (map['provinceName'] as String?) ?? '',
      thumbnailAsset: (map['thumbnailAsset'] as String?) ?? 'assets/svg/vietnam_map.jpg',
      category: (map['category'] as String?) ?? '',
    );
  }
}
