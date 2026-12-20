import '../core/api/end_points.dart';

enum MaterialTypeKind { video, pdf, text }

class MaterialModel {
  final int id;
  final String type;
  final String title;
  final String? description;
  final String? fileUrl;
  final String? body;
  final String ageGroup;
  final String condition;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const MaterialModel({
    required this.id,
    required this.type,
    required this.title,
    this.description,
    this.fileUrl,
    this.body,
    required this.ageGroup,
    required this.condition,
    this.createdAt,
    this.updatedAt,
  });

  static const List<String> ageGroups = ['3-5', '6-8', '9-12'];

  static String ageGroupFromBirthDate(String? birthDate) {
    if (birthDate == null || birthDate.trim().isEmpty) return '6-8';
    final dob = DateTime.tryParse(birthDate.trim());
    if (dob == null) return '6-8';
    final now = DateTime.now();
    var years = now.year - dob.year;
    if (now.month < dob.month ||
        (now.month == dob.month && now.day < dob.day)) {
      years--;
    }
    if (years <= 5) return '3-5';
    if (years <= 8) return '6-8';
    return '9-12';
  }

  MaterialTypeKind get kind {
    final normalized = type.trim().toLowerCase();
    if (normalized.contains('video')) return MaterialTypeKind.video;
    if (normalized.contains('pdf')) return MaterialTypeKind.pdf;
    return MaterialTypeKind.text;
  }

  String get resolvedUrl {
    final raw = fileUrl?.trim() ?? '';
    if (raw.isNotEmpty) {
      if (raw.startsWith('http://') || raw.startsWith('https://')) {
        return raw;
      }
      final prefix = raw.startsWith('/') ? '' : '/';
      return '${EndPoints.baseUrl}$prefix$raw';
    }
    if (kind == MaterialTypeKind.pdf && id > 0) {
      return '${EndPoints.baseUrl}${EndPoints.materialFile(id)}';
    }
    return '';
  }

  String? get youtubeThumbnailUrl {
    if (kind != MaterialTypeKind.video) return null;
    final url = resolvedUrl;
    if (url.isEmpty) return null;
    final uri = Uri.tryParse(url);
    if (uri == null) return null;

    String? videoId;
    final host = uri.host.toLowerCase();
    if (host.contains('youtu.be') && uri.pathSegments.isNotEmpty) {
      videoId = uri.pathSegments.first;
    } else if (host.contains('youtube.com')) {
      videoId = uri.queryParameters['v'];
      if ((videoId == null || videoId.isEmpty) &&
          uri.pathSegments.length >= 2 &&
          (uri.pathSegments.first == 'shorts' ||
              uri.pathSegments.first == 'embed')) {
        videoId = uri.pathSegments[1];
      }
    }
    if (videoId == null || videoId.trim().isEmpty) return null;
    return 'https://img.youtube.com/vi/${videoId.trim()}/hqdefault.jpg';
  }

  factory MaterialModel.fromJson(
    Map<String, dynamic> json, {
    String fallbackCondition = 'adhd',
    String fallbackAgeGroup = '6-8',
  }) {
    final rawCreated = json['createdAt'] as String?;
    final rawUpdated = json['updatedAt'] as String?;
    final rawFileUrl =
        (json['fileUrl'] as String?) ?? (json['url'] as String?);
    final rawAge = (json['ageGroup'] as String?)?.trim();
    final rawCond = (json['condition'] as String?)?.trim();

    return MaterialModel(
      id: (json['id'] as num?)?.toInt() ??
          (json['materialId'] as num?)?.toInt() ??
          0,
      type: (json['type'] as String?)?.trim() ?? 'text',
      title: (json['title'] as String?)?.trim() ?? 'Untitled',
      description: (json['description'] as String?)?.trim(),
      fileUrl: rawFileUrl?.trim(),
      body: (json['body'] as String?)?.trim(),
      ageGroup:
          (rawAge != null && rawAge.isNotEmpty) ? rawAge : fallbackAgeGroup,
      condition:
          (rawCond != null && rawCond.isNotEmpty) ? rawCond : fallbackCondition,
      createdAt: rawCreated != null ? DateTime.tryParse(rawCreated) : null,
      updatedAt: rawUpdated != null ? DateTime.tryParse(rawUpdated) : null,
    );
  }
}
