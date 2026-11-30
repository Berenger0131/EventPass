/// Base class for all data-layer exceptions.
abstract class AppException implements Exception {
  final String message;
  final String? code;

  const AppException(this.message, {this.code});

  @override
  String toString() => 'AppException(code: $code, message: $message)';
}

// ---------------------------------------------------------------------------
// Concrete exceptions
// ---------------------------------------------------------------------------

/// Thrown when the network is unreachable or the request times out.
class NetworkException extends AppException {
  const NetworkException([
    super.message = 'Problème de connexion réseau.',
    String? code,
  ]) : super(code: code);
}

/// Thrown on HTTP 401.
class UnauthorizedException extends AppException {
  const UnauthorizedException([
    super.message = 'Non autorisé.',
    String? code,
  ]) : super(code: code);
}

/// Thrown on HTTP 403.
class ForbiddenException extends AppException {
  const ForbiddenException([
    super.message = 'Accès refusé.',
    String? code,
  ]) : super(code: code);
}

/// Thrown on HTTP 404.
class NotFoundException extends AppException {
  const NotFoundException([
    super.message = 'Ressource introuvable.',
    String? code,
  ]) : super(code: code);
}

/// Thrown on HTTP 400 / 422 (validation errors).
class ValidationException extends AppException {
  final List<String> details;

  const ValidationException(
    super.message, {
    super.code,
    this.details = const [],
  });
}

/// Thrown on HTTP 5xx.
class ServerException extends AppException {
  const ServerException([
    super.message = 'Erreur serveur inattendue.',
    String? code,
  ]) : super(code: code);
}

/// Thrown when local storage operations fail.
class CacheException extends AppException {
  const CacheException([
    super.message = 'Erreur de cache local.',
    String? code,
  ]) : super(code: code);
}
