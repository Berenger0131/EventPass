import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../domain/usecases/get_current_user_usecase.dart';
import '../../domain/usecases/login_usecase.dart';
import '../../domain/usecases/logout_usecase.dart';
import '../../domain/usecases/register_usecase.dart';
import '../../../../core/utils/result.dart';

part 'auth_event.dart';
part 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  AuthBloc({
    required LoginUseCase loginUseCase,
    required RegisterUseCase registerUseCase,
    required LogoutUseCase logoutUseCase,
    required GetCurrentUserUseCase getCurrentUserUseCase,
    AuthRepository? authRepository,
  })  : _loginUseCase = loginUseCase,
        _registerUseCase = registerUseCase,
        _logoutUseCase = logoutUseCase,
        _getCurrentUserUseCase = getCurrentUserUseCase,
        _authRepository = authRepository,
        super(const AuthInitial()) {
    on<AuthCheckRequested>(_onCheckRequested);
    on<AuthLoginRequested>(_onLoginRequested);
    on<AuthGoogleLoginRequested>(_onGoogleLoginRequested);
    on<AuthRegisterRequested>(_onRegisterRequested);
    on<AuthForgotPasswordRequested>(_onForgotPasswordRequested);
    on<AuthResetPasswordRequested>(_onResetPasswordRequested);
    on<AuthUpdateProfileRequested>(_onUpdateProfileRequested);
    on<AuthChangePasswordRequested>(_onChangePasswordRequested);
    on<AuthLogoutRequested>(_onLogoutRequested);
  }

  final LoginUseCase _loginUseCase;
  final RegisterUseCase _registerUseCase;
  final LogoutUseCase _logoutUseCase;
  final GetCurrentUserUseCase _getCurrentUserUseCase;
  final AuthRepository? _authRepository;

  // ---------------------------------------------------------------------------
  // Check session
  // ---------------------------------------------------------------------------

  Future<void> _onCheckRequested(
    AuthCheckRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());
    final result = await _getCurrentUserUseCase();
    switch (result) {
      case Success(:final data):
        if (data != null) {
          emit(AuthAuthenticated(data));
        } else {
          emit(const AuthUnauthenticated());
        }
      case Failure():
        emit(const AuthUnauthenticated());
    }
  }

  // ---------------------------------------------------------------------------
  // Login
  // ---------------------------------------------------------------------------

  Future<void> _onLoginRequested(
    AuthLoginRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());
    final result = await _loginUseCase(
      email: event.email,
      password: event.password,
    );
    switch (result) {
      case Success(:final data):
        emit(AuthAuthenticated(data));
      case Failure(:final message, :final code):
        emit(AuthError(message, code: code));
    }
  }

  // ---------------------------------------------------------------------------
  // Google Login
  // ---------------------------------------------------------------------------

  Future<void> _onGoogleLoginRequested(
    AuthGoogleLoginRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());
    if (_authRepository == null) {
      emit(const AuthError('Service d\'authentification indisponible'));
      return;
    }
    final result = await _authRepository.loginWithGoogle(
      email: event.email,
      fullName: event.fullName,
      googleId: event.googleId,
    );
    switch (result) {
      case Success(:final data):
        emit(AuthAuthenticated(data));
      case Failure(:final message, :final code):
        emit(AuthError(message, code: code));
    }
  }

  // ---------------------------------------------------------------------------
  // Register
  // ---------------------------------------------------------------------------

  Future<void> _onRegisterRequested(
    AuthRegisterRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());
    final result = await _registerUseCase(
      email: event.email,
      password: event.password,
      fullName: event.fullName,
      firstName: event.firstName,
      lastName: event.lastName,
      phoneNumber: event.phoneNumber,
      termsAccepted: event.termsAccepted,
      role: event.role,
      studentId: event.studentId,
    );
    switch (result) {
      case Success(:final data):
        emit(AuthAuthenticated(data));
      case Failure(:final message, :final code):
        emit(AuthError(message, code: code));
    }
  }

  // ---------------------------------------------------------------------------
  // Forgot & Reset Password
  // ---------------------------------------------------------------------------

  Future<void> _onForgotPasswordRequested(
    AuthForgotPasswordRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());
    if (_authRepository == null) {
      emit(const AuthError('Service d\'authentification indisponible'));
      return;
    }
    final result = await _authRepository.forgotPassword(email: event.email);
    switch (result) {
      case Success(:final data):
        emit(AuthActionSuccess(data));
      case Failure(:final message, :final code):
        emit(AuthError(message, code: code));
    }
  }

  Future<void> _onResetPasswordRequested(
    AuthResetPasswordRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());
    if (_authRepository == null) {
      emit(const AuthError('Service d\'authentification indisponible'));
      return;
    }
    final result = await _authRepository.resetPassword(
      token: event.token,
      newPassword: event.newPassword,
    );
    switch (result) {
      case Success():
        emit(const AuthActionSuccess(
            'Mot de passe réinitialisé avec succès. Veuillez vous connecter.'));
      case Failure(:final message, :final code):
        emit(AuthError(message, code: code));
    }
  }

  // ---------------------------------------------------------------------------
  // Profile & Password Update
  // ---------------------------------------------------------------------------

  Future<void> _onUpdateProfileRequested(
    AuthUpdateProfileRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());
    if (_authRepository == null) {
      emit(const AuthError('Service d\'authentification indisponible'));
      return;
    }
    final result = await _authRepository.updateProfile(
      firstName: event.firstName,
      lastName: event.lastName,
      fullName: event.fullName,
      phoneNumber: event.phoneNumber,
      studentId: event.studentId,
    );
    switch (result) {
      case Success(:final data):
        emit(AuthAuthenticated(data));
      case Failure(:final message, :final code):
        emit(AuthError(message, code: code));
    }
  }

  Future<void> _onChangePasswordRequested(
    AuthChangePasswordRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());
    if (_authRepository == null) {
      emit(const AuthError('Service d\'authentification indisponible'));
      return;
    }
    final result = await _authRepository.changePassword(
      currentPassword: event.currentPassword,
      newPassword: event.newPassword,
    );
    switch (result) {
      case Success():
        emit(const AuthActionSuccess('Mot de passe modifié avec succès.'));
      case Failure(:final message, :final code):
        emit(AuthError(message, code: code));
    }
  }

  // ---------------------------------------------------------------------------
  // Logout
  // ---------------------------------------------------------------------------

  Future<void> _onLogoutRequested(
    AuthLogoutRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());
    final result = await _logoutUseCase();
    switch (result) {
      case Success():
        emit(const AuthUnauthenticated());
      case Failure(:final message, :final code):
        emit(AuthError(message, code: code));
    }
  }
}
