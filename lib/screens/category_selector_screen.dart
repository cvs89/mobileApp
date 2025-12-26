import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/items_data.dart';
import '../providers/settings_provider.dart';
import '../utils/constants.dart';

class CategorySelectorScreen extends StatelessWidget {
  const CategorySelectorScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();
    final enabled = settings.enabledCategoryIds.toSet();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Category Packs'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(
            'Pick categories (3 active at a time).',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 12),
          ...kCategories.map((category) {
            final isEnabled = enabled.contains(category.id);
            return Card(
              child: SwitchListTile(
                title: Text('${category.icon} ${category.name}'),
                value: isEnabled,
                onChanged: (value) {
                  final updated = enabled.toSet();
                  if (value) {
                    if (updated.length >= 3 && !settings.fourthCategoryUnlocked) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Play more to unlock a 4th category!'),
                        ),
                      );
                      return;
                    }
                    updated.add(category.id);
                  } else {
                    if (updated.length <= 3) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Keep at least 3 categories enabled.'),
                        ),
                      );
                      return;
                    }
                    updated.remove(category.id);
                  }
                  settings.setEnabledCategories(updated.toList());
                },
              ),
            );
          }),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Text(
              settings.fourthCategoryUnlocked
                  ? '4 categories unlocked!'
                  : 'Unlock 4th category after $kUnlockFourthCategoryThreshold correct answers.',
              style: const TextStyle(fontSize: kSmallText),
            ),
          ),
        ],
      ),
    );
  }
}
