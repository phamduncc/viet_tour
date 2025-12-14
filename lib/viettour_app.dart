import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/app_theme.dart';
import 'data/app_database.dart';
import 'data/itinerary_repository.dart';
import 'data/journal_repository.dart';
import 'data/place_repository.dart';
import 'data/province_repository.dart';
import 'providers/favorites_provider.dart';
import 'providers/itinerary_provider.dart';
import 'providers/journal_provider.dart';
import 'providers/place_provider.dart';
import 'providers/province_provider.dart';
import 'screens/main_shell.dart';

class VietTourApp extends StatefulWidget {
  const VietTourApp({super.key});

  @override
  State<VietTourApp> createState() => _VietTourAppState();
}

class _VietTourAppState extends State<VietTourApp> {
  late final Future<void> _initFuture;

  @override
  void initState() {
    super.initState();
    _initFuture = AppDatabase.instance.init();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<void>(
      future: _initFuture,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return MaterialApp(
            title: 'VietTour Guide',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.lightTheme,
            home: Scaffold(
              appBar: AppBar(title: const Text('VietTour Guide')),
              body: Padding(
                padding: const EdgeInsets.all(16),
                child: Text('Lỗi khởi tạo dữ liệu offline: ${snapshot.error}'),
              ),
            ),
          );
        }

        if (snapshot.connectionState != ConnectionState.done) {
          return MaterialApp(
            title: 'VietTour Guide',
            theme: AppTheme.lightTheme,
            home: const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            ),
          );
        }

        final provinceRepository = ProvinceRepository(AppDatabase.instance);
        final placeRepository = PlaceRepository(AppDatabase.instance);
        final itineraryRepository = ItineraryRepository(AppDatabase.instance);
        final journalRepository = JournalRepository(AppDatabase.instance);

        return MultiProvider(
          providers: [
            Provider<ProvinceRepository>.value(value: provinceRepository),
            Provider<PlaceRepository>.value(value: placeRepository),
            Provider<ItineraryRepository>.value(value: itineraryRepository),
            Provider<JournalRepository>.value(value: journalRepository),
            ChangeNotifierProvider(create: (_) => FavoritesProvider()..load()),
            ChangeNotifierProvider(
              create: (_) => ProvinceProvider(provinceRepository)..load(),
            ),
            ChangeNotifierProvider(
              create: (_) => PlaceProvider(placeRepository),
            ),
            ChangeNotifierProvider(
              create: (_) => ItineraryProvider(itineraryRepository),
            ),
            ChangeNotifierProvider(
              create: (_) => JournalProvider(journalRepository),
            ),
          ],
          child: MaterialApp(
            title: 'VietTour Guide',
            theme: AppTheme.lightTheme,
            home: const MainShell(),
          ),
        );
      },
    );
  }
}
