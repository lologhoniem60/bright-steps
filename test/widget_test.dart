import 'package:bright_steps/config/theme/theme_manager.dart';
import 'package:bright_steps/core/prefs_manager/prefs_manager.dart';
import 'package:bright_steps/core/resources/routes_manager.dart';
import 'package:bright_steps/core/resources/strings_manager.dart';
import 'package:bright_steps/features/assessment/assessment_quiz_screen/assessment_quiz_screen.dart';
import 'package:bright_steps/features/assessment/child_assessment_screen/child_assessment_screen.dart';
import 'package:bright_steps/features/doctors/appointment_booked_screen/appointment_booked_screen.dart';
import 'package:bright_steps/features/doctors/available_appointments_screen/available_appointments_screen.dart';
import 'package:bright_steps/features/doctors/doctor_details_screen/doctor_details_screen.dart';
import 'package:bright_steps/features/doctors/doctor_reviews_screen/doctor_reviews_screen.dart';
import 'package:bright_steps/features/doctors/doctors_screen/doctors_screen.dart';
import 'package:bright_steps/features/doctors/doctors_service.dart';
import 'package:bright_steps/features/games/games_screen/games_screen.dart';
import 'package:bright_steps/features/kids_profile/child_profile_dashboard_screen/child_profile_dashboard_screen.dart';
import 'package:bright_steps/features/main_layout/tabs/faq/faq_screen.dart';
import 'package:bright_steps/features/main_layout/tabs/tips/tips_screen.dart';
import 'package:bright_steps/main.dart';
import 'package:bright_steps/models/doctor_model.dart';
import 'package:bright_steps/models/material_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('BrightStepsApp renders splash screen and navigates', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    await PrefsManager.init();

    await tester.pumpWidget(const BrightStepsApp());
    expect(find.text(StringsManager.skip), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 2300));
    await tester.pumpAndSettle();
  });

  testWidgets('All 5 Doctors screens render cleanly without layout overflow', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    await PrefsManager.init();

    final doctor = DoctorModel.mockDoctors.first;
    final booking = AppointmentBookingModel(
      doctor: doctor,
      dateLabel: doctor.availableDays.first.fullDateLabel,
      timeSlot: doctor.availableDays.first.slots.first,
    );

    Widget wrapScreen(Widget child) {
      return ScreenUtilPlusInit(
        designSize: const Size(452, 958),
        minTextAdapt: true,
        splitScreenMode: true,
        builder: (context, _) => MaterialApp(
          theme: ThemeManager.light,
          onGenerateRoute: RouteGenerator.getRoute,
          home: child,
        ),
      );
    }

    for (final viewport in const <Size>[
      Size(452, 958),
      Size(360, 780),
      Size(800, 600),
    ]) {
      tester.view.physicalSize = viewport;
      tester.view.devicePixelRatio = 1.0;

      for (final screen in <Widget>[
        const DoctorsScreen(
          initialDoctors: DoctorModel.mockDoctors,
          loadFromApi: false,
        ),
        DoctorDetailsScreen(doctor: doctor, loadFromApi: false),
        DoctorReviewsScreen(doctor: doctor, loadFromApi: false),
        AvailableAppointmentsScreen(doctor: doctor, loadFromApi: false),
        AppointmentBookedScreen(booking: booking),
        const TipsScreen(loadFromApi: false),
        const FaqScreen(),
        const GamesScreen(),
        const ChildProfileDashboardScreen(),
        const ChildAssessmentScreen(),
        const AssessmentQuizScreen(),
      ]) {
        await tester.pumpWidget(wrapScreen(screen));
        await tester.pumpAndSettle();
      }
    }
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });
  });

  test('DoctorModel.fromJson and combineDateAndTimeSlot map API data cleanly', () {
    final doctor = DoctorModel.fromJson(
      {
        'doctorId': 12,
        'fullName': 'Dr. Mona Tarek',
        'phone': '+201001234567',
        'clinicAddress': '15 Nasr St, Cairo',
        'govId': 1,
        'specialtyId': 2,
        'photoUrl': '/uploads/doctors/mona.png',
        'bio': 'Experienced ABA therapist.',
        'latitude': 30.0444,
        'longitude': 31.2357,
        'isActive': true,
        'rating': 4.9,
        'reviewsCount': 24,
      },
      specialtyNames: const {2: 'Behavioral Therapy (ABA)'},
      governorateNames: const {1: 'Cairo'},
    );

    expect(doctor.id, 12);
    expect(doctor.name, 'Dr. Mona Tarek');
    expect(doctor.governorate, 'Cairo');
    expect(doctor.primarySpecialty, 'Behavioral Therapy (ABA)');
    expect(doctor.resolvedPhotoUrl, endsWith('/uploads/doctors/mona.png'));
    expect(doctor.resolvedMapUrl, contains('30.0444,31.2357'));

    final day = AppointmentDayModel(
      shortDay: 'Mon',
      shortDate: '15/12',
      fullDateLabel: 'Monday, 15 December 2026',
      slots: const ['1:30 PM'],
      date: DateTime(2026, 12, 15),
    );
    final dt = DoctorsService.combineDateAndTimeSlot(day, '1:30 PM');
    expect(dt, DateTime(2026, 12, 15, 13, 30));

    final review = DoctorReviewModel.fromJson({
      'reviewId': 5,
      'childId': 10,
      'parentName': 'Amira Hassan',
      'rating': 5,
      'comment': 'Very patient and helpful doctor.',
      'createdAt': '2026-12-18T10:00:00Z',
    });
    expect(review.reviewId, 5);
    expect(review.childId, 10);
    expect(review.reviewerName, 'Amira Hassan');
    expect(review.rating, 5.0);
    expect(review.comment, 'Very patient and helpful doctor.');

    final availabilityDay = AppointmentDayModel.fromAvailabilityJson({
      'date': '2026-12-22T00:00:00',
      'dayName': 'Tuesday',
      'slots': [
        {'timeSlot': '09:00', 'isBooked': true},
        {'timeSlot': '09:30', 'isBooked': false},
      ],
    });
    expect(availabilityDay.shortDay, 'Tue');
    expect(availabilityDay.shortDate, '22/12');
    expect(availabilityDay.resolvedSlots.length, 2);
    expect(availabilityDay.firstAvailableSlot?.timeSlot, '09:30');
    expect(
      DoctorsService.combineDateAndTimeSlot(availabilityDay, '09:30'),
      DateTime(2026, 12, 22, 9, 30),
    );

    final now = DateTime.now();
    expect(
      MaterialModel.ageGroupFromBirthDate('${now.year - 4}-01-01'),
      '3-5',
    );
    expect(
      MaterialModel.ageGroupFromBirthDate('${now.year - 7}-01-01'),
      '6-8',
    );
    expect(
      MaterialModel.ageGroupFromBirthDate('${now.year - 10}-01-01'),
      '9-12',
    );

    final videoMaterial = MaterialModel.fromJson({
      'id': 1,
      'type': 'video',
      'title': 'Focus Games for ADHD',
      'fileUrl': 'https://www.youtube.com/watch?v=dQw4w9WgXcQ',
      'ageGroup': '6-8',
    }, fallbackCondition: 'adhd');
    expect(videoMaterial.kind, MaterialTypeKind.video);
    expect(
      videoMaterial.youtubeThumbnailUrl,
      'https://img.youtube.com/vi/dQw4w9WgXcQ/hqdefault.jpg',
    );
  });
}
