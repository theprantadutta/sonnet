import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/user.dart';
import '../../domain/usecases/check_auth_status.dart';
import '../../domain/usecases/get_current_user.dart';
import '../../domain/usecases/login_with_spotify.dart';
import '../../domain/usecases/logout.dart';

part 'auth_event.dart';
part 'auth_state.dart';

/// BLoC for managing authentication state.
class AuthBloc extends Bloc<AuthEvent, AuthState> {
  AuthBloc({
    required LoginWithSpotify loginWithSpotify,
    required Logout logout,
    required GetCurrentUser getCurrentUser,
    required CheckAuthStatus checkAuthStatus,
  })  : _loginWithSpotify = loginWithSpotify,
        _logout = logout,
        _getCurrentUser = getCurrentUser,
        _checkAuthStatus = checkAuthStatus,
        super(const AuthState.initial()) {
    on<AuthCheckRequested>(_onAuthCheckRequested);
    on<AuthLoginRequested>(_onAuthLoginRequested);
    on<AuthLogoutRequested>(_onAuthLogoutRequested);
    on<AuthRefreshRequested>(_onAuthRefreshRequested);
  }

  final LoginWithSpotify _loginWithSpotify;
  final Logout _logout;
  final GetCurrentUser _getCurrentUser;
  final CheckAuthStatus _checkAuthStatus;

  /// Handles checking authentication status on app start.
  Future<void> _onAuthCheckRequested(
    AuthCheckRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthState.authenticating());

    final isAuthenticated = await _checkAuthStatus();

    if (isAuthenticated) {
      final result = await _getCurrentUser();
      result.fold(
        (failure) => emit(const AuthState.unauthenticated()),
        (user) => emit(AuthState.authenticated(user)),
      );
    } else {
      emit(const AuthState.unauthenticated());
    }
  }

  /// Handles login request.
  Future<void> _onAuthLoginRequested(
    AuthLoginRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthState.authenticating());

    final result = await _loginWithSpotify();

    result.fold(
      (failure) => emit(AuthState.error(failure.message)),
      (user) => emit(AuthState.authenticated(user)),
    );
  }

  /// Handles logout request.
  Future<void> _onAuthLogoutRequested(
    AuthLogoutRequested event,
    Emitter<AuthState> emit,
  ) async {
    await _logout();
    emit(const AuthState.unauthenticated());
  }

  /// Handles refresh request.
  Future<void> _onAuthRefreshRequested(
    AuthRefreshRequested event,
    Emitter<AuthState> emit,
  ) async {
    final result = await _getCurrentUser();

    result.fold(
      (failure) {
        // If refresh fails, keep current state but could show error
        emit(state.copyWith(errorMessage: failure.message));
      },
      (user) => emit(AuthState.authenticated(user)),
    );
  }
}
