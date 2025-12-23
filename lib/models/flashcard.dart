class Flashcard {
  final int id;
  final String ownerType;
  final int lesson;
  final int? subject;
  final String question;
  final String answer;
  final int order;
  final DateTime createdAt;
  final DateTime updatedAt;

  Flashcard({
    required this.id,
    required this.ownerType,
    required this.lesson,
    this.subject,
    required this.question,
    required this.answer,
    required this.order,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Flashcard.fromJson(Map<String, dynamic> json) {
    return Flashcard(
      id: json['id'],
      ownerType: json['owner_type'],
      lesson: json['lesson'],
      subject: json['subject'],
      question: json['question'],
      answer: json['answer'],
      order: json['order'],
      createdAt: DateTime.parse(json['created_at']),
      updatedAt: DateTime.parse(json['updated_at']),
    );
  }
}