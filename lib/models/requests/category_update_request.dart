class CategoryUpdateRequest {
  final String name;
  final int iconId;

  CategoryUpdateRequest({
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
