class PeriodTypeResponse {
  final String id;
  final String name;

  PeriodTypeResponse({
    required this.id,
    required this.name,
  });

  factory PeriodTypeResponse.fromJson(Map<String, dynamic> json) {
    return PeriodTypeResponse(
      id: json['id'],
      name: json['name'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
    };
  }
}