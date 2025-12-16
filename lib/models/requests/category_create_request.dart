class CategoryCreateRequest {
  final String name;
  final int iconId;

  CategoryCreateRequest({
    required this.name,
    required this.iconId,
  });

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'iconId': iconId,
    };
  }
}
