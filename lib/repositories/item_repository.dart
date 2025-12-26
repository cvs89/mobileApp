import 'dart:math';

import '../data/items_data.dart';
import '../models/game_item.dart';

class ItemRepository {
  final Random _random = Random();
  String? _lastItemId;

  List<GameItem> getItemsForCategories(List<String> categoryIds) {
    return kGameItems
        .where((item) => categoryIds.contains(item.categoryId))
        .toList();
  }

  GameItem getRandomItem(List<String> categoryIds) {
    final items = getItemsForCategories(categoryIds);
    if (items.isEmpty) {
      throw StateError('No items for selected categories');
    }

    GameItem chosen = items[_random.nextInt(items.length)];
    int safety = 0;
    while (chosen.id == _lastItemId && safety < 4) {
      chosen = items[_random.nextInt(items.length)];
      safety++;
    }
    _lastItemId = chosen.id;
    return chosen;
  }
}
