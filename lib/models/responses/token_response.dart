class TokenResponse {
  final String value;
  final DateTime expireDate;

  TokenResponse({
    required this.value,
    required this.expireDate,
  });

  factory TokenResponse.fromJson(Map<String, dynamic> json) {
    return TokenResponse(
      value: json['value'],
      expireDate: DateTime.parse(json['expireDate']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'value': value,
      'expireDate': expireDate.toIso8601String(),
    };
  }
}