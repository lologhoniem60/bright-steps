import '../../../core/api/api_manager.dart';
import '../../../core/api/end_points.dart';
import '../../../core/errors/app_exceptions.dart';
import '../../../core/prefs_manager/prefs_manager.dart';
import '../../../models/register_response_model.dart';

abstract final class RegisterService {
  static Future<RegisterResponseModel> register({
    required String firstName,
    required String lastName,
    required String email,
    required String password,
    required String phone,
  }) async {
    try {
      final response = await ApiManager.postData(
        url: EndPoints.register,
        data: {
          'firstName': firstName.trim(),
          'lastName': lastName.trim(),
          'email': email.trim(),
          'password': password,
          'phone': phone.trim(),
        },
      );

      final model = response.data is Map<String, dynamic>
          ? RegisterResponseModel.fromJson(
              response.data as Map<String, dynamic>,
              httpStatusCode: response.statusCode,
            )
          : RegisterResponseModel(statusCode: response.statusCode);

      if (model.isSuccess) {
        await PrefsManager.saveUserData(
          token: model.token,
          parentId: model.parentId,
          fullName: model.fullName,
          email: model.email,
          phone: model.phone,
        );
      }

      return model;
    } catch (e) {
      final exception = AppException.fromError(e);
      return RegisterResponseModel(
        statusCode: exception.statusCode ?? 500,
        message: exception.message,
      );
    }
  }
}
