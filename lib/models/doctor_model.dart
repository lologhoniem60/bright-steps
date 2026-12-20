import '../core/api/end_points.dart';
import '../core/resources/assets_manager.dart';

class SpecialtyModel {
  final int specialtyId;
  final String specialtyName;
  final String? description;

  const SpecialtyModel({
    required this.specialtyId,
    required this.specialtyName,
    this.description,
  });

  factory SpecialtyModel.fromJson(Map<String, dynamic> json) {
    return SpecialtyModel(
      specialtyId: (json['specialtyId'] as num?)?.toInt() ?? 0,
      specialtyName: (json['specialtyName'] as String?)?.trim() ?? '',
      description: (json['description'] as String?)?.trim(),
    );
  }
}

class GovernorateModel {
  final int govId;
  final String govName;

  const GovernorateModel({
    required this.govId,
    required this.govName,
  });

  factory GovernorateModel.fromJson(Map<String, dynamic> json) {
    return GovernorateModel(
      govId: (json['govId'] as num?)?.toInt() ?? 0,
      govName: (json['govName'] as String?)?.trim() ?? '',
    );
  }
}

class ConsultationModel {
  final int consultationId;
  final int parentId;
  final int doctorId;
  final int? childId;
  final DateTime? consultationDate;
  final String? notes;
  final String? status;

  const ConsultationModel({
    required this.consultationId,
    required this.parentId,
    required this.doctorId,
    this.childId,
    this.consultationDate,
    this.notes,
    this.status,
  });

  factory ConsultationModel.fromJson(Map<String, dynamic> json) {
    final rawDate = json['consultationDate'] as String?;
    return ConsultationModel(
      consultationId: (json['consultationId'] as num?)?.toInt() ?? 0,
      parentId: (json['parentId'] as num?)?.toInt() ?? 0,
      doctorId: (json['doctorId'] as num?)?.toInt() ?? 0,
      childId: (json['childId'] as num?)?.toInt(),
      consultationDate: rawDate != null ? DateTime.tryParse(rawDate) : null,
      notes: json['notes'] as String?,
      status: json['status'] as String?,
    );
  }
}

class AvailableSlotModel {
  final String timeSlot;
  final bool isBooked;

  const AvailableSlotModel({
    required this.timeSlot,
    this.isBooked = false,
  });

  factory AvailableSlotModel.fromJson(Map<String, dynamic> json) {
    return AvailableSlotModel(
      timeSlot: (json['timeSlot'] as String?)?.trim() ?? '',
      isBooked: json['isBooked'] as bool? ?? false,
    );
  }
}

class DoctorWorkingHourModel {
  final int workingHourId;
  final int doctorId;
  final int dayOfWeek;
  final String dayName;
  final String openTime;
  final String closeTime;
  final int slotMinutes;
  final bool isClosed;

  const DoctorWorkingHourModel({
    required this.workingHourId,
    required this.doctorId,
    required this.dayOfWeek,
    required this.dayName,
    required this.openTime,
    required this.closeTime,
    required this.slotMinutes,
    required this.isClosed,
  });

  factory DoctorWorkingHourModel.fromJson(Map<String, dynamic> json) {
    return DoctorWorkingHourModel(
      workingHourId: (json['workingHourId'] as num?)?.toInt() ?? 0,
      doctorId: (json['doctorId'] as num?)?.toInt() ?? 0,
      dayOfWeek: (json['dayOfWeek'] as num?)?.toInt() ?? 0,
      dayName: (json['dayName'] as String?)?.trim() ?? '',
      openTime: (json['openTime'] as String?)?.trim() ?? '',
      closeTime: (json['closeTime'] as String?)?.trim() ?? '',
      slotMinutes: (json['slotMinutes'] as num?)?.toInt() ?? 30,
      isClosed: json['isClosed'] as bool? ?? false,
    );
  }
}

class DoctorReviewModel {
  final int? reviewId;
  final int? childId;
  final String reviewerName;
  final String reviewerAvatar;
  final String date;
  final double rating;
  final String comment;
  final int likesCount;

  const DoctorReviewModel({
    this.reviewId,
    this.childId,
    required this.reviewerName,
    required this.reviewerAvatar,
    required this.date,
    required this.rating,
    required this.comment,
    required this.likesCount,
  });

  static const List<String> _fallbackAvatars = [
    AssetsManager.reviewerAmira,
    AssetsManager.reviewerDuaa,
    AssetsManager.reviewerHeba,
  ];

