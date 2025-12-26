import 'package:flutter/material.dart';

import '../models/category.dart';
import '../utils/constants.dart';

class CategoryBin extends StatelessWidget {
  const CategoryBin({
    super.key,
    required this.category,
    required this.highlight,
    required this.onAccept,
    this.onHover,
    this.onLeave,
  });

  final Category category;
  final bool highlight;
  final ValueChanged<String> onAccept;
  final VoidCallback? onHover;
  final VoidCallback? onLeave;

  @override
  Widget build(BuildContext context) {
    return DragTarget<String>(
      onAccept: onAccept,
      onWillAccept: (_) {
        onHover?.call();
        return true;
      },
      onLeave: (_) => onLeave?.call(),
      builder: (context, _, __) {
        return AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: highlight ? kAccentColor : Colors.white,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: highlight ? kPrimaryColor : Colors.white,
              width: 3,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 8,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(category.icon, style: const TextStyle(fontSize: 40)),
              const SizedBox(height: 8),
              Text(
                category.name,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: kMediumText),
              ),
            ],
          ),
        );
      },
    );
  }
}
