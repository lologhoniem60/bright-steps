import 'package:dio/dio.dart';

import '../../core/api/api_manager.dart';
import '../../core/api/end_points.dart';
import '../../core/prefs_manager/prefs_manager.dart';
import '../../models/child_model.dart';

class ChildActionResult {
  final ChildModel? child;
  final String? errorMessage;

  const ChildActionResult({this.child, this.errorMessage});

  bool get isSuccess => child != null && errorMessage == null;
}

abstract final class KidsProfileService {
  static String formatApiDate(DateTime date) {
    final year = date.year.toString().padLeft(4, '0');
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '$year-$month-$day';
  }

  static Future<void> selectChild(ChildModel child) async {
    await _cacheChild(child);
  }

  static ChildModel? resolveSelectedChild(List<ChildModel> children) {
    if (children.isEmpty) return null;
    final selectedId = PrefsManager.getChildId();
    if (selectedId != null) {
      for (final child in children) {
        if (child.childId == selectedId) return child;
      }
    }
    return children.first;
  }

  static Future<List<ChildModel>> getChildrenByParent(int parentId) async {
    try {
      final response = await ApiManager.getData(
        url: EndPoints.children,
        query: {'parentId': parentId},
      );

      if (response.data is List) {
        final children = (response.data as List)
            .whereType<Map<String, dynamic>>()
            .map(ChildModel.fromJson)
            .toList();

        if (children.isNotEmpty) {
          final selectedId = PrefsManager.getChildId();
          ChildModel? matched;
          if (selectedId != null) {
            for (final child in children) {
              if (child.childId == selectedId) {
                matched = child;
                break;
              }
            }
          }
          if (matched != null) {
            await _cacheChild(matched);
          } else if (children.length == 1) {
            await _cacheChild(children.first);
          }
        }
        return children;
      }
      return const [];
    } catch (_) {
      return const [];
    }
  }

  static Future<ChildActionResult> createChild({
    required String name,
    required String gender,
    required DateTime birthDate,
    required String avatarId,
    required int parentId,
    String? conditionType,
  }) async {
    try {
      final response = await ApiManager.postData(
        url: EndPoints.children,
        data: {
          'name': name.trim(),
          'gender': gender,
          'birthDate': formatApiDate(birthDate),
          'conditionType': conditionType,
          'avatarId': avatarId,
          'parentId': parentId,
        },
      );

      if (response.data is Map<String, dynamic>) {
        final child = ChildModel.fromJson(response.data as Map<String, dynamic>);
        await _cacheChild(child);
        return ChildActionResult(child: child);
      }

      return const ChildActionResult(
        errorMessage: 'Unexpected response from server.',
      );
    } on DioException catch (e) {
      return ChildActionResult(errorMessage: _extractError(e));
    } catch (e) {
      return ChildActionResult(errorMessage: e.toString());
    }
  }

  static Future<ChildActionResult> updateChild({
    required int childId,
    required String name,
    required String gender,
    required DateTime birthDate,
    required String avatarId,
    required int parentId,
    String? conditionType,
  }) async {
    try {
      final response = await ApiManager.putData(
        url: '${EndPoints.children}/$childId',
        data: {
          'name': name.trim(),
          'gender': gender,
          'birthDate': formatApiDate(birthDate),
          'conditionType': conditionType,
          'avatarId': avatarId,
          'parentId': parentId,
        },
      );

      if (response.data is Map<String, dynamic>) {
        final child = ChildModel.fromJson(response.data as Map<String, dynamic>);
        await _cacheChild(child);
        return ChildActionResult(child: child);
      }

      final fallback = ChildModel(
        childId: childId,
        name: name.trim(),
        gender: gender,
        birthDate: formatApiDate(birthDate),
        conditionType: conditionType,
        avatarId: avatarId,
        parentId: parentId,
      );
      await _cacheChild(fallback);
      return ChildActionResult(child: fallback);
    } on DioException catch (e) {
      return ChildActionResult(errorMessage: _extractError(e));
    } catch (e) {
      return ChildActionResult(errorMessage: e.toString());
    }
  }

  static Future<String?> deleteChild(int childId) async {
    try {
      await ApiManager.deleteData(url: '${EndPoints.children}/$childId');
      if (PrefsManager.getChildId() == childId) {
        await PrefsManager.clearChildData();
      }
      return null;
    } on DioException catch (e) {
      return _extractError(e);
    } catch (e) {
      return e.toString();
    }
  }

  static Future<void> _cacheChild(ChildModel child) async {
    await PrefsManager.saveChildData(
      childId: child.childId,
      name: child.name,
      gender: child.gender,
      birthDate: child.birthDate,
      avatarId: child.avatarId,
    );
  }

  static String _extractError(DioException e) {
    final data = e.response?.data;
    if (data is Map<String, dynamic>) {
      if (data['message'] is String) return data['message'] as String;
      if (data['title'] is String) return data['title'] as String;
      final errors = data['errors'];
      if (errors is Map && errors.isNotEmpty) {
        final first = errors.values.first;
        if (first is List && first.isNotEmpty) return first.first.toString();
        return first.toString();
      }
    }
    if (data is String && data.trim().isNotEmpty) return data.trim();
    return e.message ?? 'Something went wrong. Please try again.';
  }
}
