import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';

import '../data/items_data.dart';
import '../models/game_item.dart';
import '../repositories/item_repository.dart';
import '../utils/constants.dart';
import 'progress_provider.dart';
import 'settings_provider.dart';

class GameProvider extends ChangeNotifier {
  GameProvider({
    required ItemRepository itemRepository,
    required SettingsProvider settingsProvider,
    required ProgressProvider progressProvider,
  })  : _itemRepository = itemRepository,
        _settingsProvider = settingsProvider,
        _progressProvider = progressProvider;

  final ItemRepository _itemRepository;
  final SettingsProvider _settingsProvider;
  final ProgressProvider _progressProvider;

  GameItem? currentItem;
  int attemptsForItem = 0;
  bool hintShown = false;
  int starsEarned = 0;
  int sessionCorrect = 0;
  int sessionAttempts = 0;
  String feedbackMessage = '';
  Timer? _spawnTimer;

  List<String> get enabledCategoryIds =>
      _settingsProvider.enabledCategoryIds.isEmpty
          ? ['animals', 'fruits', 'vehicles']
          : _settingsProvider.enabledCategoryIds;

  List<String> get visibleCategoryIds {
    final categories = enabledCategoryIds.toList();
    categories.shuffle(Random());
    return categories.take(3).toList();
  }

  void startSession() {
    starsEarned = 0;
    sessionCorrect = 0;
    sessionAttempts = 0;
    feedbackMessage = '';
    attemptsForItem = 0;
    hintShown = false;
    currentItem = _itemRepository.getRandomItem(enabledCategoryIds);
    notifyListeners();
  }

  void nextItem() {
    attemptsForItem = 0;
    hintShown = false;
    feedbackMessage = '';
    currentItem = _itemRepository.getRandomItem(enabledCategoryIds);
    notifyListeners();
  }

  Future<void> handleDrop(String categoryId) async {
    final item = currentItem;
    if (item == null) return;

    final correct = item.categoryId == categoryId;
    sessionAttempts += 1;
    await _progressProvider.recordAttempt(item, correct);
    await _settingsProvider.updateCorrectTotal(_progressProvider.correctTotal);

    if (correct) {
      sessionCorrect += 1;
      final stars = _starsForCurrentAttempt();
      starsEarned += stars;
      feedbackMessage = _randomPraise();
      _spawnTimer?.cancel();
      _spawnTimer = Timer(const Duration(milliseconds: 900), () {
        nextItem();
      });
    } else {
      attemptsForItem += 1;
      feedbackMessage = 'Try again!';
      if (attemptsForItem >= 2) {
        hintShown = true;
      }
    }
    notifyListeners();
  }

  int _starsForCurrentAttempt() {
    if (attemptsForItem == 0 && !hintShown) {
      return 3;
    }
    if (attemptsForItem == 1 && !hintShown) {
      return 2;
    }
    return 1;
  }

  String _randomPraise() {
    final random = Random();
    return kPraiseMessages[random.nextInt(kPraiseMessages.length)];
  }

  void clearFeedback() {
    feedbackMessage = '';
    notifyListeners();
  }

  @override
  void dispose() {
    _spawnTimer?.cancel();
    super.dispose();
  }

  GameItem? peekItem() => currentItem;

  List<String> getAllEnabledCategoryIds() => enabledCategoryIds;

  List<GameItem> getItemsForEnabled() {
    return _itemRepository.getItemsForCategories(enabledCategoryIds);
  }

  bool canEnableFourthCategory() => _settingsProvider.fourthCategoryUnlocked;

  List<String> getCategoriesForBins(GameItem item) {
    final categories = enabledCategoryIds.toList();
    if (!categories.contains(item.categoryId)) {
      categories.add(item.categoryId);
    }
    categories.shuffle(Random());
    return categories.take(3).toList();
  }
}
