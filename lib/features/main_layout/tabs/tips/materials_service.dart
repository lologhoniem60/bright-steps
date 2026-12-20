import '../../../../core/api/api_manager.dart';
import '../../../../core/api/end_points.dart';
import '../../../../core/errors/app_exceptions.dart';
import '../../../../models/material_model.dart';

class MaterialsFetchResult {
  final List<MaterialModel> materials;
  final String? errorMessage;

  const MaterialsFetchResult({
    this.materials = const [],
    this.errorMessage,
  });

  bool get isSuccess => errorMessage == null;
}

abstract final class MaterialsService {
  static List<dynamic>? _extractList(dynamic data) {
    if (data is List) return data;
    if (data is Map<String, dynamic>) {
      if (data['data'] is List) return data['data'] as List;
      if (data['items'] is List) return data['items'] as List;
      if (data['materials'] is List) return data['materials'] as List;
    }
    return null;
  }

  static Future<MaterialsFetchResult> fetchMaterials({
    required String condition,
    required String ageGroup,
  }) async {
    try {
      final response = await ApiManager.getData(
        url: EndPoints.materials,
        query: {
          'condition': condition,
          'ageGroup': ageGroup,
        },
      );

      final raw = _extractList(response.data);
      if (raw == null) return const MaterialsFetchResult();

      final items = raw
          .whereType<Map<String, dynamic>>()
          .map(
            (json) => MaterialModel.fromJson(
              json,
              fallbackCondition: condition,
              fallbackAgeGroup: ageGroup,
            ),
          )
          .toList();

      return MaterialsFetchResult(materials: items);
    } catch (e) {
      return MaterialsFetchResult(
        errorMessage: AppException.fromError(e).message,
      );
    }
  }
}
