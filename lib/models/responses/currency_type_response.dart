class CurrencyTypeResponse {
  final String id;
  final String name;

  CurrencyTypeResponse({
    required this.id,
    required this.name,
  });

  factory CurrencyTypeResponse.fromJson(Map<String, dynamic> json) {
    return CurrencyTypeResponse(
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