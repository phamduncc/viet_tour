import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/place_repository.dart';
import '../models/place.dart';
import '../widgets/asset_media.dart';

class PlacePickerScreen extends StatefulWidget {
  final int? provinceId;

  const PlacePickerScreen({super.key, this.provinceId});

  @override
  State<PlacePickerScreen> createState() => _PlacePickerScreenState();
}

class _PlacePickerScreenState extends State<PlacePickerScreen> {
  final TextEditingController _controller = TextEditingController();
  Future<List<Place>>? _future;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _future ??= _search();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<List<Place>> _search() {
    final repo = context.read<PlaceRepository>();
    return repo.searchAll(query: _controller.text, provinceId: widget.provinceId);
  }

  void _triggerSearch() {
    setState(() {
      _future = _search();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Chọn địa điểm')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
            child: TextField(
              controller: _controller,
              onChanged: (_) => _triggerSearch(),
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search),
                hintText: 'Tìm địa điểm...',
              ),
            ),
          ),
          Expanded(
            child: FutureBuilder<List<Place>>(
              future: _future,
              builder: (context, snapshot) {
                if (snapshot.connectionState != ConnectionState.done) {
                  return const Center(child: CircularProgressIndicator());
                }
                final items = snapshot.data ?? const <Place>[];
                if (items.isEmpty) {
                  return const Center(child: Text('Không tìm thấy địa điểm.'));
                }

                return ListView.builder(
                  itemCount: items.length,
                  itemBuilder: (context, index) {
                    final p = items[index];
                    return Card(
                      child: ListTile(
                        leading: ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: SizedBox(
                            width: 54,
                            height: 54,
                            child: AssetMedia(asset: p.thumbnailAsset, fit: BoxFit.cover),
                          ),
                        ),
                        title: Text(p.name, maxLines: 1, overflow: TextOverflow.ellipsis),
                        subtitle: Text(p.provinceName, maxLines: 1, overflow: TextOverflow.ellipsis),
                        trailing: const Icon(Icons.add_circle_outline),
                        onTap: () => Navigator.of(context).pop(p),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
