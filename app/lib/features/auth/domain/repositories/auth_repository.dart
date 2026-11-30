import '../../../../core/utils/result.dart';
import '../entities/user_entity.dart';

/// Contract that every auth-repository implementation must fulfil.
abstract class AuthRepository {
  /// Authenticate with [email] and [password].
  Future<Result<UserEntity>> login({
    required String email,
    required String password,
  });

  /// Authenticate with Google (OAuth / Google Sign-In)
  Future<Result<UserEntity>> loginWithGoogle({
    required String email,
    String? fullName,
    String? googleId,
  });

  /// Create a new account.
  Future<Result<UserEntity>> register({
    required String email,
    required String password,
    required String fullName,
    String? firstName,
    String? lastName,
    String? phoneNumber,
    bool termsAccepted = true,
    required UserRole role,
    String? studentId,
  });

  /// Forgot password - request recovery link / token
  Future<Result<String>> forgotPassword({required String email});

  /// Reset password using recovery token
  Future<Result<void>> resetPassword({
    required String token,
    required String newPassword,
  });

  /// Verify email with token
  Future<Result<void>> verifyEmail({required String token});

  /// Resend verification email
  Future<Result<void>> resendVerification({required String email});

  /// Update user profile details
  Future<Result<UserEntity>> updateProfile({
    String? firstName,
    String? lastName,
    String? fullName,
    String? phoneNumber,
    String? studentId,
  });

  /// Change user password
  Future<Result<void>> changePassword({
    required String currentPassword,
    required String newPassword,
  });

  /// Invalidate the current session on the server and clear local tokens.
  Future<Result<void>> logout();

  /// Fetch the profile of the currently authenticated user.
  Future<Result<UserEntity?>> getCurrentUser();

  Future<Result<UserEntity>> uploadAvatar({
    required List<int> bytes,
    required String filename,
  });

  Future<Result<UserEntity>> deleteAvatar();
}
