import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/journal_provider.dart';
import '../widgets/asset_media.dart';
import 'place_detail_screen.dart';

class JournalScreen extends StatefulWidget {
  const JournalScreen({super.key});

  @override
  State<JournalScreen> createState() => _JournalScreenState();
}

class _JournalScreenState extends State<JournalScreen> {
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<JournalProvider>().ensureLoaded();
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<JournalProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Nhật ký đã đến'),
        actions: [
          IconButton(
            onPressed: provider.loading ? null : () => provider.load(),
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: provider.loading
          ? const Center(child: CircularProgressIndicator())
          : provider.visits.isEmpty
              ? const Center(child: Text('Chưa có địa điểm đã đến.'))
              : ListView.builder(
                  itemCount: provider.visits.length,
                  itemBuilder: (context, index) {
                    final v = provider.visits[index];
                    return Card(
                      child: ListTile(
                        leading: ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: SizedBox(
                            width: 56,
                            height: 56,
                            child: AssetMedia(asset: v.thumbnailAsset, fit: BoxFit.cover),
                          ),
                        ),
                        title: Text(v.placeName, maxLines: 1, overflow: TextOverflow.ellipsis),
                        subtitle: Text(
                          '${v.provinceName}\n${v.visit.note}',
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                        ),
                        isThreeLine: true,
                        trailing: IconButton(
                          onPressed: () => provider.delete(v.visit.placeId),
                          icon: const Icon(Icons.delete_outline),
                          tooltip: 'Xóa khỏi nhật ký',
                        ),
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => PlaceDetailScreen(placeId: v.visit.placeId),
                            ),
                          );
                        },
                      ),
                    );
                  },
                ),
    );
  }
}
