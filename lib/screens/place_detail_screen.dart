import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/journal_repository.dart';
import '../data/place_repository.dart';
import '../models/place_category.dart';
import '../models/place.dart';
import '../models/visit.dart';
import '../providers/favorites_provider.dart';
import '../providers/journal_provider.dart';
import '../widgets/asset_media.dart';

class PlaceDetailScreen extends StatefulWidget {
  final int placeId;

  const PlaceDetailScreen({super.key, required this.placeId});

  @override
  State<PlaceDetailScreen> createState() => _PlaceDetailScreenState();
}

class _PlaceDetailScreenState extends State<PlaceDetailScreen> {
  Future<Place?>? _future;
  Future<Visit?>? _visitFuture;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _future ??= context.read<PlaceRepository>().getById(widget.placeId);
    _visitFuture ??= context.read<JournalRepository>().getVisit(widget.placeId);
  }

  String _fmtDate(DateTime d) {
    final dd = d.day.toString().padLeft(2, '0');
    final mm = d.month.toString().padLeft(2, '0');
    final yy = d.year.toString().padLeft(4, '0');
    return '$dd/$mm/$yy';
  }

  Future<void> _reloadVisit() async {
    setState(() {
      _visitFuture = context.read<JournalRepository>().getVisit(widget.placeId);
    });
  }

  Future<void> _editVisit(Visit? current) async {
    final controller = TextEditingController(text: current?.note ?? '');
    var date = current?.visitedAt ?? DateTime.now();

    final ok = await showDialog<bool>(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setLocalState) {
            return AlertDialog(
              title: Text(current == null ? 'Đánh dấu đã đến' : 'Cập nhật nhật ký'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      Expanded(child: Text('Ngày: ${_fmtDate(date)}')),
                      TextButton(
                        onPressed: () async {
                          final picked = await showDatePicker(
                            context: context,
                            initialDate: date,
                            firstDate: DateTime(2000),
                            lastDate: DateTime.now().add(const Duration(days: 365)),
                          );
                          if (picked == null) return;
                          setLocalState(() => date = picked);
                        },
                        child: const Text('Chọn ngày'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: controller,
                    maxLines: 5,
                    decoration: const InputDecoration(
                      labelText: 'Ghi chú',
                      hintText: 'VD: Nên đi buổi sáng, mua vé online... ',
                    ),
                  ),
                ],
              ),
              actions: [
                TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Hủy')),
                FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Lưu')),
              ],
            );
          },
        );
      },
    );

    if (ok != true) return;

    await context.read<JournalProvider>().upsert(
          placeId: widget.placeId,
          visitedAt: date,
          note: controller.text,
        );
    await _reloadVisit();
  }

  Future<void> _removeVisit() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Bỏ đánh dấu đã đến?'),
          content: const Text('Địa điểm sẽ bị xóa khỏi Nhật ký.'),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Hủy')),
            FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Xóa')),
          ],
        );
      },
    );
    if (ok != true) return;

    await context.read<JournalProvider>().delete(widget.placeId);
    await _reloadVisit();
  }

  @override
  Widget build(BuildContext context) {
    final favorites = context.watch<FavoritesProvider>();

    return FutureBuilder<Place?>(
      future: _future,
      builder: (context, snapshot) {
        final place = snapshot.data;

        return Scaffold(
          appBar: AppBar(
            title: Text(place?.name ?? 'Chi tiết'),
            actions: [
              if (place != null)
                IconButton(
                  onPressed: () => favorites.toggle(place.id),
                  icon: Icon(
                    favorites.isFavorite(place.id) ? Icons.favorite : Icons.favorite_border,
                  ),
                  tooltip: 'Yêu thích',
                ),
            ],
          ),
          body: snapshot.connectionState != ConnectionState.done
              ? const Center(child: CircularProgressIndicator())
              : place == null
                  ? const Center(child: Text('Không tìm thấy địa điểm.'))
                  : ListView(
                      children: [
                        _Gallery(images: place.imageAssets),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          child: FutureBuilder<Visit?>(
                            future: _visitFuture,
                            builder: (context, vSnap) {
                              final visit = vSnap.data;
                              final visited = visit != null;
                              return Card(
                                child: Padding(
                                  padding: const EdgeInsets.all(12),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Expanded(
                                            child: Text(
                                              visited ? '✅ Đã đến' : '📌 Chưa đánh dấu đã đến',
                                              style: Theme.of(context)
                                                  .textTheme
                                                  .titleMedium
                                                  ?.copyWith(fontWeight: FontWeight.w800),
                                            ),
                                          ),
                                          if (visited)
                                            Text(
                                              _fmtDate(visit.visitedAt),
                                              style: Theme.of(context).textTheme.labelMedium,
                                            ),
                                        ],
                                      ),
                                      const SizedBox(height: 8),
                                      if (visited && visit.note.trim().isNotEmpty)
                                        Text(
                                          visit.note,
                                          style: Theme.of(context).textTheme.bodyMedium,
                                        )
                                      else
                                        Text(
                                          'Ghi lại cảm nhận, kinh nghiệm, chi phí, thời điểm đẹp nhất…',
                                          style: Theme.of(context).textTheme.bodySmall,
                                        ),
                                      const SizedBox(height: 12),
                                      Row(
                                        children: [
                                          Expanded(
                                            child: FilledButton.icon(
                                              onPressed: () => _editVisit(visit),
                                              icon: Icon(visited ? Icons.edit_note : Icons.check_circle_outline),
                                              label: Text(visited ? 'Sửa ghi chú' : 'Đánh dấu đã đến'),
                                            ),
                                          ),
                                          if (visited) ...[
                                            const SizedBox(width: 10),
                                            Expanded(
                                              child: FilledButton.tonalIcon(
                                                onPressed: _removeVisit,
                                                icon: const Icon(Icons.delete_outline),
                                                label: const Text('Bỏ đánh dấu'),
                                              ),
                                            ),
                                          ],
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.all(12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                place.name,
                                style: Theme.of(context).textTheme.headlineSmall,
                              ),
                              const SizedBox(height: 6),
                              Text(
                                '${place.category.iconText} ${place.category.label}  ·  ${place.provinceName}',
                                style: Theme.of(context).textTheme.bodyMedium,
                              ),
                              const SizedBox(height: 12),
                              _SectionCard(title: '📝 Mô tả chi tiết', body: place.description),
                              _SectionCard(title: '📖 Lịch sử – câu chuyện', body: place.story),
                              _SectionCard(title: '⏰ Thời gian tham quan lý tưởng', body: place.bestTime),
                              _SectionCard(title: '🎒 Kinh nghiệm du lịch', body: place.tips),
                              _SectionCard(title: '⚠️ Lưu ý quan trọng', body: place.cautions),
                              if (place.mapAsset != null) ...[
                                const SizedBox(height: 8),
                                Text(
                                  '📍 Bản đồ đơn giản (offline)',
                                  style: Theme.of(context).textTheme.titleMedium,
                                ),
                                const SizedBox(height: 8),
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(16),
                                  child: AspectRatio(
                                    aspectRatio: 16 / 9,
                                    child: AssetMedia(
                                      asset: place.mapAsset!,
                                      fit: BoxFit.contain,
                                    ),
                                  ),
                                ),
                              ],
                              const SizedBox(height: 24),
                            ],
                          ),
                        ),
                      ],
                    ),
        );
      },
    );
  }
}

