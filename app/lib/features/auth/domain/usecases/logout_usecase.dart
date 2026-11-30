import '../../../../core/utils/result.dart';
import '../repositories/auth_repository.dart';

/// Ends the current user session.
class LogoutUseCase {
  const LogoutUseCase(this._repository);

  final AuthRepository _repository;

  Future<Result<void>> call() => _repository.logout();
}
