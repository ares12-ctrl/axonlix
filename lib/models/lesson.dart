class Lesson {
  final int id;
  final String title;
  final int order;
  final String partType;
  final int subjectId;
  final ChapterInfo chapter;
  bool isFavorite;

  Lesson({
    required this.id,
    required this.title,
    required this.order,
    required this.partType,
    required this.subjectId,
    required this.chapter,
    this.isFavorite = false,
  });

  factory Lesson.fromJson(Map<String, dynamic> json) {
    return Lesson(
      id: json["id"],
      title: json["title"],
      order: json["order"],
      partType: json["part_type"],
      subjectId: json["subject"],
      chapter: ChapterInfo.fromJson(json["chapter"]),
    );
  }
}

class ChapterInfo {
  final int id;
  final String title;
  final int order;

  ChapterInfo({
    required this.id,
    required this.title,
    required this.order,
  });

  factory ChapterInfo.fromJson(Map<String, dynamic> json) {
    return ChapterInfo(
      id: json["id"],
      title: json["title"],
      order: json["order"],
    );
  }
}
