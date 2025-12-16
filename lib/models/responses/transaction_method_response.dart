class TransactionMethodResponse {
  final String id;
  final String name;

  TransactionMethodResponse({
    required this.id,
    required this.name,
  });

  factory TransactionMethodResponse.fromJson(Map<String, dynamic> json) {
    return TransactionMethodResponse(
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