  static const List<String> _shortMonths = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  static String _formatReviewDate(dynamic raw) {
    if (raw == null) return 'Recently';
    final text = raw.toString().trim();
    if (text.isEmpty) return 'Recently';
    final parsed = DateTime.tryParse(text);
    if (parsed == null) return text;
    final local = parsed.toLocal();
    final diff = DateTime.now().difference(local);
    if (diff.inMinutes < 1) return 'Just now';
    if (diff.inHours < 1) return '${diff.inMinutes}m ago';
    if (diff.inDays < 1) return '${diff.inHours}h ago';
    if (diff.inDays < 7) return '${diff.inDays}d ago';
    return '${local.day} ${_shortMonths[local.month - 1]} ${local.year}';
  }

  factory DoctorReviewModel.fromJson(
    Map<String, dynamic> json, {
    int fallbackIndex = 0,
  }) {
    final reviewId =
        (json['reviewId'] as num?)?.toInt() ?? (json['id'] as num?)?.toInt();
    final childId = (json['childId'] as num?)?.toInt();

    final parentMap = json['parent'] is Map<String, dynamic>
        ? json['parent'] as Map<String, dynamic>
        : null;
    final childMap = json['child'] is Map<String, dynamic>
        ? json['child'] as Map<String, dynamic>
        : null;

    final rawName =
        (json['reviewerName'] as String?) ??
        (json['parentName'] as String?) ??
        (json['childName'] as String?) ??
        (json['fullName'] as String?) ??
        (json['userName'] as String?) ??
        (parentMap?['fullName'] as String?) ??
        (childMap?['name'] as String?) ??
        '';
    final reviewerName = rawName.trim().isNotEmpty ? rawName.trim() : 'Parent';

    final rawAvatarId =
        json['avatarId'] ?? json['childAvatarId'] ?? childMap?['avatarId'];
    final reviewerAvatar = rawAvatarId != null &&
            rawAvatarId.toString().trim().isNotEmpty
        ? AssetsManager.assetFromAvatarId(rawAvatarId.toString())
        : _fallbackAvatars[(reviewId ?? fallbackIndex).abs() %
            _fallbackAvatars.length];

    final rawRating =
        (json['rating'] as num?)?.toDouble() ??
        (json['stars'] as num?)?.toDouble() ??
        (json['rate'] as num?)?.toDouble() ??
        5.0;
    final rating = rawRating.clamp(1.0, 5.0);

    final rawComment =
        (json['comment'] as String?) ??
        (json['message'] as String?) ??
        (json['reviewText'] as String?) ??
        (json['content'] as String?) ??
        '';
    final comment = rawComment.trim().isNotEmpty
        ? rawComment.trim()
        : 'Rated ${rating.toInt()} stars.';

    final rawDate =
        json['createdAt'] ?? json['date'] ?? json['reviewDate'] ?? json['createdDate'];

    final likesCount =
        (json['likesCount'] as num?)?.toInt() ??
        (json['likes'] as num?)?.toInt() ??
        0;

    return DoctorReviewModel(
      reviewId: reviewId,
      childId: childId,
      reviewerName: reviewerName,
      reviewerAvatar: reviewerAvatar,
      date: _formatReviewDate(rawDate),
      rating: rating,
      comment: comment,
      likesCount: likesCount,
    );
  }
}

class AppointmentDayModel {
  final String shortDay;
  final String shortDate;
  final String fullDateLabel;
  final List<String> slots;
  final List<AvailableSlotModel> slotItems;
  final DateTime? date;

  const AppointmentDayModel({
    required this.shortDay,
    required this.shortDate,
    required this.fullDateLabel,
    required this.slots,
    this.slotItems = const [],
    this.date,
  });

  List<AvailableSlotModel> get resolvedSlots {
    if (slotItems.isNotEmpty) return slotItems;
    return slots.map((s) => AvailableSlotModel(timeSlot: s)).toList();
  }

  AvailableSlotModel? get firstAvailableSlot {
    for (final s in resolvedSlots) {
      if (!s.isBooked) return s;
    }
    return null;
  }

  factory AppointmentDayModel.fromAvailabilityJson(Map<String, dynamic> json) {
    final rawDate = json['date'] as String?;
    final parsed = rawDate != null ? DateTime.tryParse(rawDate) : null;
    final d = parsed != null
        ? DateTime(parsed.year, parsed.month, parsed.day)
        : DateTime.now();
    final weekdayIndex = (d.weekday - 1).clamp(0, 6);
    final rawDayName = (json['dayName'] as String?)?.trim();
    final fullDay = (rawDayName != null && rawDayName.isNotEmpty)
        ? rawDayName
        : _fullWeekdays[weekdayIndex];
    final shortDay = fullDay.length >= 3
        ? fullDay.substring(0, 3)
        : _shortWeekdays[weekdayIndex];

    final rawSlots = json['slots'] is List ? json['slots'] as List : const [];
    final parsedSlots = rawSlots
        .whereType<Map<String, dynamic>>()
        .map(AvailableSlotModel.fromJson)
        .where((s) => s.timeSlot.isNotEmpty)
        .toList();

    return AppointmentDayModel(
      shortDay: shortDay,
      shortDate: '${d.day}/${d.month}',
      fullDateLabel: '$fullDay, ${d.day} ${_months[d.month - 1]} ${d.year}',
      slots: parsedSlots.map((s) => s.timeSlot).toList(),
      slotItems: parsedSlots,
      date: d,
    );
  }

