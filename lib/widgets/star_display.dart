import 'package:flutter/material.dart';

class StarDisplay extends StatelessWidget {
  const StarDisplay({super.key, required this.stars});

  final int stars;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(
        stars,
        (index) => const Padding(
          padding: EdgeInsets.symmetric(horizontal: 4),
          child: Icon(Icons.star, color: Colors.amber, size: 32),
        ),
      ),
    );
  }
}
