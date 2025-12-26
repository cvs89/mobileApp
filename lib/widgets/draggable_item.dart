import 'package:flutter/material.dart';

import '../models/game_item.dart';
import '../utils/constants.dart';

class DraggableItem extends StatelessWidget {
  const DraggableItem({
    super.key,
    required this.item,
    required this.position,
    required this.onDragStarted,
    required this.onDragEnd,
  });

  final GameItem item;
  final double position;
  final VoidCallback onDragStarted;
  final VoidCallback onDragEnd;

  @override
  Widget build(BuildContext context) {
    final card = _ItemCard(item: item);
    return Positioned(
      top: position,
      left: 0,
      right: 0,
      child: Center(
        child: Draggable<String>(
          data: item.categoryId,
          onDragStarted: onDragStarted,
          onDragEnd: (_) => onDragEnd(),
          feedback: Material(
            color: Colors.transparent,
            child: card,
          ),
          childWhenDragging: const SizedBox.shrink(),
          child: card,
        ),
      ),
    );
  }
}

class _ItemCard extends StatelessWidget {
  const _ItemCard({required this.item});

  final GameItem item;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(32),
        border: Border.all(color: kPrimaryColor, width: 3),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.15),
            blurRadius: 10,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(item.emoji, style: const TextStyle(fontSize: 64)),
          const SizedBox(height: 8),
          Text(
            item.name,
            style: const TextStyle(fontSize: kLargeText),
          ),
        ],
      ),
    );
  }
}
