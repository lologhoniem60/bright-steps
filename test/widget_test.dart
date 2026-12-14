import 'package:bright_steps/config/theme/theme_manager.dart';
import 'package:bright_steps/core/prefs_manager/prefs_manager.dart';
import 'package:bright_steps/core/resources/routes_manager.dart';
import 'package:bright_steps/core/resources/strings_manager.dart';
import 'package:bright_steps/features/doctors/appointment_booked_screen/appointment_booked_screen.dart';
import 'package:bright_steps/features/doctors/available_appointments_screen/available_appointments_screen.dart';
import 'package:bright_steps/features/doctors/doctor_details_screen/doctor_details_screen.dart';
import 'package:bright_steps/features/doctors/doctor_reviews_screen/doctor_reviews_screen.dart';
import 'package:bright_steps/features/doctors/doctors_screen/doctors_screen.dart';
import 'package:bright_steps/features/doctors/doctors_service.dart';
import 'package:bright_steps/main.dart';
import 'package:bright_steps/models/doctor_model.dart';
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
        DoctorDetailsScreen(doctor: doctor),
        DoctorReviewsScreen(doctor: doctor),
        AvailableAppointmentsScreen(doctor: doctor),
        AppointmentBookedScreen(booking: booking),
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
  });
}
