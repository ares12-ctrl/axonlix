class Semester {
  final int id;
  final String name;
  final int order;
  final int year;

  Semester({
    required this.id,
    required this.name,
    required this.order,
    required this.year,
  });

  factory Semester.fromJson(Map<String, dynamic> json) {
    return Semester(
      id: json["id"],
      name: json["name"],
      order: json["order"],
      year: json["year"],
    );
  }
}
