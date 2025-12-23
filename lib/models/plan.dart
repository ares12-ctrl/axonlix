class Plan {
  final String code;
  final String name;
  final double priceEgp;
  final int durationDays;

  Plan({
    required this.code,
    required this.name,
    required this.priceEgp,
    required this.durationDays,
  });

  factory Plan.fromJson(Map<String, dynamic> json) {
    final num price = json['price_egp'] ?? 0;
    return Plan(
      code: json['code'] ?? '',
      name: json['name'] ?? '',
      priceEgp: price.toDouble(),
      durationDays: (json['duration_days'] ?? 0) is int
          ? json['duration_days']
          : int.tryParse('${json['duration_days']}') ?? 0,
    );
  }
}