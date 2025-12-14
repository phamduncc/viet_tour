import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/place_repository.dart';
import '../models/place.dart';
import '../providers/favorites_provider.dart';
import '../widgets/asset_media.dart';
import 'place_detail_screen.dart';

class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({super.key});

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  Future<List<Place>>? _future;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reload();
  }

  void _reload() {
    final favoriteIds = context.read<FavoritesProvider>().ids;
    final repo = context.read<PlaceRepository>();
    _future = repo.getByIds(favoriteIds);
  }

  @override
  Widget build(BuildContext context) {
    final favorites = context.watch<FavoritesProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Yêu thích')),
      body: FutureBuilder<List<Place>>(
        future: _future,
        builder: (context, snapshot) {
          final items = snapshot.data ?? const <Place>[];

          if (favorites.ids.isEmpty) {
            return const Center(child: Text('Chưa có địa điểm yêu thích.'));
          }

          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          return ListView.builder(
            itemCount: items.length,
            itemBuilder: (context, index) {
              final place = items[index];
              return Card(
                child: ListTile(
                  leading: ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: SizedBox(
                      width: 56,
                      height: 56,
                      child: AssetMedia(asset: place.thumbnailAsset, fit: BoxFit.cover),
                    ),
                  ),
                  title: Text(place.name),
                  subtitle: Text(place.provinceName),
                  trailing: IconButton(
                    icon: const Icon(Icons.favorite),
                    onPressed: () async {
                      await favorites.toggle(place.id);
                      setState(_reload);
                    },
                  ),
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => PlaceDetailScreen(placeId: place.id),
                      ),
                    );
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}
