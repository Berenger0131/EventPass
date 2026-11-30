import 'package:equatable/equatable.dart';

/// Role of a user inside the EventPass platform.
enum UserRole {
  attendee,
  organizer,
  doorStaff,
  admin;

  static UserRole fromString(String value) {
    switch (value.toLowerCase()) {
      case 'organizer':
        return UserRole.organizer;
      case 'door_staff':
      case 'staff':
        return UserRole.doorStaff;
      case 'admin':
        return UserRole.admin;
      case 'attendee':
      default:
        return UserRole.attendee;
    }
  }

  String toJson() {
    switch (this) {
      case UserRole.organizer:
        return 'organizer';
      case UserRole.doorStaff:
        return 'door_staff';
      case UserRole.admin:
        return 'admin';
      case UserRole.attendee:
        return 'attendee';
    }
  }

  String get displayName {
    switch (this) {
      case UserRole.organizer:
        return 'Organisateur';
      case UserRole.doorStaff:
        return 'Staff';
      case UserRole.admin:
        return 'Administrateur';
      case UserRole.attendee:
        return 'Participant';
    }
  }
}

/// Core domain entity representing an authenticated or browsed user.
class UserEntity extends Equatable {
  const UserEntity({
    required this.id,
    required this.email,
    required this.fullName,
    this.firstName,
    this.lastName,
    this.phoneNumber,
    this.phoneVerified = false,
    this.isEmailVerified = false,
    required this.role,
    this.studentId,
    this.avatarUrl,
    this.avatarLocalPath,
    required this.createdAt,
  });

  final String id;
  final String email;
  final String fullName;
  final String? firstName;
  final String? lastName;
  final String? phoneNumber;
  final bool phoneVerified;
  final bool isEmailVerified;
  final UserRole role;
  final String? studentId;
  final String? avatarUrl;
  final String? avatarLocalPath;
  final DateTime createdAt;

  /// Whether this user has a locally stored durable avatar file
  bool get hasLocalAvatar =>
      avatarLocalPath != null && avatarLocalPath!.isNotEmpty;

  /// Whether this user has organisational privileges.
  bool get isOrganizer => role == UserRole.organizer || role == UserRole.admin;

  /// Whether this user can scan tickets at the door.
  bool get canScanTickets =>
      role == UserRole.doorStaff || role == UserRole.admin;

  UserEntity copyWith({
    String? id,
    String? email,
    String? fullName,
    String? firstName,
    String? lastName,
    String? phoneNumber,
    bool? phoneVerified,
    bool? isEmailVerified,
    UserRole? role,
    String? studentId,
    String? avatarUrl,
    String? avatarLocalPath,
    DateTime? createdAt,
  }) {
    return UserEntity(
      id: id ?? this.id,
      email: email ?? this.email,
      fullName: fullName ?? this.fullName,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      phoneVerified: phoneVerified ?? this.phoneVerified,
      isEmailVerified: isEmailVerified ?? this.isEmailVerified,
      role: role ?? this.role,
      studentId: studentId ?? this.studentId,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      avatarLocalPath: avatarLocalPath ?? this.avatarLocalPath,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  List<Object?> get props => [
        id,
        email,
        fullName,
        firstName,
        lastName,
        phoneNumber,
        phoneVerified,
        isEmailVerified,
        role,
        studentId,
        avatarUrl,
        avatarLocalPath,
        createdAt,
      ];
}
