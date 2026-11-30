import 'package:dio/dio.dart';
import 'package:http_parser/http_parser.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/storage/secure_storage.dart';
import '../../domain/entities/user_entity.dart';
import '../models/user_model.dart';

/// Contract for all remote auth operations.
abstract class AuthRemoteDataSource {
  Future<UserModel> login({required String email, required String password});

  Future<UserModel> loginWithGoogle({
    required String email,
    String? googleId,
  });

  Future<UserModel> register({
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

  Future<String> forgotPassword({required String email});

  Future<void> resetPassword({
    required String token,
    required String newPassword,
  });

  Future<void> verifyEmail({required String token});

  Future<void> resendVerification({required String email});

  Future<UserModel> updateProfile({
    String? firstName,
    String? lastName,
    String? fullName,
    String? phoneNumber,
    String? studentId,
  });

  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  });

  Future<void> logout({required String refreshToken});

  Future<UserModel> getCurrentUser();

  Future<UserModel> uploadAvatar({
    required List<int> bytes,
    required String filename,
  });

  Future<UserModel> deleteAvatar();
}

// ---------------------------------------------------------------------------
// Implementation
// ---------------------------------------------------------------------------

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  AuthRemoteDataSourceImpl({
    required ApiClient apiClient,
    required SecureStorage secureStorage,
  })  : _dio = apiClient.dio,
        _secureStorage = secureStorage;

  final Dio _dio;
  final SecureStorage _secureStorage;

  // ---------------------------------------------------------------------------
  // login
  // ---------------------------------------------------------------------------

  @override
  Future<UserModel> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _dio.post(
        '/auth/login',
        data: {'email': email, 'password': password},
      );

      final data = response.data as Map<String, dynamic>;
      await _saveTokensFromResponse(data);

      final userJson = (data['user'] ?? data['data']) as Map<String, dynamic>;
      return UserModel.fromJson(userJson);
    } on DioException catch (e) {
      throw dioToAppException(e);
    }
  }

  // ---------------------------------------------------------------------------
  // loginWithGoogle
  // ---------------------------------------------------------------------------

  @override
  Future<UserModel> loginWithGoogle({
    required String email,
    String? googleId,
  }) async {
    try {
      final response = await _dio.post(
        '/auth/google',
        data: {
          'email': email,
          if (googleId != null) 'googleId': googleId,
        },
      );

      final data = response.data as Map<String, dynamic>;
      await _saveTokensFromResponse(data);

      final userJson = (data['user'] ?? data['data']) as Map<String, dynamic>;
      return UserModel.fromJson(userJson);
    } on DioException catch (e) {
      throw dioToAppException(e);
    }
  }

  // ---------------------------------------------------------------------------
  // register
  // ---------------------------------------------------------------------------

  @override
  Future<UserModel> register({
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
      final body = <String, dynamic>{
        'email': email,
        'password': password,
        'fullName': fullName,
        if (firstName != null && firstName.isNotEmpty) 'firstName': firstName,
        if (lastName != null && lastName.isNotEmpty) 'lastName': lastName,
        if (phoneNumber != null && phoneNumber.isNotEmpty)
          'phoneNumber': phoneNumber,
        'termsAccepted': termsAccepted,
        'role': role.toJson(),
      };
      if (studentId != null && studentId.isNotEmpty) {
        body['studentId'] = studentId;
      }

      final response = await _dio.post('/auth/register', data: body);
      final data = response.data as Map<String, dynamic>;
      await _saveTokensFromResponse(data);

      final userJson = (data['user'] ?? data['data']) as Map<String, dynamic>;
      return UserModel.fromJson(userJson);
    } on DioException catch (e) {
      throw dioToAppException(e);
    }
  }

  // ---------------------------------------------------------------------------
  // forgotPassword & resetPassword
  // ---------------------------------------------------------------------------

  @override
  Future<String> forgotPassword({required String email}) async {
    try {
      final response = await _dio.post(
        '/auth/forgot-password',
        data: {'email': email},
      );
      final data = response.data as Map<String, dynamic>;
      return (data['message'] as String?) ?? 'Lien envoyé avec succès.';
    } on DioException catch (e) {
      throw dioToAppException(e);
    }
  }

  @override
  Future<void> resetPassword({
    required String token,
    required String newPassword,
  }) async {
    try {
      await _dio.post(
        '/auth/reset-password',
        data: {'token': token, 'newPassword': newPassword},
      );
    } on DioException catch (e) {
      throw dioToAppException(e);
    }
  }

  // ---------------------------------------------------------------------------
  // verifyEmail & resendVerification
  // ---------------------------------------------------------------------------

  @override
  Future<void> verifyEmail({required String token}) async {
    try {
      await _dio.post(
        '/auth/verify-email',
        data: {'token': token},
      );
    } on DioException catch (e) {
      throw dioToAppException(e);
    }
  }

  @override
  Future<void> resendVerification({required String email}) async {
    try {
      await _dio.post(
        '/auth/resend-verification',
        data: {'email': email},
      );
    } on DioException catch (e) {
      throw dioToAppException(e);
    }
  }

  // ---------------------------------------------------------------------------
  // updateProfile & changePassword
  // ---------------------------------------------------------------------------

  @override
  Future<UserModel> updateProfile({
    String? firstName,
    String? lastName,
    String? fullName,
    String? phoneNumber,
    String? studentId,
  }) async {
    try {
      final body = <String, dynamic>{
        if (firstName != null) 'firstName': firstName,
        if (lastName != null) 'lastName': lastName,
        if (fullName != null) 'fullName': fullName,
        if (phoneNumber != null) 'phoneNumber': phoneNumber,
        if (studentId != null) 'studentId': studentId,
      };

      final response = await _dio.put('/auth/profile', data: body);
      final data = response.data as Map<String, dynamic>;
      final userJson = (data['user'] ?? data['data']) as Map<String, dynamic>;
      return UserModel.fromJson(userJson);
    } on DioException catch (e) {
      throw dioToAppException(e);
    }
  }

  @override
  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    try {
      await _dio.post(
        '/auth/change-password',
        data: {
          'currentPassword': currentPassword,
          'newPassword': newPassword,
        },
      );
    } on DioException catch (e) {
      throw dioToAppException(e);
    }
  }

  // ---------------------------------------------------------------------------
  // logout
  // ---------------------------------------------------------------------------

  @override
  Future<void> logout({required String refreshToken}) async {
    try {
      await _dio.post(
        '/auth/logout',
        data: {'refreshToken': refreshToken},
      );
    } on DioException catch (e) {
      throw dioToAppException(e);
    } finally {
      await _secureStorage.clearAll();
    }
  }

  // ---------------------------------------------------------------------------
  // getCurrentUser
  // ---------------------------------------------------------------------------

  @override
  Future<UserModel> getCurrentUser() async {
    try {
      final response = await _dio.get('/auth/me');
      final data = response.data as Map<String, dynamic>;
      final userJson =
          (data['user'] ?? data['data'] ?? data) as Map<String, dynamic>;
      return UserModel.fromJson(userJson);
    } on DioException catch (e) {
      throw dioToAppException(e);
    }
  }

  // ---------------------------------------------------------------------------
  // uploadAvatar & deleteAvatar
  // ---------------------------------------------------------------------------

  @override
  Future<UserModel> uploadAvatar({
    required List<int> bytes,
    required String filename,
  }) async {
    try {
      final ext = filename.split('.').last.toLowerCase();
      final mimeSubType = (ext == 'png')
          ? 'png'
          : (ext == 'webp' ? 'webp' : 'jpeg');

      final formData = FormData.fromMap({
        'image': MultipartFile.fromBytes(
          bytes,
          filename: filename.isNotEmpty ? filename : 'avatar.jpg',
          contentType: MediaType('image', mimeSubType),
        ),
      });

      final response = await _dio.post(
        '/auth/avatar',
        data: formData,
        options: Options(
          headers: {
            'Content-Type': 'multipart/form-data',
          },
        ),
      );
      final data = response.data as Map<String, dynamic>;
      final userJson = (data['user'] ?? data['data']) as Map<String, dynamic>;
      return UserModel.fromJson(userJson);
    } on DioException catch (e) {
      throw dioToAppException(e);
    }
  }

  @override
  Future<UserModel> deleteAvatar() async {
    try {
      final response = await _dio.delete('/auth/avatar');
      final data = response.data as Map<String, dynamic>;
      final userJson = (data['user'] ?? data['data']) as Map<String, dynamic>;
      return UserModel.fromJson(userJson);
    } on DioException catch (e) {
      throw dioToAppException(e);
    }
  }

  // ---------------------------------------------------------------------------
  // Private helpers
  // ---------------------------------------------------------------------------

  Future<void> _saveTokensFromResponse(Map<String, dynamic> data) async {
    final accessToken = data['accessToken'] as String?;
    final refreshToken = data['refreshToken'] as String?;

    if (accessToken != null && refreshToken != null) {
      await _secureStorage.saveTokens(
        accessToken: accessToken,
        refreshToken: refreshToken,
      );
    }

    final userJson = data['user'] ?? data['data'];
    if (userJson is Map<String, dynamic>) {
      final role = userJson['role'] as String?;
      final id = (userJson['_id'] ?? userJson['id']) as String?;
      if (role != null) await _secureStorage.saveUserRole(role);
      if (id != null) await _secureStorage.saveUserId(id);
    }
  }
}
