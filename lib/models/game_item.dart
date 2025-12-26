class GameItem {
  const GameItem({
    required this.id,
    required this.name,
    required this.categoryId,
    required this.emoji,
    this.assetPath,
  });

  final String id;
  final String name;
  final String categoryId;
  final String emoji;
  final String? assetPath;
}
