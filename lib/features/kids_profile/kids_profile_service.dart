import '../../core/api/api_manager.dart';
import '../../core/api/end_points.dart';
import '../../core/errors/app_exceptions.dart';
import '../../core/prefs_manager/prefs_manager.dart';
import '../../core/resources/assets_manager.dart';
import '../../models/child_model.dart';

class ChildActionResult {
  final ChildModel? child;
  final String? errorMessage;

  const ChildActionResult({this.child, this.errorMessage});

  bool get isSuccess => child != null && errorMessage == null;
}

class ChildrenFetchResult {
  final List<ChildModel> children;
  final String? errorMessage;

  const ChildrenFetchResult({
    this.children = const [],
    this.errorMessage,
  });

  bool get isSuccess => errorMessage == null;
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

  static Future<ChildrenFetchResult> fetchChildrenByParent(int parentId) async {
    try {
      final response = await ApiManager.getData(
        url: EndPoints.children,
        query: {'parentId': parentId},
      );

      final rawList = response.data is List
          ? response.data as List
          : (response.data is Map<String, dynamic> &&
                  response.data['data'] is List
              ? response.data['data'] as List
              : null);

      if (rawList != null) {
        final children = rawList
            .whereType<Map<String, dynamic>>()
            .map(ChildModel.fromJson)
            .where((c) => c.parentId == parentId)
            .map((c) {
              if (c.avatarId == null || c.avatarId!.isEmpty) {
                final savedAvatar = PrefsManager.getChildAvatarById(c.childId);
                if (savedAvatar != null) {
                  return c.copyWith(avatarId: savedAvatar);
                }
              }
              return c;
            })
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
        return ChildrenFetchResult(children: children);
      }
      return const ChildrenFetchResult();
    } catch (e) {
      return ChildrenFetchResult(
        errorMessage: AppException.fromError(e).message,
      );
    }
  }

  static Future<List<ChildModel>> getChildrenByParent(int parentId) async {
    final result = await fetchChildrenByParent(parentId);
    return result.children;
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
          'avatarId': AssetsManager.avatarIntFromId(avatarId),
          'parentId': parentId,
        },
      );

      final map = response.data is Map<String, dynamic>
          ? (response.data['data'] is Map<String, dynamic>
              ? response.data['data'] as Map<String, dynamic>
              : response.data as Map<String, dynamic>)
          : null;

      if (map != null) {
        var child = ChildModel.fromJson(map);
        if (child.avatarId == null || child.avatarId!.isEmpty) {
          child = child.copyWith(avatarId: avatarId);
        }
        await PrefsManager.saveChildAvatarById(child.childId, avatarId);
        if (PrefsManager.getChildId() == null) {
          await _cacheChild(child);
        }
        return ChildActionResult(child: child);
      }

      return const ChildActionResult(
        errorMessage: 'Unexpected response from server.',
      );
    } catch (e) {
      return ChildActionResult(errorMessage: AppException.fromError(e).message);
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
          'childId': childId,
          'name': name.trim(),
          'gender': gender,
          'birthDate': formatApiDate(birthDate),
          'conditionType': conditionType,
          'avatarId': AssetsManager.avatarIntFromId(avatarId),
          'parentId': parentId,
        },
      );

      final map = response.data is Map<String, dynamic>
          ? (response.data['data'] is Map<String, dynamic>
              ? response.data['data'] as Map<String, dynamic>
              : response.data as Map<String, dynamic>)
          : null;

      if (map != null) {
        var child = ChildModel.fromJson(map);
        if (child.avatarId == null || child.avatarId!.isEmpty) {
          child = child.copyWith(avatarId: avatarId);
        }
        await PrefsManager.saveChildAvatarById(child.childId, avatarId);
        if (PrefsManager.getChildId() == null ||
            PrefsManager.getChildId() == child.childId) {
          await _cacheChild(child);
        }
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
      await PrefsManager.saveChildAvatarById(fallback.childId, avatarId);
      if (PrefsManager.getChildId() == null ||
          PrefsManager.getChildId() == fallback.childId) {
        await _cacheChild(fallback);
      }
      return ChildActionResult(child: fallback);
    } catch (e) {
      return ChildActionResult(errorMessage: AppException.fromError(e).message);
    }
  }

  static Future<String?> deleteChild(int childId) async {
    try {
      await ApiManager.deleteData(url: '${EndPoints.children}/$childId');
      if (PrefsManager.getChildId() == childId) {
        await PrefsManager.clearChildData();
      }
      return null;
    } catch (e) {
      return AppException.fromError(e).message;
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
}
