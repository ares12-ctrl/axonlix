class LessonDetails {
  final int id;
  final String title;
  final String content;

  LessonDetails({
    required this.id,
    required this.title,
    required this.content,
  });

  factory LessonDetails.fromJson(Map<String, dynamic> json) {
    return LessonDetails(
      id: json['id'],
      title: json['title'],
      content: json['content'] ?? '',
    );
  }
}
