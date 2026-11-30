import 'package:shared_preferences/shared_preferences.dart';

class PrefsManager {
  static late SharedPreferences _sharedPreferences;

  static Future<void> init() async {
    _sharedPreferences = await SharedPreferences.getInstance();
  }

  static const String _isOnboardingSeenKey = 'IS_ONBOARDING_SEEN';
  static const String _parentIdKey = 'PARENT_ID';
  static const String _fullNameKey = 'FULL_NAME';
  static const String _emailKey = 'EMAIL';
  static const String _phoneKey = 'PHONE';
  static const String _childIdKey = 'CHILD_ID';
  static const String _childNameKey = 'CHILD_NAME';
  static const String _childGenderKey = 'CHILD_GENDER';
  static const String _childBirthDateKey = 'CHILD_BIRTH_DATE';
  static const String _childAvatarIdKey = 'CHILD_AVATAR_ID';

  static Future<bool> setOnboardingSeen(bool seen) async {
    return await _sharedPreferences.setBool(_isOnboardingSeenKey, seen);
  }

  static bool isOnboardingSeen() {
    return _sharedPreferences.getBool(_isOnboardingSeenKey) ?? false;
  }

  static Future<void> saveUserData({
    int? parentId,
    String? fullName,
    String? email,
    String? phone,
  }) async {
    if (parentId != null) await _sharedPreferences.setInt(_parentIdKey, parentId);
    if (fullName != null) await _sharedPreferences.setString(_fullNameKey, fullName);
    if (email != null) await _sharedPreferences.setString(_emailKey, email);
    if (phone != null) await _sharedPreferences.setString(_phoneKey, phone);
  }

  static int? getParentId() => _sharedPreferences.getInt(_parentIdKey);
  static String? getFullName() => _sharedPreferences.getString(_fullNameKey);
  static String? getEmail() => _sharedPreferences.getString(_emailKey);
  static String? getPhone() => _sharedPreferences.getString(_phoneKey);

  static Future<void> saveChildData({
    int? childId,
    String? name,
    String? gender,
    String? birthDate,
    String? avatarId,
  }) async {
    if (childId != null) await _sharedPreferences.setInt(_childIdKey, childId);
    if (name != null) await _sharedPreferences.setString(_childNameKey, name);
    if (gender != null) await _sharedPreferences.setString(_childGenderKey, gender);
    if (birthDate != null) {
      await _sharedPreferences.setString(_childBirthDateKey, birthDate);
    }
    if (avatarId != null) {
      await _sharedPreferences.setString(_childAvatarIdKey, avatarId);
    }
  }

  static int? getChildId() => _sharedPreferences.getInt(_childIdKey);
  static String? getChildName() => _sharedPreferences.getString(_childNameKey);
  static String? getChildGender() => _sharedPreferences.getString(_childGenderKey);
  static String? getChildBirthDate() => _sharedPreferences.getString(_childBirthDateKey);
  static String? getChildAvatarId() => _sharedPreferences.getString(_childAvatarIdKey);

  static Future<void> clearChildData() async {
    await _sharedPreferences.remove(_childIdKey);
    await _sharedPreferences.remove(_childNameKey);
    await _sharedPreferences.remove(_childGenderKey);
    await _sharedPreferences.remove(_childBirthDateKey);
    await _sharedPreferences.remove(_childAvatarIdKey);
  }

  static Future<void> clearUserData() async {
    await _sharedPreferences.remove(_parentIdKey);
    await _sharedPreferences.remove(_fullNameKey);
    await _sharedPreferences.remove(_emailKey);
    await _sharedPreferences.remove(_phoneKey);
    await clearChildData();
  }
}