  static const List<String> _shortWeekdays = [
    'Mon',
    'Tue',
    'Wed',
    'Thu',
    'Fri',
    'Sat',
    'Sun',
  ];

  static const List<String> _fullWeekdays = [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];

  static const List<String> _months = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];

  static const List<List<String>> _defaultSlotTemplates = [
    ['9:00 AM', '10:30 AM', '12:00 PM'],
    ['9:00 AM', '11:00 AM', '1:00 PM'],
    ['10:00 AM', '12:00 PM', '3:00 PM'],
  ];

  static List<AppointmentDayModel> generateUpcomingDays({int count = 3}) {
    final now = DateTime.now();
    final start = DateTime(now.year, now.month, now.day).add(
      const Duration(days: 1),
    );
    return List.generate(count, (index) {
      final d = start.add(Duration(days: index));
      final weekdayIndex = d.weekday - 1;
      return AppointmentDayModel(
        shortDay: _shortWeekdays[weekdayIndex],
        shortDate: '${d.day}/${d.month}',
        fullDateLabel:
            '${_fullWeekdays[weekdayIndex]}, ${d.day} ${_months[d.month - 1]} ${d.year}',
        slots: _defaultSlotTemplates[index % _defaultSlotTemplates.length],
        date: d,
      );
    });
  }
}

class DoctorModel {
  final int id;
  final String name;
  final String? email;
  final int govId;
  final int specialtyId;
  final String primarySpecialty;
  final List<String> specialties;
  final String governorate;
  final String clinicAddress;
  final String mapUrl;
  final String phone;
  final String? licenseNumber;
  final String? website;
  final String? photoUrl;
  final String about;
  final int? yearsExperience;
  final double? consultationFee;
  final double? latitude;
  final double? longitude;
  final bool isActive;
  final double rating;
  final int reviewsCount;
  final String avatarAsset;
  final List<DoctorReviewModel> reviews;
  final List<AppointmentDayModel> availableDays;

  const DoctorModel({
    required this.id,
    required this.name,
    this.email,
    this.govId = 0,
    this.specialtyId = 0,
    required this.primarySpecialty,
    required this.specialties,
    required this.governorate,
    required this.clinicAddress,
    this.mapUrl = 'https://maps.app.goo.gl/Wqg8meRTjKCaEf6Z8?g_st=ac',
    required this.phone,
    this.licenseNumber,
    this.website,
    this.photoUrl,
    required this.about,
    this.yearsExperience,
    this.consultationFee,
    this.latitude,
    this.longitude,
    this.isActive = true,
    required this.rating,
    required this.reviewsCount,
    required this.avatarAsset,
    required this.reviews,
    required this.availableDays,
  });

  static const List<String> _fallbackAvatars = [
    AssetsManager.doctorMaryam,
    AssetsManager.doctorKarim,
    AssetsManager.doctorSarah,
    AssetsManager.doctorOmar,
    AssetsManager.doctorAdam,
  ];

  String? get resolvedPhotoUrl {
    final raw = photoUrl?.trim();
    if (raw == null || raw.isEmpty) return null;
    if (raw.startsWith('http://') || raw.startsWith('https://')) {
      return raw;
    }
    if (raw.startsWith('/')) {
      return '${EndPoints.baseUrl}$raw';
    }
    return '${EndPoints.baseUrl}/$raw';
  }

  String get resolvedMapUrl {
    if (latitude != null && longitude != null) {
      return 'https://www.google.com/maps/search/?api=1&query=$latitude,$longitude';
    }
    final web = website?.trim();
    if (web != null &&
        web.isNotEmpty &&
        (web.contains('maps.app.goo.gl') || web.contains('google.com/maps'))) {
      return web;
    }
    final addr = clinicAddress.trim();
    if (addr.isNotEmpty) {
      final query = governorate.trim().isNotEmpty &&
              !addr.toLowerCase().contains(governorate.trim().toLowerCase())
          ? '$addr, $governorate, Egypt'
          : addr;
      return 'https://www.google.com/maps/search/?api=1&query=${Uri.encodeComponent(query)}';
    }
    return mapUrl;
  }

