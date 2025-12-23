class Chapter {
  final int id;
  final String title;
  final int order;
  final int subjectId;

  Chapter({
    required this.id,
    required this.title,
    required this.order,
    required this.subjectId,
  });

  factory Chapter.fromJson(Map<String, dynamic> json) {
    return Chapter(
      id: json['id'],
      title: json['title'],
      order: json['order'],
      subjectId: json['subject'],
    );
  }
}
