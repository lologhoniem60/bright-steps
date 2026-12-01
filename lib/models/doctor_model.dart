import '../core/resources/assets_manager.dart';

class DoctorReviewModel {
  final String reviewerName;
  final String reviewerAvatar;
  final String date;
  final double rating;
  final String comment;
  final int likesCount;

  const DoctorReviewModel({
    required this.reviewerName,
    required this.reviewerAvatar,
    required this.date,
    required this.rating,
    required this.comment,
    required this.likesCount,
  });
}

class AppointmentDayModel {
  final String shortDay;
  final String shortDate;
  final String fullDateLabel;
  final List<String> slots;

  const AppointmentDayModel({
    required this.shortDay,
    required this.shortDate,
    required this.fullDateLabel,
    required this.slots,
  });
}

class DoctorModel {
  final int id;
  final String name;
  final String primarySpecialty;
  final List<String> specialties;
  final String governorate;
  final String clinicAddress;
  final String phone;
  final String about;
  final double rating;
  final int reviewsCount;
  final String avatarAsset;
  final List<DoctorReviewModel> reviews;
  final List<AppointmentDayModel> availableDays;

  const DoctorModel({
    required this.id,
    required this.name,
    required this.primarySpecialty,
    required this.specialties,
    required this.governorate,
    required this.clinicAddress,
    required this.phone,
    required this.about,
    required this.rating,
    required this.reviewsCount,
    required this.avatarAsset,
    required this.reviews,
    required this.availableDays,
  });

  static const List<String> specialtyFilters = [
    'All',
    'Psychologist',
    'Speech Therapist',
    'Behavioral Specialist',
    'Pediatrician',
  ];

  static const List<String> governorates = [
    'All Governorates',
    'Cairo',
    'Giza',
    'Alexandria',
  ];

