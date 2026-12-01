class AuthMessageResponseModel {
  final int? statusCode;
  final String? message;

  const AuthMessageResponseModel({
    this.statusCode,
    this.message,
  });

  bool get isSuccess => statusCode == 200 || statusCode == 201;

  factory AuthMessageResponseModel.fromResponse(
    dynamic data, {
    int? httpStatusCode,
  }) {
    if (data is Map<String, dynamic>) {
      final parsedStatus = data['statusCode'] as int? ?? httpStatusCode;
      final parsedMessage = data['message'] as String? ??
          data['title'] as String? ??
          _extractValidationError(data['errors']);
      return AuthMessageResponseModel(
        statusCode: parsedStatus,
        message: parsedMessage,
      );
    }
    if (data is String && data.trim().isNotEmpty) {
      return AuthMessageResponseModel(
        statusCode: httpStatusCode,
        message: data.trim(),
      );
    }
    return AuthMessageResponseModel(statusCode: httpStatusCode);
  }

  static String? _extractValidationError(dynamic errors) {
    if (errors is Map && errors.isNotEmpty) {
      final firstValue = errors.values.first;
      if (firstValue is List && firstValue.isNotEmpty) {
        return firstValue.first.toString();
      }
      return firstValue.toString();
    }
    return null;
  }
}
