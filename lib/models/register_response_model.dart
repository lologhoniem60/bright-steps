class RegisterResponseModel {
  final int? statusCode;
  final String? message;
  final String? token;
  final String? role;
  final int? parentId;
  final String? fullName;
  final String? email;
  final String? phone;

  RegisterResponseModel({
    this.statusCode,
    this.message,
    this.token,
    this.role,
    this.parentId,
    this.fullName,
    this.email,
    this.phone,
  });

  bool get isSuccess => statusCode == 200 || statusCode == 201;

  factory RegisterResponseModel.fromJson(
    Map<String, dynamic> json, {
    int? httpStatusCode,
  }) {
    final nested = (json['data'] is Map<String, dynamic>
            ? json['data'] as Map<String, dynamic>
            : null) ??
        (json['user'] is Map<String, dynamic>
            ? json['user'] as Map<String, dynamic>
            : null) ??
        (json['parent'] is Map<String, dynamic>
            ? json['parent'] as Map<String, dynamic>
            : null);

    return RegisterResponseModel(
      statusCode: (json['statusCode'] as num?)?.toInt() ?? httpStatusCode,
      message: json['message'] as String?,
      token: json['token'] as String? ??
          json['accessToken'] as String? ??
          json['jwt'] as String? ??
          nested?['token'] as String? ??
          nested?['accessToken'] as String?,
      role: json['role'] as String? ?? nested?['role'] as String?,
      parentId: (json['parentId'] as num?)?.toInt() ??
          (json['userId'] as num?)?.toInt() ??
          (json['id'] as num?)?.toInt() ??
          (nested?['parentId'] as num?)?.toInt() ??
          (nested?['userId'] as num?)?.toInt() ??
          (nested?['id'] as num?)?.toInt(),
      fullName: json['fullName'] as String? ??
          nested?['fullName'] as String? ??
          json['name'] as String? ??
          nested?['name'] as String?,
      email: json['email'] as String? ?? nested?['email'] as String?,
      phone: json['phone'] as String? ?? nested?['phone'] as String?,
    );
  }
}
