class SettingsUpdateRequest {
  final String currencyTypeId;

  SettingsUpdateRequest({
    required this.currencyTypeId,
  });

  Map<String, dynamic> toJson() {
    return {
      'currencyTypeId': currencyTypeId,
    };
  }
}