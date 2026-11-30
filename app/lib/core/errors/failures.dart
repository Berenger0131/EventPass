import 'package:equatable/equatable.dart';

/// Base class for all domain-layer failures.
abstract class Failure extends Equatable {
  final String message;
  final String? code;

  const Failure(this.message, {this.code});

  @override
  List<Object?> get props => [message, code];
}

// ---------------------------------------------------------------------------
// Concrete failures
// ---------------------------------------------------------------------------

/// Covers network, timeout and unreachable-server situations.
class NetworkFailure extends Failure {
  const NetworkFailure(
      [super.message = 'Problème de connexion réseau.', String? code])
      : super(code: code);
}

/// HTTP 401 – token missing or invalid.
class UnauthorizedFailure extends Failure {
  const UnauthorizedFailure([super.message = 'Non autorisé.', String? code])
      : super(code: code);
}

/// HTTP 403 – authenticated but not permitted.
class ForbiddenFailure extends Failure {
  const ForbiddenFailure([super.message = 'Accès refusé.', String? code])
      : super(code: code);
}

/// HTTP 404 – resource not found.
class NotFoundFailure extends Failure {
  const NotFoundFailure(
      [super.message = 'Ressource introuvable.', String? code])
      : super(code: code);
}

/// HTTP 422 / 400 – validation error from the server.
class ValidationFailure extends Failure {
  final List<String> details;

  const ValidationFailure(
    super.message, {
    super.code,
    this.details = const [],
  });

  @override
  List<Object?> get props => [message, code, details];
}

/// Any other server-side error (5xx, etc.).
class ServerFailure extends Failure {
  const ServerFailure(
      [super.message = 'Erreur serveur inattendue.', String? code])
      : super(code: code);
}

/// Local storage / cache errors.
class CacheFailure extends Failure {
  const CacheFailure([super.message = 'Erreur de cache local.', String? code])
      : super(code: code);
}

/// Catch-all for any unrecognised error.
class UnknownFailure extends Failure {
  const UnknownFailure(
      [super.message = 'Une erreur inconnue s\'est produite.', String? code])
      : super(code: code);
}
