import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/items_data.dart';
import '../providers/game_provider.dart';
import '../providers/progress_provider.dart';
import '../utils/constants.dart';
import '../widgets/progress_bar.dart';
import '../widgets/star_display.dart';

class SessionSummaryScreen extends StatelessWidget {
  const SessionSummaryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final game = context.watch<GameProvider>();
    final progress = context.watch<ProgressProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Great job!'),
        automaticallyImplyLeading: false,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 8),
            StarDisplay(stars: game.starsEarned),
            const SizedBox(height: 16),
            Text(
              'You earned ${game.starsEarned} stars!',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: kLargeText),
            ),
            const SizedBox(height: 16),
            Text(
              'Category Accuracy',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 12),
            Expanded(
              child: ListView(
                children: kCategories.map((category) {
                  final stats = progress.categoryStats[category.id];
                  final accuracy = stats?.accuracy ?? 0;
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Row(
                      children: [
                        SizedBox(
                          width: 120,
                          child: Text(category.name),
                        ),
                        Expanded(child: ProgressBar(value: accuracy)),
                        const SizedBox(width: 8),
                        Text('${(accuracy * 100).round()}%'),
                      ],
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 8),
            ElevatedButton(
              onPressed: () => Navigator.of(context).pushReplacementNamed('/home'),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              child: const Text('Back to Home', style: TextStyle(fontSize: 20)),
            ),
          ],
        ),
      ),
    );
  }
}
