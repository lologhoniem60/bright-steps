import 'package:dio/dio.dart';

import '../prefs_manager/prefs_manager.dart';
import 'end_points.dart';

class ApiManager {
  static late Dio dio;

  static void init() {
    dio = Dio(
      BaseOptions(
        baseUrl: EndPoints.baseUrl,
        receiveDataWhenStatusError: true,
        connectTimeout: const Duration(seconds: 15),
        receiveTimeout: const Duration(seconds: 15),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      ),
    );
  }

  static Options _buildOptions(String? token) {
    final effectiveToken = token ?? PrefsManager.getToken();
    return Options(
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        if (effectiveToken != null && effectiveToken.isNotEmpty)
          'Authorization': 'Bearer $effectiveToken',
      },
    );
  }

  static Future<Response> postData({
    required String url,
    Map<String, dynamic>? data,
    Map<String, dynamic>? query,
    String? token,
  }) async {
    return await dio.post(
      url,
      data: data,
      queryParameters: query,
      options: _buildOptions(token),
    );
  }

  static Future<Response> getData({
    required String url,
    Map<String, dynamic>? query,
    String? token,
  }) async {
    return await dio.get(
      url,
      queryParameters: query,
      options: _buildOptions(token),
    );
  }

  static Future<Response> putData({
    required String url,
    Map<String, dynamic>? data,
    Map<String, dynamic>? query,
    String? token,
  }) async {
    return await dio.put(
      url,
      data: data,
      queryParameters: query,
      options: _buildOptions(token),
    );
  }

  static Future<Response> deleteData({
    required String url,
    Map<String, dynamic>? query,
    String? token,
  }) async {
    return await dio.delete(
      url,
      queryParameters: query,
      options: _buildOptions(token),
    );
  }
}
