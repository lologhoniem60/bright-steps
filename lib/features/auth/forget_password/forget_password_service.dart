import 'package:dio/dio.dart';

import '../../../core/api/api_manager.dart';
import '../../../core/api/end_points.dart';
import '../../../models/auth_message_response_model.dart';

abstract final class ForgetPasswordService {
  /// Sends a password reset verification code to [emailOrPhone].
  static Future<AuthMessageResponseModel> forgotPassword({
    required String emailOrPhone,
  }) {
    return _post(
      url: EndPoints.forgotPassword,
      data: {'emailOrPhone': emailOrPhone.trim()},
    );
  }

  /// Verifies the 4-digit OTP [code] sent to [email].
  static Future<AuthMessageResponseModel> verifyCode({
    required String email,
    required String code,
  }) {
    return _post(
      url: EndPoints.verifyCode,
      data: {
        'email': email.trim(),
        'code': code.trim(),
      },
    );
  }

  /// Resets the password for [email] using the verified [code].
  static Future<AuthMessageResponseModel> resetPassword({
    required String email,
    required String code,
    required String newPassword,
  }) {
    return _post(
      url: EndPoints.resetPassword,
      data: {
        'email': email.trim(),
        'code': code.trim(),
        'newPassword': newPassword,
      },
    );
  }

  static Future<AuthMessageResponseModel> _post({
    required String url,
    required Map<String, dynamic> data,
  }) async {
    try {
      final response = await ApiManager.postData(url: url, data: data);
      return AuthMessageResponseModel.fromResponse(
        response.data,
        httpStatusCode: response.statusCode,
      );
    } on DioException catch (e) {
      if (e.response != null) {
        return AuthMessageResponseModel.fromResponse(
          e.response?.data,
          httpStatusCode: e.response?.statusCode ?? 500,
        );
      }
      return AuthMessageResponseModel(
        statusCode: 500,
        message: e.message ?? 'Network error, please try again.',
      );
    } catch (e) {
      return AuthMessageResponseModel(
        statusCode: 500,
        message: e.toString(),
      );
    }
  }
}
