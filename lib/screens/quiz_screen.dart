import 'dart:math';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/place_repository.dart';
import '../data/province_repository.dart';
import '../models/place.dart';
import '../models/province.dart';
import '../widgets/asset_media.dart';

class QuizScreen extends StatefulWidget {
  const QuizScreen({super.key});

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  final Random _rng = Random();

  bool _loading = true;
  List<Province> _provinces = const [];
  List<int> _placeIds = const [];

  Place? _place;
  List<Province> _options = const [];
  int _correctIndex = -1;
  int? _selectedIndex;

  int _score = 0;
  int _total = 0;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_loading) {
      _init();
    }
  }

  Future<void> _init() async {
    final provRepo = context.read<ProvinceRepository>();
    final placeRepo = context.read<PlaceRepository>();

    final provinces = await provRepo.getAll();
    final ids = await placeRepo.getAllIds();

    setState(() {
      _provinces = provinces;
      _placeIds = ids;
      _loading = false;
    });

    await _nextQuestion();
  }

  Future<void> _nextQuestion() async {
    final placeRepo = context.read<PlaceRepository>();

    if (_provinces.length < 4 || _placeIds.isEmpty) {
      setState(() {
        _place = null;
        _options = const [];
        _correctIndex = -1;
        _selectedIndex = null;
      });
      return;
    }

    final placeId = _placeIds[_rng.nextInt(_placeIds.length)];
    final place = await placeRepo.getById(placeId);
    if (place == null) return;

    final correct = _provinces.firstWhere(
      (p) => p.id == place.provinceId,
      orElse: () => _provinces.first,
    );

    final distractors = <Province>[];
    final used = <int>{correct.id};
    while (distractors.length < 3 && used.length < _provinces.length) {
      final cand = _provinces[_rng.nextInt(_provinces.length)];
      if (used.add(cand.id)) distractors.add(cand);
    }

    final options = <Province>[correct, ...distractors]..shuffle(_rng);
    final correctIndex = options.indexWhere((p) => p.id == correct.id);

    setState(() {
      _place = place;
      _options = options;
      _correctIndex = correctIndex;
      _selectedIndex = null;
    });
  }

  void _choose(int index) {
    if (_selectedIndex != null) return;

    setState(() {
      _selectedIndex = index;
      _total += 1;
      if (index == _correctIndex) _score += 1;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Quiz: Địa danh thuộc tỉnh nào?')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _place == null
              ? const Center(child: Text('Chưa đủ dữ liệu để chơi Quiz.'))
              : ListView(
                  padding: const EdgeInsets.all(12),
                  children: [
                    Card(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          ClipRRect(
                            borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
                            child: AspectRatio(
                              aspectRatio: 16 / 9,
                              child: AssetMedia(
                                asset: _place!.thumbnailAsset,
                                fit: BoxFit.cover,
                              ),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.all(12),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Điểm: $_score/$_total', style: Theme.of(context).textTheme.titleMedium),
                                const SizedBox(height: 8),
                                Text(
                                  'Địa danh này thuộc tỉnh/thành nào?',
                                  style: Theme.of(context).textTheme.titleLarge,
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  _place!.name,
                                  style: Theme.of(context).textTheme.headlineSmall,
                                ),
                                const SizedBox(height: 12),
                                for (var i = 0; i < _options.length; i++)
                                  Padding(
                                    padding: const EdgeInsets.only(bottom: 8),
                                    child: _OptionButton(
                                      text: _options[i].name,
                                      state: _buttonState(i),
                                      onPressed: () => _choose(i),
                                    ),
                                  ),
                                const SizedBox(height: 8),
                                SizedBox(
                                  width: double.infinity,
                                  child: FilledButton(
                                    onPressed: _selectedIndex == null ? null : _nextQuestion,
                                    child: const Text('Câu tiếp theo'),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
    );
  }

  _OptionState _buttonState(int index) {
    final selected = _selectedIndex;
    if (selected == null) return _OptionState.idle;

    if (index == _correctIndex) return _OptionState.correct;
    if (index == selected) return _OptionState.wrong;
    return _OptionState.idle;
  }
}

enum _OptionState { idle, correct, wrong }

class _OptionButton extends StatelessWidget {
  final String text;
  final _OptionState state;
  final VoidCallback onPressed;

  const _OptionButton({
    required this.text,
    required this.state,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    final Color? bg = switch (state) {
      _OptionState.idle => null,
      _OptionState.correct => Colors.green.shade600,
      _OptionState.wrong => colorScheme.error,
    };

    final Color? fg = switch (state) {
      _OptionState.idle => null,
      _OptionState.correct => Colors.white,
      _OptionState.wrong => colorScheme.onError,
    };

    return SizedBox(
      width: double.infinity,
      child: FilledButton(
        onPressed: onPressed,
        style: FilledButton.styleFrom(
          backgroundColor: bg,
          foregroundColor: fg,
        ),
        child: Text(text),
      ),
    );
  }
}
