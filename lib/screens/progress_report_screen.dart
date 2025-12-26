import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/items_data.dart';
import '../providers/progress_provider.dart';
import '../utils/constants.dart';
import '../widgets/progress_bar.dart';

class ProgressReportScreen extends StatelessWidget {
  const ProgressReportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final progress = context.watch<ProgressProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Progress Report'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(
            'Overall stats',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 8),
          Text(
            'Total correct: ${progress.correctTotal}',
            style: const TextStyle(fontSize: kMediumText),
          ),
          const SizedBox(height: 16),
          Text(
            'Category accuracy',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 8),
          ...kCategories.map((category) {
            final stats = progress.categoryStats[category.id];
            final accuracy = stats?.accuracy ?? 0;
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('${category.icon} ${category.name}'),
                  const SizedBox(height: 6),
                  ProgressBar(value: accuracy),
                  const SizedBox(height: 4),
                  Text('${(accuracy * 100).round()}% accuracy'),
                ],
              ),
            );
          }),
          const SizedBox(height: 16),
          Text(
            'Items mastered',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 8),
          Text(
            'Mastered means ${kMasteryThreshold} correct answers for the item.',
            style: const TextStyle(fontSize: kSmallText),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: kGameItems.map((item) {
              final mastered = progress.isMastered(item);
              return Chip(
                label: Text(item.name),
                backgroundColor:
                    mastered ? kCorrectColor : Colors.grey.shade200,
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}
