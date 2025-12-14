import 'dart:math';

import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:provider/provider.dart';

import '../data/place_repository.dart';
import '../models/place_category.dart';
import '../models/place.dart';
import '../widgets/asset_media.dart';
import 'place_detail_screen.dart';

class DailyPlaceScreen extends StatefulWidget {
  const DailyPlaceScreen({super.key});

  @override
  State<DailyPlaceScreen> createState() => _DailyPlaceScreenState();
}

class _DailyPlaceScreenState extends State<DailyPlaceScreen> {
  Future<Place?>? _future;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _future ??= _loadToday();
  }

  String _todayKey(DateTime d) {
    final y = d.year.toString().padLeft(4, '0');
    final m = d.month.toString().padLeft(2, '0');
    final day = d.day.toString().padLeft(2, '0');
    return '$y-$m-$day';
  }

  Future<Place?> _loadToday() async {
    final repo = context.read<PlaceRepository>();
    final box = await Hive.openBox<dynamic>('daily');

    final today = _todayKey(DateTime.now());
    final savedDate = box.get('date') as String?;
    final savedPlaceId = box.get('placeId') as int?;

    int? placeId;
    if (savedDate == today && savedPlaceId != null) {
      placeId = savedPlaceId;
    } else {
      final ids = await repo.getAllIds();
      if (ids.isEmpty) return null;
      placeId = ids[Random().nextInt(ids.length)];
      await box.put('date', today);
      await box.put('placeId', placeId);
    }

    return repo.getById(placeId);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Mỗi ngày 1 địa điểm')),
      body: FutureBuilder<Place?>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }

          final place = snapshot.data;
          if (place == null) {
            return const Center(child: Text('Chưa có dữ liệu địa điểm.'));
          }

          return ListView(
            padding: const EdgeInsets.all(12),
            children: [
              Card(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ClipRRect(
                      borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
                      child: AspectRatio(
                        aspectRatio: 9 / 12,
                        child: AssetMedia(asset: place.thumbnailAsset, fit: BoxFit.cover),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(place.name, style: Theme.of(context).textTheme.titleLarge),
                          const SizedBox(height: 6),
                          Text('${place.category.iconText} ${place.category.label} · ${place.provinceName}'),
                          const SizedBox(height: 12),
                          Text(
                            place.description,
                            maxLines: 4,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 12),
                          SizedBox(
                            width: double.infinity,
                            child: FilledButton(
                              onPressed: () {
                                Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (_) => PlaceDetailScreen(placeId: place.id),
                                  ),
                                );
                              },
                              child: const Text('Xem chi tiết'),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
