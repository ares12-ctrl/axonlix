class Task {
  final int id;
  final String title;
  final String? notes;
  final String dueDate;
  bool isDone;
  final int user;

  Task({
    required this.id,
    required this.title,
    this.notes,
    required this.dueDate,
    required this.isDone,
    required this.user,
  });

  factory Task.fromJson(Map<String, dynamic> json) {
    return Task(
      id: json['id'],
      title: json['title'],
      notes: json['notes'],
      dueDate: json['due_date'],
      isDone: json['is_done'],
      user: json['user'],
    );
  }
}