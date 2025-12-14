class Province {
  final int id;
  final String name;
  final String description;
  final String? imageAsset;

  const Province({
    required this.id,
    required this.name,
    required this.description,
    this.imageAsset,
  });

  factory Province.fromMap(Map<String, Object?> map) {
    return Province(
      id: map['id'] as int,
      name: map['name'] as String,
      description: (map['description'] as String?) ?? '',
      imageAsset: map['imageAsset'] as String?,
    );
  }

  Map<String, Object?> toMap() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'imageAsset': imageAsset,
    };
  }
}
