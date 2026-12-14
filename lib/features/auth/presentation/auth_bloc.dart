import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../domain/auth_repository.dart';
import '../domain/sign_in.dart';
import '../domain/user.dart';

sealed class AuthEvent extends Equatable {
  const AuthEvent();
  @override
  List<Object?> get props => [];
}

final class AuthStarted extends AuthEvent {}

final class AuthSubmitted extends AuthEvent {
  const AuthSubmitted({required this.email, required this.password});
  final String email;
  final String password;
  @override
  List<Object?> get props => [email, password];
}

final class AuthSignedOut extends AuthEvent {}

sealed class AuthState extends Equatable {
  const AuthState();
  @override
  List<Object?> get props => [];
}

final class AuthInitial extends AuthState {}

final class AuthLoading extends AuthState {}

final class AuthAuthenticated extends AuthState {
  const AuthAuthenticated(this.user);
  final User user;
  @override
  List<Object?> get props => [user];
}

final class AuthUnauthenticated extends AuthState {}

final class AuthFailureState extends AuthState {
  const AuthFailureState(this.message);
  final String message;
  @override
  List<Object?> get props => [message];
}

final class AuthBloc extends Bloc<AuthEvent, AuthState> {
  AuthBloc(this._repository, this._signIn) : super(AuthInitial()) {
    on<AuthStarted>(_onStarted);
    on<AuthSubmitted>(_onSubmitted);
    on<AuthSignedOut>(_onSignedOut);
  }

  final AuthRepository _repository;
  final SignIn _signIn;

  Future<void> _onStarted(AuthStarted event, Emitter<AuthState> emit) async {
    emit(AuthLoading());
    try {
      final result = await _repository.currentUser();
      result.fold(
        (failure) => emit(AuthFailureState(failure.message)),
        (user) => emit(
          user == null ? AuthUnauthenticated() : AuthAuthenticated(user),
        ),
      );
    } catch (_) {
      emit(
        const AuthFailureState(
          'Unable to restore your session. Please try again.',
        ),
      );
    }
  }

  Future<void> _onSubmitted(
    AuthSubmitted event,
    Emitter<AuthState> emit,
  ) async {
    if (state is AuthLoading) return;

    // Keep the branded progress indicator visible long enough to be noticed,
    // even when a local/mock authentication repository responds immediately.
    final loadingTimer = Stopwatch()..start();
    emit(AuthLoading());

    try {
      final result = await _signIn(
        email: event.email,
        password: event.password,
      );
      await _ensureMinimumLoadingTime(loadingTimer);
      result.fold(
        (failure) => emit(AuthFailureState(failure.message)),
        (user) => emit(AuthAuthenticated(user)),
      );
    } catch (_) {
      await _ensureMinimumLoadingTime(loadingTimer);
      emit(
        const AuthFailureState(
          'Sign-in failed unexpectedly. Please try again.',
        ),
      );
    }
  }

  Future<void> _ensureMinimumLoadingTime(Stopwatch timer) async {
    const minimumVisibleDuration = Duration(milliseconds: 900);
    final remaining = minimumVisibleDuration - timer.elapsed;
    if (remaining > Duration.zero) {
      await Future<void>.delayed(remaining);
    }
  }

  Future<void> _onSignedOut(
    AuthSignedOut event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());
    try {
      final result = await _repository.signOut();
      result.fold(
        (failure) => emit(AuthFailureState(failure.message)),
        (_) => emit(AuthUnauthenticated()),
      );
    } catch (_) {
      emit(const AuthFailureState('Sign-out failed. Please try again.'));
    }
  }
}
