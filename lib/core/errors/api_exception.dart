class ApiException implements Exception {
  final String message;
  final int? statusCode;

  const ApiException(this.message, {this.statusCode});

  factory ApiException.fromDioError(dynamic error) {
    final response = error?.response;
    if (response != null) {
      final data = response.data;
      final msg = (data is Map ? data['detail'] ?? data['message'] : null)
          ?? 'Something went wrong';
      return ApiException(msg.toString(), statusCode: response.statusCode);
    }
    return const ApiException('Network error. Please check your connection.');
  }

  @override
  String toString() => message;
}
