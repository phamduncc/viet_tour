import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/place_category.dart';
import '../models/province.dart';
import '../providers/favorites_provider.dart';
import '../providers/place_provider.dart';
import '../widgets/asset_media.dart';
import 'place_detail_screen.dart';

class PlacesScreen extends StatefulWidget {
  final Province province;

  const PlacesScreen({super.key, required this.province});

  @override
  State<PlacesScreen> createState() => _PlacesScreenState();
}

class _PlacesScreenState extends State<PlacesScreen> {
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<PlaceProvider>().loadForProvince(widget.province.id);
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final placeProvider = context.watch<PlaceProvider>();
    final favorites = context.watch<FavoritesProvider>();

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.province.name),
        actions: [
          IconButton(
            onPressed: () async {
              await placeProvider.resetFilters();
              _searchController.clear();
            },
            icon: const Icon(Icons.refresh),
            tooltip: 'Đặt lại bộ lọc',
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
            child: TextField(
              controller: _searchController,
              onChanged: (v) {
                placeProvider.setQuery(v);
              },
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search),
                hintText: 'Tìm địa điểm / từ khóa (biển, núi, chùa...)',
              ),
            ),
          ),
          _FiltersRow(
            onCategoryChanged: (c) => placeProvider.setCategory(c),
            onMinPopularityChanged: (p) => placeProvider.setMinPopularity(p),
            onFamilyChanged: (v) => placeProvider.setFlags(family: v),
            onBackpackerChanged: (v) => placeProvider.setFlags(backpacker: v),
            onCheckinChanged: (v) => placeProvider.setFlags(checkin: v),
            selectedCategory: placeProvider.filter.category,
            minPopularity: placeProvider.filter.minPopularity,
            family: placeProvider.filter.family ?? false,
            backpacker: placeProvider.filter.backpacker ?? false,
            checkin: placeProvider.filter.checkin ?? false,
          ),
          const SizedBox(height: 6),
          Expanded(
            child: placeProvider.loading
                ? const Center(child: CircularProgressIndicator())
                : placeProvider.places.isEmpty
                    ? const Center(child: Text('Không tìm thấy địa điểm phù hợp.'))
                    : ListView.builder(
                        itemCount: placeProvider.places.length,
                        itemBuilder: (context, index) {
                          final place = placeProvider.places[index];
                          final isFav = favorites.isFavorite(place.id);

                          return Card(
                            child: InkWell(
                              onTap: () {
                                Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (_) => PlaceDetailScreen(placeId: place.id),
                                  ),
                                );
                              },
                              child: Padding(
                                padding: const EdgeInsets.all(12),
                                child: Row(
                                  children: [
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(14),
                                      child: SizedBox(
                                        width: 72,
                                        height: 72,
                                        child: AssetMedia(
                                          asset: place.thumbnailAsset,
                                          fit: BoxFit.cover,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            place.name,
                                            maxLines: 2,
                                            overflow: TextOverflow.ellipsis,
                                            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                                  fontWeight: FontWeight.w800,
                                                ),
                                          ),
                                          const SizedBox(height: 6),
                                          Text(
                                            '${place.category.iconText} ${place.category.label} · ${_stars(place.popularity)}',
                                            style: Theme.of(context).textTheme.bodyMedium,
                                          ),
                                          const SizedBox(height: 6),
                                          Text(
                                            place.description,
                                            maxLines: 2,
                                            overflow: TextOverflow.ellipsis,
                                            style: Theme.of(context).textTheme.bodySmall,
                                          ),
                                        ],
                                      ),
                                    ),
                                    IconButton(
                                      onPressed: () => favorites.toggle(place.id),
                                      icon: Icon(
                                        isFav ? Icons.favorite : Icons.favorite_border,
                                        color: isFav ? Theme.of(context).colorScheme.primary : null,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }

  static String _stars(int value) {
    final v = value.clamp(1, 5);
    return '⭐' * v;
  }
}

class _FiltersRow extends StatelessWidget {
  final PlaceCategory? selectedCategory;
  final int? minPopularity;
  final bool family;
  final bool backpacker;
  final bool checkin;
  final ValueChanged<PlaceCategory?> onCategoryChanged;
  final ValueChanged<int?> onMinPopularityChanged;
  final ValueChanged<bool> onFamilyChanged;
  final ValueChanged<bool> onBackpackerChanged;
  final ValueChanged<bool> onCheckinChanged;

  const _FiltersRow({
    required this.selectedCategory,
    required this.minPopularity,
    required this.family,
    required this.backpacker,
    required this.checkin,
    required this.onCategoryChanged,
    required this.onMinPopularityChanged,
    required this.onFamilyChanged,
    required this.onBackpackerChanged,
    required this.onCheckinChanged,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Row(
        children: [
          Text('Loại hình', style: Theme.of(context).textTheme.labelLarge),
          const SizedBox(width: 8),
          ChoiceChip(
            label: const Text('Tất cả'),
            selected: selectedCategory == null,
            onSelected: (_) => onCategoryChanged(null),
          ),
          const SizedBox(width: 8),
          for (final c in PlaceCategory.values) ...[
            ChoiceChip(
              label: Text('${c.iconText} ${c.label}'),
              selected: selectedCategory == c,
              onSelected: (_) => onCategoryChanged(c),
            ),
            const SizedBox(width: 8),
          ],
          const SizedBox(width: 8),
          Container(
            width: 1,
            height: 28,
            color: colorScheme.outlineVariant,
          ),
          const SizedBox(width: 8),
          Text('Đánh giá', style: Theme.of(context).textTheme.labelLarge),
          const SizedBox(width: 8),
          ChoiceChip(
            label: const Text('Bất kỳ'),
            selected: minPopularity == null,
            onSelected: (_) => onMinPopularityChanged(null),
          ),
          const SizedBox(width: 8),
          ChoiceChip(
            label: const Text('≥ 3⭐'),
            selected: minPopularity == 3,
            onSelected: (_) => onMinPopularityChanged(3),
          ),
          const SizedBox(width: 8),
          ChoiceChip(
            label: const Text('≥ 4⭐'),
            selected: minPopularity == 4,
            onSelected: (_) => onMinPopularityChanged(4),
          ),
          const SizedBox(width: 8),
          ChoiceChip(
            label: const Text('5⭐'),
            selected: minPopularity == 5,
            onSelected: (_) => onMinPopularityChanged(5),
          ),
          const SizedBox(width: 8),
          Container(
            width: 1,
            height: 28,
            color: colorScheme.outlineVariant,
          ),
          const SizedBox(width: 8),
          FilterChip(
            label: const Text('Gia đình'),
            selected: family,
            onSelected: onFamilyChanged,
          ),
          const SizedBox(width: 8),
          FilterChip(
            label: const Text('Phượt'),
            selected: backpacker,
            onSelected: onBackpackerChanged,
          ),
          const SizedBox(width: 8),
          FilterChip(
            label: const Text('Check-in'),
            selected: checkin,
            onSelected: onCheckinChanged,
          ),
        ],
      ),
    );
  }
}
