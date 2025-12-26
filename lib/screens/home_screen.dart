import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/game_provider.dart';
import '../utils/constants.dart';
import '../widgets/primary_button.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final gameProvider = context.read<GameProvider>();
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 16),
              Text(
                'Let\'s sort!',
                style: Theme.of(context).textTheme.headlineLarge,
              ),
              const SizedBox(height: 8),
              const Text(
                'Drag the item into the right bin.',
                style: TextStyle(fontSize: kMediumText),
              ),
              const Spacer(),
              PrimaryButton(
                label: 'Play',
                icon: Icons.play_circle_fill,
                color: kPrimaryColor,
                onPressed: () {
                  gameProvider.startSession();
                  Navigator.of(context).pushNamed('/game');
                },
              ),
              const SizedBox(height: 16),
              PrimaryButton(
                label: 'Progress',
                icon: Icons.stacked_bar_chart,
                color: kAccentColor,
                onPressed: () {
                  Navigator.of(context).pushNamed('/progress');
                },
              ),
              const SizedBox(height: 16),
              PrimaryButton(
                label: 'Settings (Parents)',
                icon: Icons.lock,
                color: Colors.deepPurple,
                onPressed: () {
                  showDialog(
                    context: context,
                    barrierDismissible: true,
                    builder: (_) => const ParentGateDialog(),
                  );
                },
              ),
              const Spacer(),
              Text(
                'Tip: You can play for ${context.read<GameProvider>().enabledCategoryIds.length} categories now!',
                style: const TextStyle(fontSize: kSmallText),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class ParentGateDialog extends StatefulWidget {
  const ParentGateDialog({super.key});

  @override
  State<ParentGateDialog> createState() => _ParentGateDialogState();
}

class _ParentGateDialogState extends State<ParentGateDialog> {
  Timer? _timer;
  double _progress = 0;

  void _startHold() {
    _timer?.cancel();
    _progress = 0;
    _timer = Timer.periodic(const Duration(milliseconds: 100), (timer) {
      setState(() {
        _progress += 0.1 / 3;
      });
      if (_progress >= 1) {
        timer.cancel();
        Navigator.of(context).pop();
        Navigator.of(context).pushNamed('/settings');
      }
    });
  }

  void _stopHold() {
    _timer?.cancel();
    setState(() {
      _progress = 0;
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Parents only'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text('Press and hold for 3 seconds.'),
          const SizedBox(height: 16),
          GestureDetector(
            onLongPressStart: (_) => _startHold(),
            onLongPressEnd: (_) => _stopHold(),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 20),
              decoration: BoxDecoration(
                color: Colors.deepPurple.shade100,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  const Icon(Icons.lock, size: 36),
                  const SizedBox(height: 8),
                  LinearProgressIndicator(
                    value: _progress,
                    backgroundColor: Colors.white,
                    color: kPrimaryColor,
                    minHeight: 8,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
      ],
    );
  }
}
