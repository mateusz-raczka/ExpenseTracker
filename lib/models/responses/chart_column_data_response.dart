class ChartColumnDataResponse {
  final String column;
  final double totalIncomes;
  final double totalExpenses;

  ChartColumnDataResponse({
    required this.column,
    required this.totalIncomes,
    required this.totalExpenses,
  });

  factory ChartColumnDataResponse.fromJson(Map<String, dynamic> json) {
    return ChartColumnDataResponse(
      column: json['column'],
      totalIncomes: (json['totalIncomes'] as num).toDouble(),
      totalExpenses: (json['totalExpenses'] as num).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'column': column,
      'totalIncomes': totalIncomes,
      'totalExpenses': totalExpenses,
    };
  }
}
