import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/itinerary_repository.dart';
import '../models/itinerary.dart';
import '../models/place.dart';
import 'place_picker_screen.dart';

class ItineraryEditorScreen extends StatefulWidget {
  final int itineraryId;

  const ItineraryEditorScreen({super.key, required this.itineraryId});

  @override
  State<ItineraryEditorScreen> createState() => _ItineraryEditorScreenState();
}

class _ItineraryEditorScreenState extends State<ItineraryEditorScreen> {
  Future<Itinerary?>? _itFuture;
  Future<List<ItineraryItemView>>? _itemsFuture;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reload();
  }

  void _reload() {
    final repo = context.read<ItineraryRepository>();
    _itFuture = repo.getById(widget.itineraryId);
    _itemsFuture = repo.getItems(widget.itineraryId);
  }

  Future<void> _addPlace(int day, int? provinceId) async {
    final Place? picked = await Navigator.of(context).push<Place>(
      MaterialPageRoute(builder: (_) => PlacePickerScreen(provinceId: provinceId)),
    );
    if (picked == null) return;

    final repo = context.read<ItineraryRepository>();
    await repo.addPlace(itineraryId: widget.itineraryId, day: day, placeId: picked.id);
    setState(_reload);
  }

  Future<void> _editNote(ItineraryItemView item) async {
    final controller = TextEditingController(text: item.note);
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Ghi chú'),
          content: TextField(
            controller: controller,
            maxLines: 5,
            decoration: const InputDecoration(hintText: 'Thêm ghi chú cho địa điểm...'),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Hủy')),
            FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Lưu')),
          ],
        );
      },
    );

    if (ok != true) return;

    final repo = context.read<ItineraryRepository>();
    await repo.updateItemNote(itemId: item.id, itineraryId: widget.itineraryId, note: controller.text);
    setState(_reload);
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Itinerary?>(
      future: _itFuture,
      builder: (context, itSnap) {
        final itinerary = itSnap.data;

        return Scaffold(
          appBar: AppBar(
            title: Text(itinerary?.title ?? 'Lịch trình'),
          ),
          body: FutureBuilder<List<ItineraryItemView>>(
            future: _itemsFuture,
            builder: (context, snapshot) {
              if (snapshot.connectionState != ConnectionState.done) {
                return const Center(child: CircularProgressIndicator());
              }

              final items = snapshot.data ?? const <ItineraryItemView>[];
              if (itinerary == null) {
                return const Center(child: Text('Không tìm thấy lịch trình.'));
              }

              return DefaultTabController(
                length: itinerary.days,
                child: Column(
                  children: [
                    TabBar(
                      isScrollable: true,
                      tabs: [
                        for (var d = 1; d <= itinerary.days; d++) Tab(text: 'Ngày $d'),
                      ],
                    ),
                    Expanded(
                      child: TabBarView(
                        children: [
                          for (var d = 1; d <= itinerary.days; d++)
                            _DayEditor(
                              day: d,
                              allItems: items,
                              onAdd: () => _addPlace(d, itinerary.provinceId),
                              onEditNote: _editNote,
                              onRemove: (itemId) async {
                                final repo = context.read<ItineraryRepository>();
                                await repo.removeItem(itemId, widget.itineraryId, d);
                                setState(_reload);
                              },
                              onReorder: (orderedIds) async {
                                final repo = context.read<ItineraryRepository>();
                                await repo.reorderDay(
                                  itineraryId: widget.itineraryId,
                                  day: d,
                                  orderedItemIds: orderedIds,
                                );
                                setState(_reload);
                              },
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        );
      },
    );
  }
}

class _DayEditor extends StatelessWidget {
  final int day;
  final List<ItineraryItemView> allItems;
  final VoidCallback onAdd;
  final ValueChanged<ItineraryItemView> onEditNote;
  final ValueChanged<int> onRemove;
  final ValueChanged<List<int>> onReorder;

  const _DayEditor({
    required this.day,
    required this.allItems,
    required this.onAdd,
    required this.onEditNote,
    required this.onRemove,
    required this.onReorder,
  });

  @override
  Widget build(BuildContext context) {
    final dayItems = allItems.where((e) => e.day == day).toList(growable: true);

    return ListView(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 80),
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Ngày $day',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
              ),
            ),
            FilledButton.icon(
              onPressed: onAdd,
              icon: const Icon(Icons.add),
              label: const Text('Thêm địa điểm'),
            ),
          ],
        ),
        const SizedBox(height: 10),
        if (dayItems.isEmpty)
          const Card(
            child: Padding(
              padding: EdgeInsets.all(12),
              child: Text('Chưa có địa điểm cho ngày này. Hãy bấm “Thêm địa điểm”.'),
            ),
          )
        else
          ReorderableListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: dayItems.length,
            onReorder: (oldIndex, newIndex) {
              if (newIndex > oldIndex) newIndex -= 1;
              final item = dayItems.removeAt(oldIndex);
              dayItems.insert(newIndex, item);
              onReorder(dayItems.map((e) => e.id).toList(growable: false));
            },
            itemBuilder: (context, index) {
              final item = dayItems[index];
              return Card(
                key: ValueKey(item.id),
                child: ListTile(
                  title: Text(item.placeName, maxLines: 1, overflow: TextOverflow.ellipsis),
                  subtitle: Text(
                    item.note.isEmpty ? item.provinceName : '${item.provinceName} · ${item.note}',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  leading: ReorderableDragStartListener(
                    index: index,
                    child: const Icon(Icons.drag_handle),
                  ),
                  trailing: PopupMenuButton<String>(
                    onSelected: (v) {
                      if (v == 'note') onEditNote(item);
                      if (v == 'remove') onRemove(item.id);
                    },
                    itemBuilder: (context) => const [
                      PopupMenuItem(value: 'note', child: Text('Ghi chú')),
                      PopupMenuItem(value: 'remove', child: Text('Xóa')),
                    ],
                  ),
                ),
              );
            },
          ),
      ],
    );
  }
}
