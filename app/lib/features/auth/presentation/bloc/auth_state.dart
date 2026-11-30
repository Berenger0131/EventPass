part of 'auth_bloc.dart';

sealed class AuthState extends Equatable {
  const AuthState();

  @override
  List<Object?> get props => [];
}

/// Not yet determined whether a session exists (app start).
class AuthInitial extends AuthState {
  const AuthInitial();
}

/// An async auth operation is in progress.
class AuthLoading extends AuthState {
  const AuthLoading();
}

/// A valid session exists and [user] is loaded.
class AuthAuthenticated extends AuthState {
  const AuthAuthenticated(this.user);

  final UserEntity user;

  @override
  List<Object?> get props => [user];
}

/// No session is active (logged out or never logged in).
class AuthUnauthenticated extends AuthState {
  const AuthUnauthenticated();
}

/// A one-shot action succeeded (like forgot password, change password).
class AuthActionSuccess extends AuthState {
  const AuthActionSuccess(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}

/// An auth operation failed with [message].
class AuthError extends AuthState {
  const AuthError(this.message, {this.code});

  final String message;
  final String? code;

  @override
  List<Object?> get props => [message, code];
}
