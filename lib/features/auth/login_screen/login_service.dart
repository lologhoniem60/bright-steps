import '../../../core/api/api_manager.dart';
import '../../../core/api/end_points.dart';
import '../../../core/errors/app_exceptions.dart';
import '../../../core/prefs_manager/prefs_manager.dart';
import '../../../models/login_response_model.dart';

abstract final class LoginService {
  static Future<LoginResponseModel> login({
    required String email,
    required String password,
    bool rememberMe = true,
  }) async {
    try {
      final response = await ApiManager.postData(
        url: EndPoints.login,
        data: {
          'email': email.trim(),
          'password': password,
        },
      );

      final model = response.data is Map<String, dynamic>
          ? LoginResponseModel.fromJson(
              response.data as Map<String, dynamic>,
              httpStatusCode: response.statusCode,
            )
          : LoginResponseModel(statusCode: response.statusCode);

      if (model.isSuccess) {
        await PrefsManager.saveUserData(
          token: model.token,
          parentId: model.parentId,
          fullName: model.fullName,
          email: model.email,
          phone: model.phone,
          rememberMe: rememberMe,
        );
      }

      return model;
    } catch (e) {
      final exception = AppException.fromError(e);
      return LoginResponseModel(
        statusCode: exception.statusCode ?? 500,
        message: exception.message,
      );
    }
  }
}
