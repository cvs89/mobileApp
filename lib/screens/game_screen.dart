import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/items_data.dart';
import '../providers/game_provider.dart';
import '../providers/settings_provider.dart';
import '../utils/constants.dart';
import '../widgets/category_bin.dart';
import '../widgets/draggable_item.dart';
import '../widgets/star_display.dart';

class GameScreen extends StatefulWidget {
  const GameScreen({super.key});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _fallController;
  late Animation<double> _fallAnimation;
  Timer? _sessionTimer;
  int _secondsLeft = 120;
  List<String> _binCategoryIds = [];
  String? _hoveredCategoryId;
  String? _currentItemId;

  @override
  void initState() {
    super.initState();
    _fallController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 6),
    );
    _fallAnimation = Tween<double>(begin: 0, end: 1).animate(_fallController);
    _startSessionTimer();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _syncBins();
      _startFall();
    });
  }

  void _startSessionTimer() {
    final sessionLength =
        context.read<SettingsProvider>().sessionLengthMinutes * 60;
    _secondsLeft = sessionLength;
    _sessionTimer?.cancel();
    _sessionTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        _secondsLeft -= 1;
      });
      if (_secondsLeft <= 0) {
        timer.cancel();
        if (mounted) {
          Navigator.of(context).pushReplacementNamed('/summary');
        }
      }
    });
  }

  void _startFall() {
    final correctCount = context.read<GameProvider>().sessionCorrect;
    final baseSeconds = 6.0;
    final speedUp = (correctCount * 0.08).clamp(0, 2.5);
    _fallController.duration =
        Duration(milliseconds: ((baseSeconds - speedUp) * 1000).round());
    _fallController.reset();
    _fallController.forward();
  }

  void _syncBins() {
    final gameProvider = context.read<GameProvider>();
    final item = gameProvider.currentItem;
    if (item == null) return;
    _binCategoryIds = gameProvider.getCategoriesForBins(item);
    _currentItemId = item.id;
  }

  @override
  void dispose() {
    _fallController.dispose();
    _sessionTimer?.cancel();
    super.dispose();
  }

  void _handleDrop(String categoryId) {
    context.read<GameProvider>().handleDrop(categoryId);
    _startFall();
    _syncBins();
  }

  @override
  Widget build(BuildContext context) {
    final gameProvider = context.watch<GameProvider>();
    final settings = context.watch<SettingsProvider>();
    final item = gameProvider.currentItem;
    if (item == null) {
      return const SizedBox.shrink();
    }

    if (_currentItemId != item.id) {
      _syncBins();
      _startFall();
    }

    final categories = kCategories
        .where((category) => _binCategoryIds.contains(category.id))
        .toList();

    final screenHeight = MediaQuery.of(context).size.height;
    final double fallPosition = (_fallAnimation.value * (screenHeight * 0.45))
        .clamp(0.0, screenHeight)
        .toDouble();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Sort it!'),
        actions: [
          IconButton(
            icon: const Icon(Icons.pause_circle_filled),
            onPressed: () async {
              await showDialog(
                context: context,
                builder: (_) => const _PauseDialog(),
              );
            },
          )
        ],
      ),
      body: SafeArea(
        child: Stack(
          children: [
            Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      StarDisplay(stars: gameProvider.starsEarned),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Text(
                          '${_secondsLeft}s',
                          style: const TextStyle(fontSize: kMediumText),
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: Stack(
                    children: [
                      AnimatedBuilder(
                        animation: _fallAnimation,
                        builder: (context, child) {
                          return DraggableItem(
                            item: item,
                            position: fallPosition,
                            onDragStarted: () {
                              _fallController.stop();
                              setState(() {
                                _hoveredCategoryId = null;
                              });
                            },
                            onDragEnd: () {
                              setState(() {
                                _hoveredCategoryId = null;
                              });
                            },
                          );
                        },
                      ),
                      if (gameProvider.feedbackMessage.isNotEmpty)
                        Align(
                          alignment: Alignment.topCenter,
                          child: AnimatedOpacity(
                            opacity: 1,
                            duration: const Duration(milliseconds: 300),
                            child: Container(
                              margin: const EdgeInsets.only(top: 12),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 24,
                                vertical: 12,
                              ),
                              decoration: BoxDecoration(
                                color: gameProvider.feedbackMessage == 'Try again!'
                                    ? kWrongColor
                                    : kCorrectColor,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                gameProvider.feedbackMessage,
                                style: const TextStyle(
                                  fontSize: kLargeText,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: categories.map((category) {
                      final highlight = _hoveredCategoryId == category.id ||
                          (gameProvider.hintShown &&
                              item.categoryId == category.id);
                      return Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 6),
                          child: CategoryBin(
                            category: category,
                            highlight: highlight,
                            onHover: () {
                              setState(() {
                                _hoveredCategoryId = category.id;
                              });
                            },
                            onLeave: () {
                              setState(() {
                                _hoveredCategoryId = null;
                              });
                            },
                            onAccept: (_) {
                              _handleDrop(category.id);
                              if (settings.voiceOn) {
                                _speak('${item.name}!');
                              }
                            },
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _speak(String text) {
    debugPrint('Voice prompt: $text');
  }
}

class _PauseDialog extends StatelessWidget {
  const _PauseDialog();

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Paused'),
      content: const Text('Take a breath! Ready to continue?'),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Resume'),
        ),
        TextButton(
          onPressed: () {
            Navigator.of(context).pop();
            Navigator.of(context).pushReplacementNamed('/home');
          },
          child: const Text('Exit'),
        ),
      ],
    );
  }
}
