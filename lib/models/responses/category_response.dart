class CategoryResponse {
  final String id;
  final String name;
  final int iconId;

  CategoryResponse({
    required this.id,
    required this.name,
    required this.iconId,
  });

  factory CategoryResponse.fromJson(Map<String, dynamic> json) {
    return CategoryResponse(
      id: json['id'],
      name: json['name'],
      iconId: json['iconId'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'iconId': iconId,
    };
  }
}