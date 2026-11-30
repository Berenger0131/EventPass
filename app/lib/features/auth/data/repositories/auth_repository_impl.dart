import 'dart:convert';
import 'dart:typed_data';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/errors/exceptions.dart';
import '../../../../core/storage/profile_local_storage.dart';
import '../../../../core/storage/secure_storage.dart';
import '../../../../core/utils/result.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_datasource.dart';
import '../models/user_model.dart';

/// Concrete implementation of [AuthRepository] that delegates to the
/// remote data-source, persists profiles and avatar images durably in local storage,
/// and converts exceptions to [Result] failures.
class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl({
    required AuthRemoteDataSource remoteDataSource,
    required SecureStorage secureStorage,
    ProfileLocalStorage? profileLocalStorage,
  })  : _remote = remoteDataSource,
        _secureStorage = secureStorage,
        _profileStorage = profileLocalStorage ?? ProfileLocalStorage();

  final AuthRemoteDataSource _remote;
  final SecureStorage _secureStorage;
  final ProfileLocalStorage _profileStorage;

  static const _lastProfileIdKey = 'auth_last_profile_id';

  Future<void> _cacheProfile(
    UserEntity user, {
    Uint8List? avatarBytes,
    String? localAvatarPath,
  }) async {
    // 1. Save in dedicated persistent profile storage (with documents directory file backing)
    await _profileStorage.saveUserProfile(
      user,
      avatarBytes: avatarBytes,
      localAvatarPath: localAvatarPath,
    );

    // 2. Also keep SharedPreferences entry for compatibility
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_lastProfileIdKey, user.id);
      await prefs.setString(
        'auth_profile_${user.id}',
        jsonEncode(UserModel.fromEntity(user).toJson()),
      );
    } catch (_) {}
  }

  Future<UserEntity?> _readCachedProfile() async {
    // 1. Try reading from dedicated persistent profile storage
    final persistent = await _profileStorage.getLastUserProfile();
    if (persistent != null) return persistent;

    // 2. Fallback to SharedPreferences
    try {
      final prefs = await SharedPreferences.getInstance();
      final id = prefs.getString(_lastProfileIdKey);
      if (id == null) return null;
      final raw = prefs.getString('auth_profile_$id');
      if (raw == null) return null;
      return UserModel.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  // ---------------------------------------------------------------------------
  // login
  // ---------------------------------------------------------------------------

  @override
  Future<Result<UserEntity>> login({
    required String email,
    required String password,
  }) async {
    try {
      final remoteUser = await _remote.login(email: email, password: password);
      // Check if user has previously saved durable local avatar
      final durableFile = await _profileStorage.getAvatarFile(remoteUser.id);
      final user = remoteUser.copyWith(
        avatarLocalPath: durableFile?.path,
      );
      await _cacheProfile(user);
      return Success(user);
    } on ValidationException catch (e) {
      final detail = e.details.isNotEmpty ? e.details.join('\n') : e.message;
      return Failure(detail, code: e.code);
    } on AppException catch (e) {
      return Failure(e.message, code: e.code);
    } catch (e) {
      return Failure('Erreur inattendue: $e');
    }
  }

  // ---------------------------------------------------------------------------
  // loginWithGoogle
  // ---------------------------------------------------------------------------

  @override
  Future<Result<UserEntity>> loginWithGoogle({
    required String email,
    String? fullName,
    String? googleId,
  }) async {
    try {
      final remoteUser = await _remote.loginWithGoogle(
        email: email,
        googleId: googleId,
      );
      final durableFile = await _profileStorage.getAvatarFile(remoteUser.id);
      final user = remoteUser.copyWith(
        avatarLocalPath: durableFile?.path,
      );
      await _cacheProfile(user);
      return Success(user);
    } on ValidationException catch (e) {
      final detail = e.details.isNotEmpty ? e.details.join('\n') : e.message;
      return Failure(detail, code: e.code);
    } on AppException catch (e) {
      return Failure(e.message, code: e.code);
    } catch (e) {
      return Failure('Erreur inattendue Google Sign-In: $e');
    }
  }

  // ---------------------------------------------------------------------------
  // register
  // ---------------------------------------------------------------------------

  @override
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
  }) async {
    try {
      final user = await _remote.register(
        email: email,
        password: password,
        fullName: fullName,
        firstName: firstName,
        lastName: lastName,
        phoneNumber: phoneNumber,
        termsAccepted: termsAccepted,
        role: role,
        studentId: studentId,
      );
      await _cacheProfile(user);
      return Success(user);
    } on ValidationException catch (e) {
      final detail = e.details.isNotEmpty ? e.details.join('\n') : e.message;
      return Failure(detail, code: e.code);
    } on AppException catch (e) {
      return Failure(e.message, code: e.code);
    } catch (e) {
      return Failure('Erreur inattendue: $e');
    }
  }

  // ---------------------------------------------------------------------------
  // forgotPassword & resetPassword
  // ---------------------------------------------------------------------------

  @override
  Future<Result<String>> forgotPassword({required String email}) async {
    try {
      final msg = await _remote.forgotPassword(email: email);
      return Success(msg);
    } on AppException catch (e) {
      return Failure(e.message, code: e.code);
    } catch (e) {
      return Failure('Erreur inattendue: $e');
    }
  }

  @override
  Future<Result<void>> resetPassword({
    required String token,
    required String newPassword,
  }) async {
    try {
      await _remote.resetPassword(token: token, newPassword: newPassword);
      return const Success(null);
    } on AppException catch (e) {
      return Failure(e.message, code: e.code);
    } catch (e) {
      return Failure('Erreur inattendue: $e');
    }
  }

  // ---------------------------------------------------------------------------
  // verifyEmail & resendVerification
  // ---------------------------------------------------------------------------

  @override
  Future<Result<void>> verifyEmail({required String token}) async {
    try {
      await _remote.verifyEmail(token: token);
      return const Success(null);
    } on AppException catch (e) {
      return Failure(e.message, code: e.code);
    } catch (e) {
      return Failure('Erreur inattendue: $e');
    }
  }

  @override
  Future<Result<void>> resendVerification({required String email}) async {
    try {
      await _remote.resendVerification(email: email);
      return const Success(null);
    } on AppException catch (e) {
      return Failure(e.message, code: e.code);
    } catch (e) {
      return Failure('Erreur inattendue: $e');
    }
  }

  // ---------------------------------------------------------------------------
  // updateProfile & changePassword
  // ---------------------------------------------------------------------------

  @override
  Future<Result<UserEntity>> updateProfile({
    String? firstName,
    String? lastName,
    String? fullName,
    String? phoneNumber,
    String? studentId,
  }) async {
    // 1. Immediately apply edits to local persistent storage so they are never lost
    final current = await _readCachedProfile();
    final resolvedFullName = fullName ??
        (firstName != null || lastName != null
            ? '${firstName ?? current?.firstName ?? ''} ${lastName ?? current?.lastName ?? ''}'
                .trim()
            : current?.fullName);

    final updatedLocal = current?.copyWith(
      firstName: firstName ?? current.firstName,
      lastName: lastName ?? current.lastName,
      fullName: (resolvedFullName != null && resolvedFullName.isNotEmpty)
          ? resolvedFullName
          : current.fullName,
      phoneNumber: phoneNumber ?? current.phoneNumber,
      studentId: studentId ?? current.studentId,
    );

    if (updatedLocal != null) {
      await _cacheProfile(updatedLocal);
    }

    try {
      final remoteUser = await _remote.updateProfile(
        firstName: firstName,
        lastName: lastName,
        fullName: resolvedFullName,
        phoneNumber: phoneNumber,
        studentId: studentId,
      );

      final durableFile = await _profileStorage.getAvatarFile(remoteUser.id);
      final merged = remoteUser.copyWith(
        avatarLocalPath: durableFile?.path ?? updatedLocal?.avatarLocalPath,
      );
      await _cacheProfile(merged);
      return Success(merged);
    } on AppException catch (e) {
      // If remote request fails (e.g. offline or connectivity issue),
      // the saved local updates remain 100% active and persistent
      if (updatedLocal != null) {
        return Success(updatedLocal);
      }
      return Failure(e.message, code: e.code);
    } catch (e) {
      if (updatedLocal != null) {
        return Success(updatedLocal);
      }
      return Failure('Erreur inattendue: $e');
    }
  }

  @override
  Future<Result<void>> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    try {
      await _remote.changePassword(
        currentPassword: currentPassword,
        newPassword: newPassword,
      );
      return const Success(null);
    } on AppException catch (e) {
      return Failure(e.message, code: e.code);
    } catch (e) {
      return Failure('Erreur inattendue: $e');
    }
  }

  // ---------------------------------------------------------------------------
  // logout
  // ---------------------------------------------------------------------------

  @override
  Future<Result<void>> logout() async {
    try {
      final refreshToken = await _secureStorage.getRefreshToken();
      await _remote.logout(refreshToken: refreshToken ?? '');
      return const Success(null);
    } on AppException catch (e) {
      await _secureStorage.clearAll();
      return Failure(e.message, code: e.code);
    } catch (e) {
      await _secureStorage.clearAll();
      return Failure('Erreur inattendue lors de la déconnexion: $e');
    }
  }

  // ---------------------------------------------------------------------------
  // getCurrentUser
  // ---------------------------------------------------------------------------

  @override
  Future<Result<UserEntity?>> getCurrentUser() async {
    try {
      final token = await _secureStorage.getAccessToken();
      if (token == null || token.isEmpty) {
        final local = await _readCachedProfile();
        if (local != null) return Success(local);
        return const Success(null);
      }

      final cached = await _readCachedProfile();

      try {
        final remoteUser = await _remote.getCurrentUser();
        final durableFile = await _profileStorage.getAvatarFile(remoteUser.id);
        final merged = remoteUser.copyWith(
          avatarLocalPath: durableFile?.path ?? cached?.avatarLocalPath,
        );
        await _cacheProfile(merged);
        return Success(merged);
      } on UnauthorizedException {
        await _secureStorage.clearAll();
        return const Success(null);
      } catch (_) {
        // Fallback to durable local profile if remote is unreachable
        if (cached != null) return Success(cached);
        rethrow;
      }
    } on AppException catch (e) {
      final cached = await _readCachedProfile();
      if (cached != null) return Success(cached);
      return Failure(e.message, code: e.code);
    } catch (e) {
      final cached = await _readCachedProfile();
      if (cached != null) return Success(cached);
      return Failure('Erreur inattendue: $e');
    }
  }

  // ---------------------------------------------------------------------------
  // avatar
  // ---------------------------------------------------------------------------

  @override
  Future<Result<UserEntity>> uploadAvatar({
    required List<int> bytes,
    required String filename,
  }) async {
    final current = await _readCachedProfile();
    final userId =
        current?.id ?? (await _secureStorage.getUserId()) ?? 'user_profile';
    final uBytes = Uint8List.fromList(bytes);

    // 1. Immediately store the avatar file in persistent documents directory
    final localPath = await _profileStorage.saveAvatarImage(
      userId: userId,
      bytes: uBytes,
      filename: filename,
    );

    final locallyUpdated = current?.copyWith(
      avatarLocalPath: localPath,
    );
    if (locallyUpdated != null) {
      await _cacheProfile(
        locallyUpdated,
        avatarBytes: uBytes,
        localAvatarPath: localPath,
      );
    }

    try {
      final remoteUser =
          await _remote.uploadAvatar(bytes: bytes, filename: filename);
      final merged = remoteUser.copyWith(
        avatarLocalPath: localPath ?? locallyUpdated?.avatarLocalPath,
      );
      await _cacheProfile(
        merged,
        avatarBytes: uBytes,
        localAvatarPath: localPath,
      );
      return Success(merged);
    } on AppException catch (e) {
      // If remote upload fails (offline / server issue), the durable local copy is preserved!
      if (locallyUpdated != null) {
        return Success(locallyUpdated);
      }
      return Failure(e.message, code: e.code);
    } catch (e) {
      if (locallyUpdated != null) {
        return Success(locallyUpdated);
      }
      return Failure('Erreur inattendue lors de l’envoi de la photo: $e');
    }
  }

  @override
  Future<Result<UserEntity>> deleteAvatar() async {
    final current = await _readCachedProfile();
    final userId =
        current?.id ?? (await _secureStorage.getUserId()) ?? 'user_profile';

    // 1. Permanently remove local avatar file from persistent storage
    await _profileStorage.deleteAvatarImage(userId);

    final locallyUpdated = current?.copyWith(
      avatarUrl: '',
      avatarLocalPath: '',
    );
    if (locallyUpdated != null) {
      await _cacheProfile(locallyUpdated);
    }

    try {
      final remoteUser = await _remote.deleteAvatar();
      await _cacheProfile(remoteUser);
      return Success(remoteUser);
    } on AppException catch (e) {
      if (locallyUpdated != null) {
        return Success(locallyUpdated);
      }
      return Failure(e.message, code: e.code);
    } catch (e) {
      if (locallyUpdated != null) {
        return Success(locallyUpdated);
      }
      return Failure(
          'Erreur inattendue lors de la suppression de la photo: $e');
    }
  }
}
