part of 'auth_bloc.dart';

/// Base class for auth events.
abstract class AuthEvent extends Equatable {
  const AuthEvent();

  @override
  List<Object?> get props => [];
}

/// Event to check the current authentication status.
class AuthCheckRequested extends AuthEvent {
  const AuthCheckRequested();
}

/// Event to initiate Spotify login.
class AuthLoginRequested extends AuthEvent {
  const AuthLoginRequested();
}

/// Event to logout the current user.
class AuthLogoutRequested extends AuthEvent {
  const AuthLogoutRequested();
}

/// Event when user data needs to be refreshed.
class AuthRefreshRequested extends AuthEvent {
  const AuthRefreshRequested();
}
