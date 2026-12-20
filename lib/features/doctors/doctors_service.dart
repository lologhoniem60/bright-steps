import '../../core/api/api_manager.dart';
import '../../core/api/end_points.dart';
import '../../core/errors/app_exceptions.dart';
import '../../models/doctor_model.dart';

class DoctorsFetchResult {
  final List<DoctorModel> doctors;
  final String? errorMessage;

  const DoctorsFetchResult({
    this.doctors = const [],
    this.errorMessage,
  });

  bool get isSuccess => errorMessage == null;
}

class DoctorsCatalogResult {
  final List<DoctorModel> doctors;
  final List<SpecialtyModel> specialties;
  final List<GovernorateModel> governorates;
  final String? errorMessage;

  const DoctorsCatalogResult({
    this.doctors = const [],
    this.specialties = const [],
    this.governorates = const [],
    this.errorMessage,
  });

  bool get isSuccess => errorMessage == null;
}

class ConsultationActionResult {
  final ConsultationModel? consultation;
  final String? errorMessage;

  const ConsultationActionResult({
    this.consultation,
    this.errorMessage,
  });

  bool get isSuccess => consultation != null && errorMessage == null;
}

class DoctorReviewsFetchResult {
  final List<DoctorReviewModel> reviews;
  final String? errorMessage;

  const DoctorReviewsFetchResult({
    this.reviews = const [],
    this.errorMessage,
  });

  bool get isSuccess => errorMessage == null;
}

class DoctorReviewActionResult {
  final DoctorReviewModel? review;
  final String? errorMessage;

  const DoctorReviewActionResult({
    this.review,
    this.errorMessage,
  });

  bool get isSuccess => errorMessage == null;
}

class AvailableSlotsFetchResult {
  final List<AppointmentDayModel> days;
  final String? errorMessage;

  const AvailableSlotsFetchResult({
    this.days = const [],
    this.errorMessage,
  });

  bool get isSuccess => errorMessage == null;
}

abstract final class DoctorsService {
  static List<dynamic>? _extractList(dynamic data) {
    if (data is List) return data;
    if (data is Map<String, dynamic> && data['data'] is List) {
      return data['data'] as List;
    }
    return null;
  }

  static Future<List<SpecialtyModel>> fetchSpecialties() async {
    final response = await ApiManager.getData(url: EndPoints.specialties);
    final raw = _extractList(response.data);
    if (raw == null) return const [];
    return raw
        .whereType<Map<String, dynamic>>()
        .map(SpecialtyModel.fromJson)
        .where((s) => s.specialtyId > 0 && s.specialtyName.isNotEmpty)
        .toList();
  }

  static Future<List<GovernorateModel>> fetchGovernorates() async {
    final response = await ApiManager.getData(url: EndPoints.governorates);
    final raw = _extractList(response.data);
    if (raw == null) return const [];
    return raw
        .whereType<Map<String, dynamic>>()
        .map(GovernorateModel.fromJson)
        .where((g) => g.govId > 0 && g.govName.isNotEmpty)
        .toList();
  }

  static Future<DoctorsFetchResult> fetchDoctors({
    int? govId,
    int? specialtyId,
    String? search,
    Map<int, String>? specialtyNames,
    Map<int, String>? governorateNames,
  }) async {
    try {
      final query = <String, dynamic>{};
      if (govId != null) query['govId'] = govId;
      if (specialtyId != null) query['specialtyId'] = specialtyId;
      final trimmedSearch = search?.trim();
      if (trimmedSearch != null && trimmedSearch.isNotEmpty) {
        query['search'] = trimmedSearch;
      }

      final response = await ApiManager.getData(
        url: EndPoints.doctors,
        query: query.isEmpty ? null : query,
      );

      final raw = _extractList(response.data);
      if (raw == null) return const DoctorsFetchResult();

      final doctors = raw
          .whereType<Map<String, dynamic>>()
          .map(
            (json) => DoctorModel.fromJson(
              json,
              specialtyNames: specialtyNames,
              governorateNames: governorateNames,
            ),
          )
          .where((d) => d.isActive)
          .toList();

      return DoctorsFetchResult(doctors: doctors);
    } catch (e) {
      return DoctorsFetchResult(
        errorMessage: AppException.fromError(e).message,
      );
    }
  }

  static Future<DoctorsCatalogResult> fetchInitialCatalog() async {
    try {
      final lookups = await Future.wait([
        fetchSpecialties().catchError((_) => const <SpecialtyModel>[]),
        fetchGovernorates().catchError((_) => const <GovernorateModel>[]),
      ]);
      final specialties = lookups[0] as List<SpecialtyModel>;
      final governorates = lookups[1] as List<GovernorateModel>;

      final specialtyMap = {
        for (final s in specialties) s.specialtyId: s.specialtyName,
      };
      final governorateMap = {
        for (final g in governorates) g.govId: g.govName,
      };

      final doctorsResult = await fetchDoctors(
        specialtyNames: specialtyMap,
        governorateNames: governorateMap,
      );

      return DoctorsCatalogResult(
        doctors: doctorsResult.doctors,
        specialties: specialties,
        governorates: governorates,
        errorMessage: doctorsResult.errorMessage,
      );
    } catch (e) {
      return DoctorsCatalogResult(
        errorMessage: AppException.fromError(e).message,
      );
    }
  }

