import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/itinerary_provider.dart';
import 'itinerary_editor_screen.dart';

class ItinerariesScreen extends StatefulWidget {
  const ItinerariesScreen({super.key});

  @override
  State<ItinerariesScreen> createState() => _ItinerariesScreenState();
}

class _ItinerariesScreenState extends State<ItinerariesScreen> {
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<ItineraryProvider>().ensureLoaded();
    });
  }

  Future<void> _create(BuildContext context) async {
    final titleController = TextEditingController();
    int days = 2;

    final ok = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Tạo lịch trình'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: titleController,
                decoration: const InputDecoration(
                  labelText: 'Tên lịch trình',
                  hintText: 'VD: Hà Nội 2 ngày 1 đêm',
                ),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<int>(
                value: days,
                decoration: const InputDecoration(labelText: 'Số ngày'),
                items: const [
                  DropdownMenuItem(value: 1, child: Text('1 ngày')),
                  DropdownMenuItem(value: 2, child: Text('2 ngày')),
                  DropdownMenuItem(value: 3, child: Text('3 ngày')),
                ],
                onChanged: (v) => days = v ?? 2,
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Hủy')),
            FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Tạo')),
          ],
        );
      },
    );

    if (ok != true) return;

    final provider = context.read<ItineraryProvider>();
    final id = await provider.create(title: titleController.text, days: days);

    if (!context.mounted) return;
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => ItineraryEditorScreen(itineraryId: id)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ItineraryProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Lịch trình'),
        actions: [
          IconButton(
            onPressed: provider.loading ? null : () => provider.load(),
            icon: const Icon(Icons.refresh),
            tooltip: 'Tải lại',
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _create(context),
        icon: const Icon(Icons.add),
        label: const Text('Tạo lịch trình'),
      ),
      body: provider.loading
          ? const Center(child: CircularProgressIndicator())
          : provider.items.isEmpty
              ? const Center(child: Text('Chưa có lịch trình. Hãy tạo lịch trình đầu tiên!'))
              : ListView.builder(
                  itemCount: provider.items.length,
                  itemBuilder: (context, index) {
                    final it = provider.items[index];
                    return Card(
                      child: ListTile(
                        title: Text(it.title, style: const TextStyle(fontWeight: FontWeight.w800)),
                        subtitle: Text('${it.days} ngày'),
                        trailing: PopupMenuButton<String>(
                          onSelected: (v) async {
                            if (v == 'delete') {
                              await provider.delete(it.id);
                            } else if (v == 'open') {
                              if (!context.mounted) return;
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => ItineraryEditorScreen(itineraryId: it.id),
                                ),
                              );
                            }
                          },
                          itemBuilder: (context) => const [
                            PopupMenuItem(value: 'open', child: Text('Mở')),
                            PopupMenuItem(value: 'delete', child: Text('Xóa')),
                          ],
                        ),
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => ItineraryEditorScreen(itineraryId: it.id),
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
