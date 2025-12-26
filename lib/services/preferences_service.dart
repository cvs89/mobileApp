import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/category.dart';
import '../models/progress.dart';

class PreferencesService {
  static const String _settingsKey = 'settings';
  static const String _categoryStatsKey = 'categoryStats';
  static const String _itemProgressKey = 'itemProgress';
  static const String _correctTotalKey = 'correctTotal';

  Future<Map<String, dynamic>> loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString(_settingsKey);
    if (data == null) {
      return {};
    }
    return jsonDecode(data) as Map<String, dynamic>;
  }

  Future<void> saveSettings(Map<String, dynamic> settings) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_settingsKey, jsonEncode(settings));
  }

  Future<Map<String, CategoryStats>> loadCategoryStats() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString(_categoryStatsKey);
    if (data == null) {
      return {};
    }
    final json = jsonDecode(data) as Map<String, dynamic>;
    return json.map((key, value) =>
        MapEntry(key, CategoryStats.fromJson(value as Map<String, dynamic>)));
  }

  Future<void> saveCategoryStats(Map<String, CategoryStats> stats) async {
    final prefs = await SharedPreferences.getInstance();
    final data = stats.map((key, value) => MapEntry(key, value.toJson()));
    await prefs.setString(_categoryStatsKey, jsonEncode(data));
  }

  Future<Map<String, ItemProgress>> loadItemProgress() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString(_itemProgressKey);
    if (data == null) {
      return {};
    }
    final json = jsonDecode(data) as Map<String, dynamic>;
    return json.map((key, value) =>
        MapEntry(key, ItemProgress.fromJson(value as Map<String, dynamic>)));
  }

  Future<void> saveItemProgress(Map<String, ItemProgress> progress) async {
    final prefs = await SharedPreferences.getInstance();
    final data = progress.map((key, value) => MapEntry(key, value.toJson()));
    await prefs.setString(_itemProgressKey, jsonEncode(data));
  }

  Future<int> loadCorrectTotal() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_correctTotalKey) ?? 0;
  }

  Future<void> saveCorrectTotal(int total) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_correctTotalKey, total);
  }
}
