class CategoryBudgetRequest {
  final String categoryId;
  final String currencyTypeId;
  final String periodTypeId;
  final double maxAmount;

  CategoryBudgetRequest({
    required this.categoryId,
    required this.currencyTypeId,
    required this.periodTypeId,
    required this.maxAmount,
  });

  Map<String, dynamic> toJson() {
    return {
      'categoryId': categoryId,
      'currencyTypeId': currencyTypeId,
      'periodTypeId': periodTypeId,
      'maxAmount': maxAmount,
    };
  }
}