  factory DoctorModel.fromJson(
    Map<String, dynamic> json, {
    Map<int, String>? specialtyNames,
    Map<int, String>? governorateNames,
  }) {
    final doctorId =
        (json['doctorId'] as num?)?.toInt() ?? (json['id'] as num?)?.toInt() ?? 0;
    final rawName =
        (json['fullName'] as String?)?.trim() ?? (json['name'] as String?)?.trim();
    final fullName = (rawName != null && rawName.isNotEmpty) ? rawName : 'Doctor';

    final govId = (json['govId'] as num?)?.toInt() ?? 0;
    final specialtyId = (json['specialtyId'] as num?)?.toInt() ?? 0;

    final resolvedGov = (json['govName'] as String?)?.trim().isNotEmpty == true
        ? (json['govName'] as String).trim()
        : (governorateNames?[govId] ?? '');

    final resolvedSpecialty =
        (json['specialtyName'] as String?)?.trim().isNotEmpty == true
            ? (json['specialtyName'] as String).trim()
            : (specialtyNames?[specialtyId] ?? 'Specialist');

    final parsedSpecialties = <String>[];
    if (json['specialties'] is List) {
      for (final item in json['specialties'] as List) {
        if (item is String && item.trim().isNotEmpty) {
          parsedSpecialties.add(item.trim());
        } else if (item is Map<String, dynamic>) {
          final sName = (item['specialtyName'] as String?)?.trim();
          if (sName != null && sName.isNotEmpty) {
            parsedSpecialties.add(sName);
          }
        }
      }
    }
    if (parsedSpecialties.isEmpty && resolvedSpecialty.isNotEmpty) {
      parsedSpecialties.add(resolvedSpecialty);
    }

    final rawBio = (json['bio'] as String?)?.trim();
    final yearsExp = (json['yearsExperience'] as num?)?.toInt();
    final aboutText = (rawBio != null && rawBio.isNotEmpty)
        ? rawBio
        : yearsExp != null && yearsExp > 0
            ? '$fullName is a $resolvedSpecialty with $yearsExp years of experience supporting children and families.'
            : '$fullName is a dedicated $resolvedSpecialty committed to supporting your child’s growth and well-being.';

    final rawAddress = (json['clinicAddress'] as String?)?.trim();
    final addressText = (rawAddress != null && rawAddress.isNotEmpty)
        ? rawAddress
        : resolvedGov.isNotEmpty
            ? '$resolvedGov, Egypt'
            : 'Egypt';

    final fallbackAvatar =
        _fallbackAvatars[(doctorId > 0 ? doctorId - 1 : 0) % _fallbackAvatars.length];

    return DoctorModel(
      id: doctorId,
      name: fullName,
      email: (json['email'] as String?)?.trim(),
      govId: govId,
      specialtyId: specialtyId,
      primarySpecialty: parsedSpecialties.first,
      specialties: parsedSpecialties,
      governorate: resolvedGov,
      clinicAddress: addressText,
      phone: (json['phone'] as String?)?.trim() ?? '',
      licenseNumber: (json['licenseNumber'] as String?)?.trim(),
      website: (json['website'] as String?)?.trim(),
      photoUrl: (json['photoUrl'] as String?)?.trim(),
      about: aboutText,
      yearsExperience: yearsExp,
      consultationFee: (json['consultationFee'] as num?)?.toDouble(),
      latitude: (json['latitude'] as num?)?.toDouble(),
      longitude: (json['longitude'] as num?)?.toDouble(),
      isActive: json['isActive'] as bool? ?? true,
      rating: (json['rating'] as num?)?.toDouble() ?? 0.0,
      reviewsCount: (json['reviewsCount'] as num?)?.toInt() ?? 0,
      avatarAsset: fallbackAvatar,
      reviews: const [],
      availableDays: AppointmentDayModel.generateUpcomingDays(),
    );
  }

  static const List<String> specialtyFilters = [
    'All',
    'Psychologist',
    'Speech Therapist',
    'Behavioral Specialist',
    'Pediatrician',
    'Dermatologist',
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
          comment:
              'Dr. Maryam is very kind and always helps our child feel comfortable.',
          likesCount: 24,
        ),
        DoctorReviewModel(
          reviewerName: 'Duaa Mohamed',
          reviewerAvatar: AssetsManager.reviewerDuaa,
          date: 'October 15, 2026',
          rating: 5.0,
          comment:
              'An excellent specialist with clear and practical guidance for parents.',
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
  ];
}

class AppointmentBookingModel {
  final DoctorModel doctor;
  final String dateLabel;
  final String timeSlot;
  final ConsultationModel? consultation;

  const AppointmentBookingModel({
    required this.doctor,
    required this.dateLabel,
    required this.timeSlot,
    this.consultation,
  });
}