  static const List<DoctorModel> mockDoctors = [
    DoctorModel(
      id: 1,
      name: 'Dr. Maryam Ahmed',
      primarySpecialty: 'Psychologist',
      specialties: ['Psychologist', 'Child Counseling', 'Cognitive Therapy'],
      governorate: 'Cairo',
      clinicAddress: 'Dr. Maryam Clinic, Nasr City, Cairo, Egypt',
      phone: '+20 100 234 5678',
      about:
          'Dr. Maryam Ahmed is a child psychologist with over 7 years of experience supporting children with emotional development, anxiety, and social communication skills.',
      rating: 4.8,
      reviewsCount: 96,
      avatarAsset: AssetsManager.doctorMaryam,
      reviews: [
        DoctorReviewModel(
          reviewerName: 'Amira Hassan',
          reviewerAvatar: AssetsManager.reviewerAmira,
          date: 'October 20, 2026',
          rating: 5.0,
          comment: 'Dr. Maryam is very kind and always helps our child feel comfortable.',
          likesCount: 24,
        ),
        DoctorReviewModel(
          reviewerName: 'Duaa Mohamed',
          reviewerAvatar: AssetsManager.reviewerDuaa,
          date: 'October 15, 2026',
          rating: 5.0,
          comment: 'An excellent specialist with clear and practical guidance for parents.',
          likesCount: 19,
        ),
      ],
      availableDays: [
        AppointmentDayModel(
          shortDay: 'Sat',
          shortDate: '26/10',
          fullDateLabel: 'Saturday, 26 October 2026',
          slots: ['9:00 AM', '10:30 AM', '12:30 PM'],
        ),
        AppointmentDayModel(
          shortDay: 'Sun',
          shortDate: '27/10',
          fullDateLabel: 'Sunday, 27 October 2026',
          slots: ['9:00 AM', '11:00 AM', '1:00 PM'],
        ),
        AppointmentDayModel(
          shortDay: 'Mon',
          shortDate: '28/10',
          fullDateLabel: 'Monday, 28 October 2026',
          slots: ['10:00 AM', '12:00 PM', '3:00 PM'],
        ),
      ],
    ),
    DoctorModel(
      id: 2,
      name: 'Dr. Karim Abdullah',
      primarySpecialty: 'Speech Therapist',
      specialties: ['Speech Therapist', 'Language Delays', 'Communication Skills'],
      governorate: 'Giza',
      clinicAddress: 'Dr. Karim Abdullah Clinic, Mohandessin, Giza, Egypt',
      phone: '+20 101 876 5432',
      about:
          'Dr. Karim Abdullah is a qualified speech therapist with over 6 years of experience in helping children with speech and language delays, improving communication skills.',
      rating: 4.7,
      reviewsCount: 112,
      avatarAsset: AssetsManager.doctorKarim,
      reviews: [
        DoctorReviewModel(
          reviewerName: 'Amira Hassan',
          reviewerAvatar: AssetsManager.reviewerAmira,
          date: 'November 20, 2026',
          rating: 5.0,
          comment: 'Dr. Karim is an awesome specialist, always supportive and encouraging.',
          likesCount: 31,
        ),
        DoctorReviewModel(
          reviewerName: 'Duaa Mohamed',
          reviewerAvatar: AssetsManager.reviewerDuaa,
          date: 'November 15, 2026',
          rating: 4.5,
          comment: 'The sessions were very dedicated, and our child made huge progress.',
          likesCount: 22,
        ),
        DoctorReviewModel(
          reviewerName: 'Heba Ahmed',
          reviewerAvatar: AssetsManager.reviewerHeba,
          date: 'November 8, 2026',
          rating: 5.0,
          comment: 'An amazing doctor with a great way of explaining exercises.',
          likesCount: 18,
        ),
      ],
      availableDays: [
        AppointmentDayModel(
          shortDay: 'Sat',
          shortDate: '28/11',
          fullDateLabel: 'Saturday, 28 November 2026',
          slots: ['9:00 AM', '10:30 AM', '12:30 PM'],
        ),
        AppointmentDayModel(
          shortDay: 'Sun',
          shortDate: '29/11',
          fullDateLabel: 'Sunday, 29 November 2026',
          slots: ['9:00 AM', '11:00 AM', '1:00 PM'],
        ),
        AppointmentDayModel(
          shortDay: 'Mon',
          shortDate: '30/11',
          fullDateLabel: 'Monday, 30 November 2026',
          slots: ['10:00 AM', '12:00 PM', '3:00 PM'],
        ),
      ],
    ),
    DoctorModel(
      id: 3,
      name: 'Dr. Sarah Nabil',
      primarySpecialty: 'Behavioral Specialist',
      specialties: [
        'Behavioral Specialist',
        'Special Education',
        'Speech & Language Therapy',
      ],
      governorate: 'Alexandria',
      clinicAddress: 'Dr. Sarah Nabil Clinic, Smouha, Alexandria, Egypt',
      phone: '+20 102 345 6789',
      about:
          'Dr. Sarah Nabil is a behavioral specialist with over 8 years of experience in behavior modification, positive parenting, and special education for children with different needs.',
      rating: 4.9,
      reviewsCount: 128,
      avatarAsset: AssetsManager.doctorSarah,
      reviews: [
        DoctorReviewModel(
          reviewerName: 'Amira Hassan',
          reviewerAvatar: AssetsManager.reviewerAmira,
          date: 'October 20, 2026',
          rating: 5.0,
          comment: 'Dr. Sarah is very kind and always helps us.',
          likesCount: 38,
        ),
        DoctorReviewModel(
          reviewerName: 'Duaa Mohamed',
          reviewerAvatar: AssetsManager.reviewerDuaa,
          date: 'October 15, 2026',
          rating: 5.0,
          comment: 'An excellent specialist, and a wonderful session every time.',
          likesCount: 27,
        ),
        DoctorReviewModel(
          reviewerName: 'Heba Ahmed',
          reviewerAvatar: AssetsManager.reviewerHeba,
          date: 'October 1, 2026',
          rating: 5.0,
          comment: 'A wonderful experience with Dr. Sarah.',
          likesCount: 21,
        ),
      ],
      availableDays: [
        AppointmentDayModel(
          shortDay: 'Sat',
          shortDate: '26/10',
          fullDateLabel: 'Saturday, 26 October 2026',
          slots: ['9:00 AM', '10:30 AM', '12:30 PM'],
        ),
        AppointmentDayModel(
          shortDay: 'Sun',
          shortDate: '27/10',
          fullDateLabel: 'Sunday, 27 October 2026',
          slots: ['9:00 AM', '11:00 AM', '1:00 PM'],
        ),
        AppointmentDayModel(
          shortDay: 'Mon',
          shortDate: '28/10',
          fullDateLabel: 'Monday, 28 October 2026',
          slots: ['10:00 AM', '12:00 PM', '3:00 PM'],
        ),
      ],
    ),
  ];
}

class AppointmentBookingModel {
  final DoctorModel doctor;
  final String dateLabel;
  final String timeSlot;

  const AppointmentBookingModel({
    required this.doctor,
    required this.dateLabel,
    required this.timeSlot,
  });
}
