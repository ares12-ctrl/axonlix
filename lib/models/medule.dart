class Module {
  final int id;
  final String name;
  final int order;
  final int semester;

  Module({
    required this.id,
    required this.name,
    required this.order,
    required this.semester,
  });

  factory Module.fromJson(Map<String, dynamic> json) {
    return Module(
      id: json['id'],
      name: json['name'],
      order: json['order'],
      semester: json['semester'],
    );
  }
}
