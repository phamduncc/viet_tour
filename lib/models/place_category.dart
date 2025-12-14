enum PlaceCategory {
  nature,
  historical,
  sea,
  spiritual,
  entertainment,
}

extension PlaceCategoryUi on PlaceCategory {
  String get label {
    return switch (this) {
      PlaceCategory.nature => 'Thiên nhiên',
      PlaceCategory.historical => 'Di tích lịch sử',
      PlaceCategory.sea => 'Biển – đảo',
      PlaceCategory.spiritual => 'Tâm linh',
      PlaceCategory.entertainment => 'Vui chơi – giải trí',
    };
  }

  String get iconText {
    return switch (this) {
      PlaceCategory.nature => '🏞️',
      PlaceCategory.historical => '🏛️',
      PlaceCategory.sea => '🏖️',
      PlaceCategory.spiritual => '🙏',
      PlaceCategory.entertainment => '🎡',
    };
  }

  static PlaceCategory? tryParse(String raw) {
    for (final v in PlaceCategory.values) {
      if (v.name == raw) return v;
    }
    return null;
  }
}
