import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../view_models/game_provider.dart';
import 'game_screen.dart';

class PracticeScreen extends ConsumerStatefulWidget {
  const PracticeScreen({super.key});

  @override
  ConsumerState<PracticeScreen> createState() => _PracticeScreenState();
}

class _PracticeScreenState extends ConsumerState<PracticeScreen> {
  int _housesCount = 4;
  int _categoriesCount = 4;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Random Puzzle'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              "Customize Grid Size",
              style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 24),
            Text("Houses: $_housesCount"),
            Slider(
              value: _housesCount.toDouble(),
              min: 3,
              max: 5,
              divisions: 2,
              label: "$_housesCount",
              onChanged: (val) {
                setState(() {
                  _housesCount = val.round();
                });
              },
            ),
            const SizedBox(height: 16),
            Text("Categories: $_categoriesCount"),
            Slider(
              value: _categoriesCount.toDouble(),
              min: 3,
              max: 6,
              divisions: 3,
              label: "$_categoriesCount",
              onChanged: (val) {
                setState(() {
                  _categoriesCount = val.round();
                });
              },
            ),
            const SizedBox(height: 48),
            FilledButton(
              onPressed: () {
                ref.read(gameNotifierProvider.notifier).startPracticeGame(
                      housesCount: _housesCount,
                      categoriesCount: _categoriesCount,
                    );
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const GameScreen()),
                );
              },
              child: const Text('Generate Practice Grid'),
            ),
          ],
        ),
      ),
    );
  }
}
