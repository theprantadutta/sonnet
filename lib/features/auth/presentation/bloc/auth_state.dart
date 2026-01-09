part of 'auth_bloc.dart';

/// Enum representing the authentication status.
enum AuthStatus {
  /// Initial state, checking authentication.
  initial,

  /// Currently authenticating.
  authenticating,

  /// User is authenticated.
  authenticated,

  /// User is not authenticated.
  unauthenticated,

  /// Authentication error occurred.
  error,
}

/// State class for authentication.
class AuthState extends Equatable {
  const AuthState({
    this.status = AuthStatus.initial,
    this.user,
    this.errorMessage,
  });

  /// The current authentication status.
  final AuthStatus status;

  /// The authenticated user, if any.
  final User? user;

  /// Error message if authentication failed.
  final String? errorMessage;

  /// Creates an initial state.
  const AuthState.initial() : this();

  /// Creates an authenticating state.
  const AuthState.authenticating()
      : this(status: AuthStatus.authenticating);

  /// Creates an authenticated state with user.
  const AuthState.authenticated(User user)
      : this(status: AuthStatus.authenticated, user: user);

  /// Creates an unauthenticated state.
  const AuthState.unauthenticated()
      : this(status: AuthStatus.unauthenticated);

  /// Creates an error state.
  const AuthState.error(String message)
      : this(status: AuthStatus.error, errorMessage: message);

  /// Creates a copy with updated fields.
  AuthState copyWith({
    AuthStatus? status,
    User? user,
    String? errorMessage,
  }) {
    return AuthState(
      status: status ?? this.status,
      user: user ?? this.user,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, user, errorMessage];
}
