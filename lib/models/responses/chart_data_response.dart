import 'chart_column_data_response.dart';

class ChartDataResponse {
  final String periodType;
  final List<ChartColumnDataResponse> data;

  ChartDataResponse({
    required this.periodType,
    required this.data,
  });

  factory ChartDataResponse.fromJson(Map<String, dynamic> json) {
    return ChartDataResponse(
      periodType: json['periodType'],
      data: (json['data'] as List)
          .map((item) => ChartColumnDataResponse.fromJson(item))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'periodType': periodType,
      'data': data.map((item) => item.toJson()).toList(),
    };
  }
}
