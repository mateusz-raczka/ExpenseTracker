class TransactionUpdateRequest {
  final String transactionId;
  final double value;
  final bool isExpense;
  final String? categoryId;
  final String currencyTypeId;

  TransactionUpdateRequest({
    required this.transactionId,
    required this.value,
    required this.isExpense,
    this.categoryId,
    required this.currencyTypeId,
  });

  Map<String, dynamic> toJson() {
    return {
      'value': value,
      'isExpense': isExpense,
      'categoryId': categoryId,
      'currencyTypeId': currencyTypeId,
    };
  }
}
