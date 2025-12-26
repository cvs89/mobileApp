import 'package:flutter/material.dart';

import '../models/category.dart';
import '../models/game_item.dart';
import '../models/progress.dart';
import '../services/preferences_service.dart';
import '../utils/constants.dart';

class ProgressProvider extends ChangeNotifier {
  ProgressProvider({required PreferencesService preferencesService})
      : _preferencesService = preferencesService;

  final PreferencesService _preferencesService;

  Map<String, CategoryStats> categoryStats = {};
  Map<String, ItemProgress> itemProgress = {};
  int correctTotal = 0;

  Future<void> load() async {
    categoryStats = await _preferencesService.loadCategoryStats();
    itemProgress = await _preferencesService.loadItemProgress();
    correctTotal = await _preferencesService.loadCorrectTotal();
    notifyListeners();
  }

  Future<void> recordAttempt(GameItem item, bool correct) async {
    final stats = categoryStats[item.categoryId] ?? CategoryStats();
    stats.attempts += 1;
    if (correct) {
      stats.correct += 1;
      correctTotal += 1;
      final progress = itemProgress[item.id] ?? ItemProgress();
      progress.correctCount += 1;
      itemProgress[item.id] = progress;
    }
    categoryStats[item.categoryId] = stats;
    await _preferencesService.saveCategoryStats(categoryStats);
    await _preferencesService.saveItemProgress(itemProgress);
    await _preferencesService.saveCorrectTotal(correctTotal);
    notifyListeners();
  }

  bool isMastered(GameItem item) {
    final progress = itemProgress[item.id];
    return progress != null && progress.correctCount >= kMasteryThreshold;
  }
}
