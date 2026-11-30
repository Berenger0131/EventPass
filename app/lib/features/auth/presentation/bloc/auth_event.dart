part of 'auth_bloc.dart';

sealed class AuthEvent extends Equatable {
  const AuthEvent();

  @override
  List<Object?> get props => [];
}

/// Dispatched on app start to verify if a valid session exists.
class AuthCheckRequested extends AuthEvent {
  const AuthCheckRequested();
}

/// Dispatched when the user submits the login form.
class AuthLoginRequested extends AuthEvent {
  const AuthLoginRequested({required this.email, required this.password});

  final String email;
  final String password;

  @override
  List<Object?> get props => [email, password];
}

/// Dispatched when the user clicks 'Continuer avec Google'.
class AuthGoogleLoginRequested extends AuthEvent {
  const AuthGoogleLoginRequested({
    required this.email,
    this.fullName,
    this.googleId,
  });

  final String email;
  final String? fullName;
  final String? googleId;

  @override
  List<Object?> get props => [email, fullName, googleId];
}

/// Dispatched when the user submits the registration form.
class AuthRegisterRequested extends AuthEvent {
  const AuthRegisterRequested({
    required this.email,
    required this.password,
    required this.fullName,
    this.firstName,
    this.lastName,
    this.phoneNumber,
    this.termsAccepted = true,
    required this.role,
    this.studentId,
  });

  final String email;
  final String password;
  final String fullName;
  final String? firstName;
  final String? lastName;
  final String? phoneNumber;
  final bool termsAccepted;
  final UserRole role;
  final String? studentId;

  @override
  List<Object?> get props => [
        email,
        password,
        fullName,
        firstName,
        lastName,
        phoneNumber,
        termsAccepted,
        role,
        studentId,
      ];
}

/// Dispatched when requesting password recovery.
class AuthForgotPasswordRequested extends AuthEvent {
  const AuthForgotPasswordRequested({required this.email});
  final String email;

  @override
  List<Object?> get props => [email];
}

/// Dispatched when resetting password with a recovery token.
class AuthResetPasswordRequested extends AuthEvent {
  const AuthResetPasswordRequested({
    required this.token,
    required this.newPassword,
  });
  final String token;
  final String newPassword;

  @override
  List<Object?> get props => [token, newPassword];
}

/// Dispatched when user updates profile details.
class AuthUpdateProfileRequested extends AuthEvent {
  const AuthUpdateProfileRequested({
    this.firstName,
    this.lastName,
    this.fullName,
    this.phoneNumber,
    this.studentId,
  });

  final String? firstName;
  final String? lastName;
  final String? fullName;
  final String? phoneNumber;
  final String? studentId;

  @override
  List<Object?> get props => [
        firstName,
        lastName,
        fullName,
        phoneNumber,
        studentId,
      ];
}

/// Dispatched when user changes password.
class AuthChangePasswordRequested extends AuthEvent {
  const AuthChangePasswordRequested({
    required this.currentPassword,
    required this.newPassword,
  });

  final String currentPassword;
  final String newPassword;

  @override
  List<Object?> get props => [currentPassword, newPassword];
}

/// Dispatched when the user taps the logout button.
class AuthLogoutRequested extends AuthEvent {
  const AuthLogoutRequested();
}
