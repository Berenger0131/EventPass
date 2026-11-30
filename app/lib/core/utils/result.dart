/// A discriminated-union Result type for use across all layers.
///
/// Usage:
/// ```dart
/// Result<User> result = await authRepository.login(email, password);
/// switch (result) {
///   case Success(:final data):  // use data
///   case Failure(:final message): // show message
/// }
/// ```
sealed class Result<T> {
  const Result();
}

/// Represents a successful operation carrying a value of type [T].
final class Success<T> extends Result<T> {
  final T data;
  const Success(this.data);
}

/// Represents a failed operation with a human-readable [message] and an
/// optional machine-readable [code].
final class Failure<T> extends Result<T> {
  final String message;
  final String? code;
  const Failure(this.message, {this.code});
}
