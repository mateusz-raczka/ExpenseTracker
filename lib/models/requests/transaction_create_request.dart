class TransactionCreateRequest {
  final double value;
  final bool isExpense;
  final String? categoryId;
  final String currencyTypeId;
  final String transactionMethodId;

  TransactionCreateRequest({
    required this.value,
    required this.isExpense,
    this.categoryId,
    required this.currencyTypeId,
    required this.transactionMethodId,
  });

  Map<String, dynamic> toJson() {
    return {
      'value': value,
      'isExpense': isExpense,
      'categoryId': categoryId,
      'currencyTypeId': currencyTypeId,
      'transactionMethodId': transactionMethodId,
    };
  }
}
