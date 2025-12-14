import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/province_provider.dart';
import '../widgets/asset_media.dart';
import 'daily_place_screen.dart';
import 'favorites_screen.dart';
import 'places_screen.dart';
import 'quiz_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provinceProvider = context.watch<ProvinceProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('VietTour Guide'),
      ),
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
              child: Card(
                margin: EdgeInsets.zero,
                child: Stack(
                  children: [
                    const AspectRatio(
                      aspectRatio: 9 / 12,
                      child: DecoratedBox(
                        decoration: BoxDecoration(color: Color(0xFFF3F4F6)),
                        child: Center(
                          child: AssetMedia(
                            asset: 'assets/svg/vietnam_map.jpg',
                            fit: BoxFit.contain,
                          ),
                        ),
                      ),
                    ),
                    Positioned.fill(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.black54,
                              Colors.transparent,
                              Colors.black54,
                            ],
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      left: 14,
                      right: 14,
                      top: 14,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Khám phá Việt Nam',
                            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w800,
                                ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '63 tỉnh/thành · 100% offline',
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                  color: Colors.white70,
                                ),
                          ),
                        ],
                      ),
                    ),
                    Positioned(
                      left: 12,
                      right: 12,
                      bottom: 12,
                      child: Row(
                        children: [
                          Expanded(
                            child: FilledButton.tonalIcon(
                              onPressed: () {
                                Navigator.of(context).push(
                                  MaterialPageRoute(builder: (_) => const FavoritesScreen()),
                                );
                              },
                              icon: const Icon(Icons.favorite_outline),
                              label: const Text('Yêu thích'),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: FilledButton.icon(
                              onPressed: () {
                                Navigator.of(context).push(
                                  MaterialPageRoute(builder: (_) => const DailyPlaceScreen()),
                                );
                              },
                              icon: const Icon(Icons.auto_awesome),
                              label: const Text('Daily'),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: FilledButton.tonalIcon(
                              onPressed: () {
                                Navigator.of(context).push(
                                  MaterialPageRoute(builder: (_) => const QuizScreen()),
                                );
                              },
                              icon: const Icon(Icons.quiz_outlined),
                              label: const Text('Quiz'),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 4, 12, 10),
              child: TextField(
                onChanged: provinceProvider.setQuery,
                decoration: const InputDecoration(
                  prefixIcon: Icon(Icons.search),
                  hintText: 'Tìm tỉnh/thành...',
                ),
              ),
            ),
          ),
          if (provinceProvider.loading)
            const SliverFillRemaining(
              hasScrollBody: false,
              child: Center(child: CircularProgressIndicator()),
            )
          else
            SliverList.separated(
              itemCount: provinceProvider.provinces.length,
              separatorBuilder: (_, __) => const SizedBox(height: 0),
              itemBuilder: (context, index) {
                final p = provinceProvider.provinces[index];

                return Card(
                  child: ListTile(
                    title: Text(
                      p.name,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    subtitle: p.description.isEmpty ? null : Text(p.description),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => PlacesScreen(province: p),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
          const SliverToBoxAdapter(child: SizedBox(height: 18)),
        ],
      ),
    );
  }
}
