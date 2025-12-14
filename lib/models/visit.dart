class Visit {
  final int placeId;
  final DateTime visitedAt;
  final String note;

  const Visit({
    required this.placeId,
    required this.visitedAt,
    required this.note,
  });

  factory Visit.fromMap(Map<String, Object?> map) {
    return Visit(
      placeId: map['placeId'] as int,
      visitedAt: DateTime.fromMillisecondsSinceEpoch(map['visitedAt'] as int),
      note: (map['note'] as String?) ?? '',
    );
  }
}

class VisitView {
  final Visit visit;
  final String placeName;
  final String provinceName;
  final String thumbnailAsset;

  const VisitView({
    required this.visit,
    required this.placeName,
    required this.provinceName,
    required this.thumbnailAsset,
  });

  factory VisitView.fromJoinedMap(Map<String, Object?> map) {
    return VisitView(
      visit: Visit.fromMap(map),
      placeName: (map['placeName'] as String?) ?? '',
      provinceName: (map['provinceName'] as String?) ?? '',
      thumbnailAsset: (map['thumbnailAsset'] as String?) ?? 'assets/svg/vietnam_map.jpg',
    );
  }
}
