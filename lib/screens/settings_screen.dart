import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/settings_provider.dart';
import '../utils/constants.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Parent Settings'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          ListTile(
            title: const Text('Category Packs'),
            subtitle: Text(
              '${settings.enabledCategoryIds.length} enabled',
              style: const TextStyle(fontSize: kSmallText),
            ),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.of(context).pushNamed('/category-selector'),
          ),
          const Divider(),
          SwitchListTile(
            title: const Text('Sound Effects'),
            value: settings.soundOn,
            onChanged: (value) => settings.setSound(value),
          ),
          SwitchListTile(
            title: const Text('Voice Prompts (beta)'),
            subtitle: const Text('Hook ready for text-to-speech'),
            value: settings.voiceOn,
            onChanged: (value) => settings.setVoice(value),
          ),
          const Divider(),
          const SizedBox(height: 8),
          Text(
            'Session Length',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 12,
            children: List.generate(5, (index) {
              final minutes = index + 1;
              final selected = settings.sessionLengthMinutes == minutes;
              return ChoiceChip(
                label: Text('$minutes min'),
                selected: selected,
                onSelected: (_) => settings.setSessionLength(minutes),
              );
            }),
          ),
          const SizedBox(height: 16),
          if (!settings.fourthCategoryUnlocked)
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Text(
                'Unlock a 4th category after 20 correct answers.',
                style: TextStyle(fontSize: kSmallText),
              ),
            ),
        ],
      ),
    );
  }
}
