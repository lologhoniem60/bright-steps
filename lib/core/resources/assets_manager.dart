abstract final class AssetsManager {
  static const String basePath = 'assets/images';
  static const String onboardingSupport = '$basePath/onboarding_support.jpeg';
  static const String onboardingSpeech = '$basePath/onboarding_speech.jpeg';
  static const String onboardingPotential = '$basePath/onboarding_potential.png';
  static const String splashLogo = '$basePath/splash_logo.png';
  static const String appLogo = '$basePath/app_logo.png';
  static const String authLogo = '$basePath/auth_logo.png';

  static const String avatar1 = '$basePath/avatar_1.png';
  static const String avatar2 = '$basePath/avatar_2.png';
  static const String avatar3 = '$basePath/avatar_3.png';
  static const String avatar4 = '$basePath/avatar_4.png';
  static const String avatar5 = '$basePath/avatar_5.png';
  static const String avatar6 = '$basePath/avatar_6.png';

  static const Map<String, String> avatarIdToAsset = {
    'avatar_1': avatar1,
    'avatar_2': avatar2,
    'avatar_3': avatar3,
    'avatar_4': avatar4,
    'avatar_5': avatar5,
    'avatar_6': avatar6,
  };

  static String avatarIdFromAsset(String assetPath) {
    for (final entry in avatarIdToAsset.entries) {
      if (entry.value == assetPath || entry.key == assetPath) {
        return entry.key;
      }
    }
    return 'avatar_3';
  }

  static int avatarIntFromId(String? avatarId) {
    if (avatarId == null || avatarId.isEmpty) return 3;
    final parsed = int.tryParse(avatarId);
    if (parsed != null && parsed >= 1 && parsed <= 6) return parsed;
    final match = RegExp(r'(\d+)').firstMatch(avatarId);
    if (match != null) {
      final numVal = int.tryParse(match.group(1)!);
      if (numVal != null && numVal >= 1 && numVal <= 6) return numVal;
    }
    return 3;
  }

  static String assetFromAvatarId(String? avatarId) {
    if (avatarId == null || avatarId.isEmpty) return avatar3;
    if (avatarIdToAsset.containsKey(avatarId)) {
      return avatarIdToAsset[avatarId]!;
    }
    if (avatarIdToAsset.containsValue(avatarId)) {
      return avatarId;
    }
    final numVal = int.tryParse(avatarId);
    if (numVal != null && avatarIdToAsset.containsKey('avatar_$numVal')) {
      return avatarIdToAsset['avatar_$numVal']!;
    }
    return avatar3;
  }

  static const String childAssessment = '$basePath/child_assessment.png';
  static const String createNewPassword = '$basePath/create_new_password.png';
  static const String doctors = '$basePath/doctors.png';
  static const String everyWord = '$basePath/every_word.png';
  static const String forgetPassword = '$basePath/forget_password.png';
  static const String games = '$basePath/games.png';
  static const String passwordResetSuccessfully = '$basePath/password_reset_successfully.png';
  static const String verifyCode = '$basePath/verify_code.png';

  static const String doctorHeaderBanner = '$basePath/doctor_header_banner.png';
  static const String doctorMaryam = '$basePath/doctor_maryam.png';
  static const String doctorKarim = '$basePath/doctor_karim.png';
  static const String doctorSarah = '$basePath/doctor_sarah.png';
  static const String doctorOmar = '$basePath/doctor_omar.png';
  static const String doctorAdam = '$basePath/doctor_adam.png';
  static const String clinicMapPreview = '$basePath/clinic_map_preview.png';
  static const String reviewerAmira = '$basePath/reviewer_amira.png';
  static const String reviewerDuaa = '$basePath/reviewer_duaa.png';
  static const String reviewerHeba = '$basePath/reviewer_heba.png';
  static const String appointmentBookedCalendar = '$basePath/appointment_booked_calendar.png';
  static const String appointmentBookedCheck = '$basePath/appointment_booked_check.png';
  static const String figmaStarGold = '$basePath/figma_star_gold.png';
  static const String figmaSearchIcon = '$basePath/figma_search_icon.png';
  static const String figmaHomeIcon = '$basePath/figma_home_icon.png';
  static const String figmaNavFavorites = '$basePath/figma_nav_favorites.png';
  static const String figmaNavArticles = '$basePath/figma_nav_articles.png';
  static const String figmaNavMore = '$basePath/figma_nav_more.png';
  static const String figmaPhoneIcon = '$basePath/figma_phone_icon.png';
  static const String figmaStethoscopeIcon = '$basePath/figma_stethoscope_icon.png';
  static const String figmaBodyIcon = '$basePath/figma_body_icon.png';
  static const String figmaBriefcaseIcon = '$basePath/figma_briefcase_icon.png';
  static const String figmaThumbUpIcon = '$basePath/figma_thumb_up_icon.png';
  static const String figmaReviewBoardIcon = '$basePath/figma_review_board_icon.png';
  static const String figmaReviewHeartIcon = '$basePath/figma_review_heart_icon.png';
  static const String figmaCyanBar = '$basePath/figma_cyan_bar.png';
  static const String figmaWritePenIcon = '$basePath/figma_write_pen_icon.png';
  static const String figmaTelegramSendIcon = '$basePath/figma_telegram_send_icon.png';
  static const String figmaClockIcon = '$basePath/figma_clock_icon.png';
  static const String figmaCalendarIcon = '$basePath/figma_calendar_icon.png';
}
