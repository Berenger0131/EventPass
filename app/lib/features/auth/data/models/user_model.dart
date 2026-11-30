import '../../domain/entities/user_entity.dart';

/// Data-layer model that extends [UserEntity] with JSON serialisation.
class UserModel extends UserEntity {
  const UserModel({
    required super.id,
    required super.email,
    required super.fullName,
    super.firstName,
    super.lastName,
    super.phoneNumber,
    super.phoneVerified = false,
    super.isEmailVerified = false,
    required super.role,
    super.studentId,
    super.avatarUrl,
    super.avatarLocalPath,
    required super.createdAt,
  });

  // ---------------------------------------------------------------------------
  // Deserialisation
  // ---------------------------------------------------------------------------

  factory UserModel.fromJson(Map<String, dynamic> json) {
    // MongoDB documents use `_id`; REST responses may normalise to `id`.
    final id = (json['_id'] ?? json['id'] ?? '') as String;
    final roleStr = (json['role'] as String?) ?? 'attendee';

    final createdAtRaw = json['createdAt'];
    DateTime createdAt;
    if (createdAtRaw is String) {
      createdAt = DateTime.tryParse(createdAtRaw) ?? DateTime.now();
    } else {
      createdAt = DateTime.now();
    }

    final firstName = json['firstName'] as String?;
    final lastName = json['lastName'] as String?;
    String fullName =
        (json['fullName'] as String?) ?? (json['name'] as String?) ?? '';
    if (fullName.isEmpty && (firstName != null || lastName != null)) {
      fullName = '${firstName ?? ''} ${lastName ?? ''}'.trim();
    }

    return UserModel(
      id: id,
      email: (json['email'] as String?) ?? '',
      fullName: fullName,
      firstName: firstName,
      lastName: lastName,
      phoneNumber: json['phoneNumber'] as String?,
      phoneVerified: json['phoneVerified'] == true,
      isEmailVerified: json['isEmailVerified'] == true,
      role: UserRole.fromString(roleStr),
      studentId: json['studentId'] as String?,
      avatarUrl: json['avatarUrl'] as String?,
      avatarLocalPath: json['avatarLocalPath'] as String?,
      createdAt: createdAt,
    );
  }

  // ---------------------------------------------------------------------------
  // Serialisation
  // ---------------------------------------------------------------------------

  Map<String, dynamic> toJson() => {
        'id': id,
        'email': email,
        'fullName': fullName,
        if (firstName != null) 'firstName': firstName,
        if (lastName != null) 'lastName': lastName,
        if (phoneNumber != null) 'phoneNumber': phoneNumber,
        'phoneVerified': phoneVerified,
        'isEmailVerified': isEmailVerified,
        'role': role.toJson(),
        if (studentId != null) 'studentId': studentId,
        if (avatarUrl != null) 'avatarUrl': avatarUrl,
        if (avatarLocalPath != null) 'avatarLocalPath': avatarLocalPath,
        'createdAt': createdAt.toIso8601String(),
      };

  // ---------------------------------------------------------------------------
  // Convert from domain entity
  // ---------------------------------------------------------------------------

  factory UserModel.fromEntity(UserEntity entity) => UserModel(
        id: entity.id,
        email: entity.email,
        fullName: entity.fullName,
        firstName: entity.firstName,
        lastName: entity.lastName,
        phoneNumber: entity.phoneNumber,
        phoneVerified: entity.phoneVerified,
        isEmailVerified: entity.isEmailVerified,
        role: entity.role,
        studentId: entity.studentId,
        avatarUrl: entity.avatarUrl,
        avatarLocalPath: entity.avatarLocalPath,
        createdAt: entity.createdAt,
      );
}
