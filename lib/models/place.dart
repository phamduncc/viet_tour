import 'place_category.dart';

class Place {
  final int id;
  final int provinceId;
  final String provinceName;
  final String name;
  final PlaceCategory category;
  final int popularity;
  final bool suitableFamily;
  final bool suitableBackpacker;
  final bool suitableCheckin;
  final String description;
  final String story;
  final String bestTime;
  final String tips;
  final String cautions;
  final String? mapAsset;
  final String thumbnailAsset;
  final List<String> imageAssets;

  const Place({
    required this.id,
    required this.provinceId,
    required this.provinceName,
    required this.name,
    required this.category,
    required this.popularity,
    required this.suitableFamily,
    required this.suitableBackpacker,
    required this.suitableCheckin,
    required this.description,
    required this.story,
    required this.bestTime,
    required this.tips,
    required this.cautions,
    required this.mapAsset,
    required this.thumbnailAsset,
    required this.imageAssets,
  });

  factory Place.fromJoinedMap(Map<String, Object?> map, List<String> images) {
    final categoryRaw = (map['category'] as String?) ?? PlaceCategory.nature.name;
    return Place(
      id: map['id'] as int,
      provinceId: map['provinceId'] as int,
      provinceName: (map['provinceName'] as String?) ?? '',
      name: map['name'] as String,
      category: PlaceCategoryUi.tryParse(categoryRaw) ?? PlaceCategory.nature,
      popularity: (map['popularity'] as int?) ?? 3,
      suitableFamily: ((map['suitableFamily'] as int?) ?? 0) == 1,
      suitableBackpacker: ((map['suitableBackpacker'] as int?) ?? 0) == 1,
      suitableCheckin: ((map['suitableCheckin'] as int?) ?? 0) == 1,
      description: (map['description'] as String?) ?? '',
      story: (map['story'] as String?) ?? '',
      bestTime: (map['bestTime'] as String?) ?? '',
      tips: (map['tips'] as String?) ?? '',
      cautions: (map['cautions'] as String?) ?? '',
      mapAsset: map['mapAsset'] as String?,
      thumbnailAsset: (map['thumbnailAsset'] as String?) ?? 'assets/svg/vietnam_map.jpg',
      imageAssets: images.isEmpty ? const ['assets/svg/vietnam_map.jpg'] : images,
    );
  }
}
