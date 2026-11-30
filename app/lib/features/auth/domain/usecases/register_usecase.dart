import '../../../../core/utils/result.dart';
import '../entities/user_entity.dart';
import '../repositories/auth_repository.dart';

/// Registers a new user account and returns their [UserEntity].
class RegisterUseCase {
  const RegisterUseCase(this._repository);

  final AuthRepository _repository;

  Future<Result<UserEntity>> call({
    required String email,
    required String password,
    required String fullName,
    String? firstName,
    String? lastName,
    String? phoneNumber,
    bool termsAccepted = true,
    required UserRole role,
    String? studentId,
  }) =>
      _repository.register(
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
}
