class UserProfile {
  final String id;
  final String? fullName;
  final int? targetYear;
  final String? optional1;
  final String? optional2;

  UserProfile({
    required this.id,
    this.fullName,
    this.targetYear,
    this.optional1,
    this.optional2,
  });

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      id: json['id'] as String,
      fullName: json['full_name'] as String?,
      targetYear: json['target_year'] as int?,
      optional1: json['optional_1'] as String?,
      optional2: json['optional_2'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'full_name': fullName,
      'target_year': targetYear,
      'optional_1': optional1,
      'optional_2': optional2,
    };
  }

  UserProfile copyWith({
    String? id,
    String? fullName,
    int? targetYear,
    String? optional1,
    String? optional2,
  }) {
    return UserProfile(
      id: id ?? this.id,
      fullName: fullName ?? this.fullName,
      targetYear: targetYear ?? this.targetYear,
      optional1: optional1 ?? this.optional1,
      optional2: optional2 ?? this.optional2,
    );
  }
}
