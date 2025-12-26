class Category {
  const Category({
    required this.id,
    required this.name,
    required this.icon,
  });

  final String id;
  final String name;
  final String icon;
}

class CategoryStats {
  CategoryStats({
    this.attempts = 0,
    this.correct = 0,
  });

  int attempts;
  int correct;

  double get accuracy => attempts == 0 ? 0 : correct / attempts;

  Map<String, dynamic> toJson() => {
        'attempts': attempts,
        'correct': correct,
      };

  factory CategoryStats.fromJson(Map<String, dynamic> json) => CategoryStats(
        attempts: json['attempts'] ?? 0,
        correct: json['correct'] ?? 0,
      );
}
