class Subject {
  final int id;
  final String name;
  final int order;
  final int moduleId;

  Subject({
    required this.id,
    required this.name,
    required this.order,
    required this.moduleId,
  });

  factory Subject.fromJson(Map<String, dynamic> json) {
    return Subject(
      id: json["id"],
      name: json["name"],
      order: json["order"],
      moduleId: json["module"],
    );
  }
}
