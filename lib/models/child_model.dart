class ChildModel {
  final int childId;
  final String? name;
  final String? gender;
  final String? birthDate;
  final String? conditionType;
  final String? avatarId;
  final int parentId;

  const ChildModel({
    required this.childId,
    this.name,
    this.gender,
    this.birthDate,
    this.conditionType,
    this.avatarId,
    required this.parentId,
  });

  factory ChildModel.fromJson(Map<String, dynamic> json) {
    return ChildModel(
      childId: (json['childId'] as num?)?.toInt() ?? 0,
      name: json['name'] as String?,
      gender: json['gender'] as String?,
      birthDate: json['birthDate'] as String?,
      conditionType: json['conditionType'] as String?,
      avatarId: json['avatarId']?.toString(),
      parentId: (json['parentId'] as num?)?.toInt() ?? 0,
    );
  }

  ChildModel copyWith({
    int? childId,
    String? name,
    String? gender,
    String? birthDate,
    String? conditionType,
    String? avatarId,
    int? parentId,
  }) {
    return ChildModel(
      childId: childId ?? this.childId,
      name: name ?? this.name,
      gender: gender ?? this.gender,
      birthDate: birthDate ?? this.birthDate,
      conditionType: conditionType ?? this.conditionType,
      avatarId: avatarId ?? this.avatarId,
      parentId: parentId ?? this.parentId,
    );
  }

  DateTime? get parsedBirthDate {
    if (birthDate == null || birthDate!.trim().isEmpty) return null;
    return DateTime.tryParse(birthDate!);
  }
}
