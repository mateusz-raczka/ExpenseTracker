class RefreshRequest {
  final String accessToken;
  final String refreshToken;

  RefreshRequest({
    required this.accessToken,
    required this.refreshToken,
  });

  Map<String, dynamic> toJson() {
    return {
      'accessToken': accessToken,
      'refreshToken': refreshToken,
    };
  }
}