class _Gallery extends StatelessWidget {
  final List<String> images;

  const _Gallery({required this.images});

  @override
  Widget build(BuildContext context) {
    final list = images.isEmpty ? const ['assets/svg/vietnam_map.jpg'] : images;

    return _PagedGallery(list: list);
  }
}

class _PagedGallery extends StatefulWidget {
  final List<String> list;

  const _PagedGallery({required this.list});

  @override
  State<_PagedGallery> createState() => _PagedGalleryState();
}

class _PagedGalleryState extends State<_PagedGallery> {
  final PageController _controller = PageController();
  int _index = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: Stack(
          children: [
            AspectRatio(
              aspectRatio: 16 / 9,
              child: PageView.builder(
                controller: _controller,
                itemCount: widget.list.length,
                onPageChanged: (i) => setState(() => _index = i),
                itemBuilder: (context, i) {
                  return AssetMedia(asset: widget.list[i], fit: BoxFit.cover);
                },
              ),
            ),
            Positioned(
              left: 12,
              right: 12,
              bottom: 10,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (var i = 0; i < widget.list.length; i++)
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      width: i == _index ? 18 : 7,
                      height: 7,
                      margin: const EdgeInsets.symmetric(horizontal: 3),
                      decoration: BoxDecoration(
                        color: i == _index ? Colors.white : Colors.white70,
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  final String title;
  final String body;

  const _SectionCard({required this.title, required this.body});

  @override
  Widget build(BuildContext context) {
    if (body.trim().isEmpty) return const SizedBox.shrink();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
            const SizedBox(height: 6),
            Text(body, style: Theme.of(context).textTheme.bodyMedium),
          ],
        ),
      ),
    );
  }
}
