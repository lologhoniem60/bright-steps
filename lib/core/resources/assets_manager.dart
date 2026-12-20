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

  static const String figmaTipCommunicate = '$basePath/figma_tip_communicate.png';
  static const String figmaTipListening = '$basePath/figma_tip_listening.png';
  static const String figmaTipSpeech = '$basePath/figma_tip_speech.png';
  static const String figmaTipPlay = '$basePath/figma_tip_play.png';
  static const String figmaTipsBannerMomChild =
      '$basePath/figma_tips_banner_mom_child.png';
  static const String figmaIconEar = '$basePath/figma_icon_ear.png';
  static const String figmaIconChat = '$basePath/figma_icon_chat.png';
  static const String figmaIconStar3d = '$basePath/figma_icon_star_3d.png';
  static const String figmaNavHomeBlue = '$basePath/figma_nav_home_blue.png';
  static const String figmaNavTipsBulb = '$basePath/figma_nav_tips_bulb.png';
  static const String figmaNavFaqBox = '$basePath/figma_nav_faq_box.png';
  static const String figmaNavMoreDots = '$basePath/figma_nav_more_dots.png';

  static const String figmaAssessmentBoy = '$basePath/figma_assessment_boy.png';
  static const String figmaTrophyGold = '$basePath/figma_trophy_gold.png';
  static const String figmaQuizPictureMatching =
      '$basePath/figma_quiz_picture_matching.png';
  static const String figmaQuizListening = '$basePath/figma_quiz_listening.png';
  static const String figmaQuizPronunciation =
      '$basePath/figma_quiz_pronunciation.png';
  static const String figmaQuizShapes = '$basePath/figma_quiz_shapes.png';
  static const String figmaQuizNumbers = '$basePath/figma_quiz_numbers.png';
  static const String figmaQuizColors = '$basePath/figma_quiz_colors.png';
  static const String figmaPlayGreen = '$basePath/figma_play_green.png';
  static const String figmaPlayBlue = '$basePath/figma_play_blue.png';
  static const String figmaPlayPink = '$basePath/figma_play_pink.png';
  static const String figmaPlayOrange = '$basePath/figma_play_orange.png';
  static const String figmaPlayTeal = '$basePath/figma_play_teal.png';
  static const String figmaPlayPurple = '$basePath/figma_play_purple.png';

  static const String figmaProfileBoyAvatar =
      '$basePath/figma_profile_boy_avatar.png';
  static const String figmaIconPuzzleBlue =
      '$basePath/figma_icon_puzzle_blue.png';
  static const String figmaIconCalendarAge =
      '$basePath/figma_icon_calendar_age.png';
  static const String figmaIconEditPen = '$basePath/figma_icon_edit_pen.png';
  static const String figmaIconGamepad = '$basePath/figma_icon_gamepad.png';
  static const String figmaIconCheckGreen =
      '$basePath/figma_icon_check_green.png';
  static const String figmaIconExamClipboard =
      '$basePath/figma_icon_exam_clipboard.png';
  static const String figmaIconBarChart = '$basePath/figma_icon_bar_chart.png';
  static const String figmaIconTrendUp = '$basePath/figma_icon_trend_up.png';
  static const String figmaIconPuzzleMini =
      '$basePath/figma_icon_puzzle_mini.png';
  static const String figmaIconMemoryMini =
      '$basePath/figma_icon_memory_mini.png';
  static const String figmaIconHeartRed = '$basePath/figma_icon_heart_red.png';
  static const String figmaIconCuteStar = '$basePath/figma_icon_cute_star.png';

  static const String figmaGamesBg = '$basePath/figma_games_bg.png';
  static const String figmaCondAutism = '$basePath/figma_cond_autism.png';
  static const String figmaCondDownSyndrome =
      '$basePath/figma_cond_down_syndrome.png';
  static const String figmaCondAdhd = '$basePath/figma_cond_adhd.png';
  static const String figmaCondSpeechDelay =
      '$basePath/figma_cond_speech_delay.png';
  static const String figmaGamePuzzleFun =
      '$basePath/figma_game_puzzle_fun.png';
  static const String figmaGameShapeMatch =
      '$basePath/figma_game_shape_match.png';
  static const String figmaGameMemory = '$basePath/figma_game_memory.png';
  static const String figmaGameColoring = '$basePath/figma_game_coloring.png';
  static const String figmaGameSorting = '$basePath/figma_game_sorting.png';
  static const String figmaGameNumbers = '$basePath/figma_game_numbers.png';

  static const String figmaFaqBoy = '$basePath/figma_faq_boy.png';
  static const String figmaFaqGirl = '$basePath/figma_faq_girl.png';
  static const String figmaFaqTabAutism = '$basePath/figma_faq_tab_autism.png';
  static const String figmaFaqTabAdhd = '$basePath/figma_faq_tab_adhd.png';
  static const String figmaFaqTabSpeech = '$basePath/figma_faq_tab_speech.png';
  static const String figmaFaqQ1Signs = '$basePath/figma_faq_q1_signs.png';
  static const String figmaFaqQ2Upset = '$basePath/figma_faq_q2_upset.png';
  static const String figmaFaqQ3Risks = '$basePath/figma_faq_q3_risks.png';
  static const String figmaFaqQ4Help = '$basePath/figma_faq_q4_help.png';
  static const String figmaFaqQ5Friends = '$basePath/figma_faq_q5_friends.png';
  static const String figmaFaqQ6Cooperation =
      '$basePath/figma_faq_q6_cooperation.png';

  static const String figmaCloudsStarFooter =
      '$basePath/figma_clouds_star_footer.png';
  static const String figmaQuizLionFull = '$basePath/figma_quiz_lion_full.png';
  static const String figmaQuizLionHead = '$basePath/figma_quiz_lion_head.png';
  static const String figmaQuizCat = '$basePath/figma_quiz_cat.png';
  static const String figmaQuizDog = '$basePath/figma_quiz_dog.png';
  static const String figmaQuizElephant = '$basePath/figma_quiz_elephant.png';
}