  static DateTime combineDateAndTimeSlot(AppointmentDayModel day, String slot) {
    final baseDate = day.date ?? DateTime.now().add(const Duration(days: 1));
    final trimmed = slot.trim();
    final match12 = RegExp(
      r'^(\d{1,2}):(\d{2})\s*(AM|PM)$',
      caseSensitive: false,
    ).firstMatch(trimmed);

    var hour = 9;
    var minute = 0;
    if (match12 != null) {
      hour = int.tryParse(match12.group(1)!) ?? 9;
      minute = int.tryParse(match12.group(2)!) ?? 0;
      final period = match12.group(3)!.toUpperCase();
      if (period == 'PM' && hour < 12) hour += 12;
      if (period == 'AM' && hour == 12) hour = 0;
    } else {
      final match24 = RegExp(r'^(\d{1,2}):(\d{2})(?::\d{2})?$')
          .firstMatch(trimmed);
      if (match24 != null) {
        hour = (int.tryParse(match24.group(1)!) ?? 9).clamp(0, 23);
        minute = (int.tryParse(match24.group(2)!) ?? 0).clamp(0, 59);
      }
    }

    return DateTime(baseDate.year, baseDate.month, baseDate.day, hour, minute);
  }

  static Future<AvailableSlotsFetchResult> fetchAvailableSlots(
    int doctorId, {
    int days = 7,
  }) async {
    try {
      final response = await ApiManager.getData(
        url: EndPoints.doctorAvailableSlots(doctorId),
        query: {'days': days},
      );
      final raw = _extractList(response.data);
      if (raw == null) return const AvailableSlotsFetchResult();

      final parsedDays = raw
          .whereType<Map<String, dynamic>>()
          .map(AppointmentDayModel.fromAvailabilityJson)
          .where((d) => d.resolvedSlots.isNotEmpty)
          .toList();

      return AvailableSlotsFetchResult(days: parsedDays);
    } catch (e) {
      return AvailableSlotsFetchResult(
        errorMessage: AppException.fromError(e).message,
      );
    }
  }

  static Future<List<DoctorWorkingHourModel>> fetchDoctorWorkingHours(
    int doctorId,
  ) async {
    final response = await ApiManager.getData(
      url: EndPoints.doctorWorkingHours(doctorId),
    );
    final raw = _extractList(response.data);
    if (raw == null) return const [];
    return raw
        .whereType<Map<String, dynamic>>()
        .map(DoctorWorkingHourModel.fromJson)
        .toList();
  }

  static Future<ConsultationActionResult> bookConsultation({
    required int doctorId,
    required int childId,
    required DateTime consultationDate,
    required String timeSlot,
    String? notes,
  }) async {
    try {
      final trimmedNotes = notes?.trim();
      final response = await ApiManager.postData(
        url: EndPoints.bookConsultation,
        data: {
          'doctorId': doctorId,
          'childId': childId,
          'consultationDate': consultationDate.toIso8601String(),
          'timeSlot': timeSlot.trim(),
          if (trimmedNotes != null && trimmedNotes.isNotEmpty)
            'notes': trimmedNotes,
        },
      );

      final map = response.data is Map<String, dynamic>
          ? (response.data['data'] is Map<String, dynamic>
              ? response.data['data'] as Map<String, dynamic>
              : response.data as Map<String, dynamic>)
          : null;

      if (map != null) {
        return ConsultationActionResult(
          consultation: ConsultationModel.fromJson(map),
        );
      }

      return ConsultationActionResult(
        consultation: ConsultationModel(
          consultationId: 0,
          parentId: 0,
          doctorId: doctorId,
          childId: childId,
          consultationDate: consultationDate,
          notes: trimmedNotes,
          status: 'Pending',
        ),
      );
    } catch (e) {
      return ConsultationActionResult(
        errorMessage: AppException.fromError(e).message,
      );
    }
  }

  static Future<DoctorReviewsFetchResult> fetchDoctorReviews(
    int doctorId,
  ) async {
    try {
      final response = await ApiManager.getData(
        url: EndPoints.doctorReviews(doctorId),
      );
      final raw = _extractList(response.data) ??
          (response.data is Map<String, dynamic> &&
                  response.data['reviews'] is List
              ? response.data['reviews'] as List
              : null);
      if (raw == null) return const DoctorReviewsFetchResult();

      final reviews = <DoctorReviewModel>[];
      for (var i = 0; i < raw.length; i++) {
        final item = raw[i];
        if (item is Map<String, dynamic>) {
          reviews.add(DoctorReviewModel.fromJson(item, fallbackIndex: i));
        }
      }
      return DoctorReviewsFetchResult(reviews: reviews);
    } catch (e) {
      return DoctorReviewsFetchResult(
        errorMessage: AppException.fromError(e).message,
      );
    }
  }

  static Future<DoctorReviewActionResult> submitDoctorReview({
    required int doctorId,
    required int childId,
    required int rating,
    String? comment,
  }) async {
    try {
      final trimmed = comment?.trim();
      final response = await ApiManager.postData(
        url: EndPoints.doctorReviews(doctorId),
        data: {
          'childId': childId,
          'rating': rating.clamp(1, 5),
          if (trimmed != null && trimmed.isNotEmpty) 'comment': trimmed,
        },
      );

      final map = response.data is Map<String, dynamic>
          ? (response.data['data'] is Map<String, dynamic>
              ? response.data['data'] as Map<String, dynamic>
              : response.data as Map<String, dynamic>)
          : null;

      return DoctorReviewActionResult(
        review: map != null ? DoctorReviewModel.fromJson(map) : null,
      );
    } catch (e) {
      return DoctorReviewActionResult(
        errorMessage: AppException.fromError(e).message,
      );
    }
  }
}
