class ItemProgress {
  ItemProgress({this.correctCount = 0});

  int correctCount;

  Map<String, dynamic> toJson() => {
        'correctCount': correctCount,
      };

  factory ItemProgress.fromJson(Map<String, dynamic> json) => ItemProgress(
        correctCount: json['correctCount'] ?? 0,
      );
}
