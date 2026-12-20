import 'package:flutter/material.dart';

import '../../features/assessment/assessment_quiz_screen/assessment_quiz_screen.dart';
import '../../features/assessment/child_assessment_screen/child_assessment_screen.dart';
import '../../features/auth/forget_password/forgot_password_screen.dart';
import '../../features/auth/forget_password/otp_verification_screen.dart';
import '../../features/auth/forget_password/password_reset_success_screen.dart';
import '../../features/auth/forget_password/reset_password_screen.dart';
import '../../features/auth/login_screen/login_screen.dart';
import '../../features/auth/register_screen/register_screen.dart';
import '../../features/doctors/appointment_booked_screen/appointment_booked_screen.dart';
import '../../features/doctors/available_appointments_screen/available_appointments_screen.dart';
import '../../features/doctors/doctor_details_screen/doctor_details_screen.dart';
import '../../features/doctors/doctor_reviews_screen/doctor_reviews_screen.dart';
import '../../features/doctors/doctors_screen/doctors_screen.dart';
import '../../features/games/games_screen/games_screen.dart';
import '../../features/kids_profile/child_profile_dashboard_screen/child_profile_dashboard_screen.dart';
import '../../features/kids_profile/children_list_screen/children_list_screen.dart';
import '../../features/kids_profile/kids_profile_screen/kids_profile_screen.dart';
import '../../features/kids_profile/select_child_screen/select_child_screen.dart';
import '../../features/main_layout/main_layout_screen.dart';
import '../../features/main_layout/tabs/faq/faq_screen.dart';
import '../../features/main_layout/tabs/more/more_screen.dart';
import '../../features/main_layout/tabs/tips/tips_screen.dart';
import '../../features/onboarding/onboarding_screen/onboarding_screen.dart';
import '../../features/splash/splash_screen/splash_screen.dart';
import '../../models/child_model.dart';
import '../../models/doctor_model.dart';
import 'strings_manager.dart';

class Routes {
  static const String splashRoute = "/";
  static const String onboardingRoute = "/onboarding";
  static const String loginRoute = "/login";
  static const String registerRoute = "/register";
  static const String kidsProfileRoute = "/kids-profile";
  static const String childrenListRoute = "/children-list";
  static const String selectChildRoute = "/select-child";
  static const String homeRoute = "/home";
  static const String forgotPasswordRoute = "/forgot-password";
  static const String otpRoute = "/otp";
  static const String resetPasswordRoute = "/reset-password";
  static const String passwordSuccessRoute = "/password-success";
  static const String tipsRoute = "/tips";
  static const String faqRoute = "/faq";
  static const String moreRoute = "/more";
  static const String doctorsRoute = "/doctors";
  static const String doctorDetailsRoute = "/doctor-details";
  static const String doctorReviewsRoute = "/doctor-reviews";
  static const String availableAppointmentsRoute = "/available-appointments";
  static const String appointmentBookedRoute = "/appointment-booked";
  static const String childProfileDashboardRoute = "/child-profile-dashboard";
  static const String gamesRoute = "/games";
  static const String childAssessmentRoute = "/child-assessment";
  static const String assessmentQuizRoute = "/assessment-quiz";
}

