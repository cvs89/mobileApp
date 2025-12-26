import 'package:flutter/material.dart';

import '../services/preferences_service.dart';

class SettingsProvider extends ChangeNotifier {
  SettingsProvider({required PreferencesService preferencesService})
      : _preferencesService = preferencesService;

  final PreferencesService _preferencesService;

  List<String> enabledCategoryIds = ['animals', 'fruits', 'vehicles'];
  bool soundOn = true;
  bool voiceOn = false;
  int sessionLengthMinutes = 2;
  bool fourthCategoryUnlocked = false;

  Future<void> load() async {
    final settings = await _preferencesService.loadSettings();
    if (settings.isNotEmpty) {
      enabledCategoryIds =
          List<String>.from(settings['enabledCategoryIds'] ?? enabledCategoryIds);
      soundOn = settings['soundOn'] ?? soundOn;
      voiceOn = settings['voiceOn'] ?? voiceOn;
      sessionLengthMinutes =
          settings['sessionLengthMinutes'] ?? sessionLengthMinutes;
    }
    final correctTotal = await _preferencesService.loadCorrectTotal();
    fourthCategoryUnlocked =
        correctTotal >= 20 || enabledCategoryIds.length >= 4;
    notifyListeners();
  }

  Future<void> updateSettings() async {
    await _preferencesService.saveSettings({
      'enabledCategoryIds': enabledCategoryIds,
      'soundOn': soundOn,
      'voiceOn': voiceOn,
      'sessionLengthMinutes': sessionLengthMinutes,
    });
    notifyListeners();
  }

  Future<void> setSound(bool value) async {
    soundOn = value;
    await updateSettings();
  }

  Future<void> setVoice(bool value) async {
    voiceOn = value;
    await updateSettings();
  }

  Future<void> setSessionLength(int minutes) async {
    sessionLengthMinutes = minutes;
    await updateSettings();
  }

  Future<void> setEnabledCategories(List<String> ids) async {
    enabledCategoryIds = ids;
    await updateSettings();
  }

  Future<void> updateCorrectTotal(int total) async {
    await _preferencesService.saveCorrectTotal(total);
    fourthCategoryUnlocked = total >= 20 || enabledCategoryIds.length >= 4;
    notifyListeners();
  }
}
