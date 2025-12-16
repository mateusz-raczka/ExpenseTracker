import 'currency_type_response.dart';

class SettingsResponse {
  final String id;
  final CurrencyTypeResponse currencyType;

  SettingsResponse({
    required this.id,
    required this.currencyType,
  });

  factory SettingsResponse.fromJson(Map<String, dynamic> json) {
    return SettingsResponse(
      id: json['id'] as String,
      currencyType: CurrencyTypeResponse.fromJson(json['currencyType']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'currencyType': currencyType.toJson(),
    };
  }
}