class RouteGenerator {
  static Route<dynamic> getRoute(RouteSettings settings) {
    switch (settings.name) {
      case Routes.splashRoute:
        return MaterialPageRoute(builder: (_) => const SplashScreen());
      case Routes.onboardingRoute:
        return MaterialPageRoute(builder: (_) => const OnboardingScreen());
      case Routes.loginRoute:
        return MaterialPageRoute(builder: (_) => const LoginScreen());
      case Routes.registerRoute:
        return MaterialPageRoute(builder: (_) => const RegisterScreen());
      case Routes.kidsProfileRoute:
        final child = settings.arguments as ChildModel?;
        return MaterialPageRoute(
          builder: (_) => KidsProfileScreen(existingChild: child),
        );
      case Routes.childrenListRoute:
        return MaterialPageRoute(builder: (_) => const ChildrenListScreen());
      case Routes.selectChildRoute:
        final children = settings.arguments as List<ChildModel>?;
        return MaterialPageRoute(
          builder: (_) => SelectChildScreen(initialChildren: children),
        );
      case Routes.homeRoute:
        return MaterialPageRoute(builder: (_) => const MainLayoutScreen());
      case Routes.forgotPasswordRoute:
        return MaterialPageRoute(builder: (_) => const ForgotPasswordScreen());
      case Routes.otpRoute:
        final email = settings.arguments as String? ?? '';
        return MaterialPageRoute(
          builder: (_) => OtpVerificationScreen(email: email),
        );
      case Routes.resetPasswordRoute:
        final args = settings.arguments as Map<String, String>?;
        return MaterialPageRoute(
          builder: (_) => ResetPasswordScreen(
            email: args?['email'] ?? '',
            code: args?['code'] ?? '',
          ),
        );
      case Routes.passwordSuccessRoute:
        return MaterialPageRoute(builder: (_) => const PasswordResetSuccessScreen());
      case Routes.tipsRoute:
        return MaterialPageRoute(builder: (_) => const TipsScreen());
      case Routes.faqRoute:
        return MaterialPageRoute(builder: (_) => const FaqScreen());
      case Routes.moreRoute:
        return MaterialPageRoute(builder: (_) => const MoreScreen());
      case Routes.doctorsRoute:
        return MaterialPageRoute(builder: (_) => const DoctorsScreen());
      case Routes.doctorDetailsRoute:
        final doctor = settings.arguments as DoctorModel? ??
            DoctorModel.mockDoctors.first;
        return MaterialPageRoute(
          builder: (_) => DoctorDetailsScreen(doctor: doctor),
        );
      case Routes.doctorReviewsRoute:
        final doctor = settings.arguments as DoctorModel? ??
            DoctorModel.mockDoctors.first;
        return MaterialPageRoute(
          builder: (_) => DoctorReviewsScreen(doctor: doctor),
        );
      case Routes.availableAppointmentsRoute:
        final doctor = settings.arguments as DoctorModel? ??
            DoctorModel.mockDoctors.first;
        return MaterialPageRoute(
          builder: (_) => AvailableAppointmentsScreen(doctor: doctor),
        );
      case Routes.appointmentBookedRoute:
        final booking = settings.arguments as AppointmentBookingModel? ??
            AppointmentBookingModel(
              doctor: DoctorModel.mockDoctors.first,
              dateLabel: DoctorModel.mockDoctors.first.availableDays.first.fullDateLabel,
              timeSlot: DoctorModel.mockDoctors.first.availableDays.first.slots.first,
            );
        return MaterialPageRoute(
          builder: (_) => AppointmentBookedScreen(booking: booking),
        );
      case Routes.childProfileDashboardRoute:
        final child = settings.arguments as ChildModel?;
        return MaterialPageRoute(
          builder: (_) => ChildProfileDashboardScreen(child: child),
        );
      case Routes.gamesRoute:
        return MaterialPageRoute(builder: (_) => const GamesScreen());
      case Routes.childAssessmentRoute:
        final child = settings.arguments as ChildModel?;
        return MaterialPageRoute(
          builder: (_) => ChildAssessmentScreen(child: child),
        );
      case Routes.assessmentQuizRoute:
        final args = settings.arguments as Map<String, dynamic>?;
        return MaterialPageRoute(
          builder: (_) => AssessmentQuizScreen(
            assessmentTitle: args?['title'] as String?,
            child: args?['child'] as ChildModel?,
          ),
        );
      default:
        return unDefinedRoute();
    }
  }

  static Route<dynamic> unDefinedRoute() {
    return MaterialPageRoute(
      builder: (_) => Scaffold(
        appBar: AppBar(
          title: const Text(StringsManager.noRouteFound),
        ),
        body: const Center(child: Text(StringsManager.noRouteFound)),
      ),
    );
  }
}
