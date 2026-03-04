import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:news_app_clean_architecture/features/auth/domain/entities/user_entity.dart';
import 'package:news_app_clean_architecture/features/auth/domain/usecases/get_current_user_usecase.dart';
import 'package:news_app_clean_architecture/features/auth/domain/usecases/sign_in_usecase.dart';
import 'package:news_app_clean_architecture/features/auth/domain/usecases/sign_out_usecase.dart';
import 'package:news_app_clean_architecture/features/auth/domain/usecases/sign_up_usecase.dart';

// ─── Events ───────────────────────────────────────────────────────────────────

abstract class AuthEvent extends Equatable {
  const AuthEvent();
  @override
  List<Object?> get props => [];
}

class AuthCheckStatusEvent extends AuthEvent {
  const AuthCheckStatusEvent();
}

class AuthSignInEvent extends AuthEvent {
  final String email;
  final String password;
  const AuthSignInEvent({required this.email, required this.password});
  @override
  List<Object?> get props => [email, password];
}

class AuthSignUpEvent extends AuthEvent {
  final String email;
  final String password;
  final String displayName;
  const AuthSignUpEvent({
    required this.email,
    required this.password,
    required this.displayName,
  });
  @override
  List<Object?> get props => [email, password, displayName];
}

class AuthSignOutEvent extends AuthEvent {
  const AuthSignOutEvent();
}

// ─── States ───────────────────────────────────────────────────────────────────

abstract class AuthState extends Equatable {
  const AuthState();
  @override
  List<Object?> get props => [];
}

class AuthInitial extends AuthState {}

/// Emitted ONLY during the initial startup auth check so main.dart can
/// show the splash screen without interfering with login/signup loading.
class AuthInitializing extends AuthState {}

/// Emitted during login and sign-up attempts.
/// main.dart keeps LoginScreen alive during this state so errors can show.
class AuthLoading extends AuthState {}

class AuthAuthenticated extends AuthState {
  final UserEntity user;

  /// True when the user has not yet completed the onboarding swipe flow.
  /// Routing in main.dart uses this to decide between /Onboarding and /Home.
  final bool requiresOnboarding;

  const AuthAuthenticated(this.user, {this.requiresOnboarding = false});
  @override
  List<Object?> get props => [user, requiresOnboarding];
}

class AuthUnauthenticated extends AuthState {}

class AuthError extends AuthState {
  final String message;
  const AuthError(this.message);
  @override
  List<Object?> get props => [message];
}

// ─── Bloc ─────────────────────────────────────────────────────────────────────

/// [Architecture rule 3.2.1] UI state management only — no business logic.
/// [Architecture rule 3.2.2] ONLY place that interacts with auth use cases.
/// [Architecture rule 3.2.3] Interacts exclusively with use cases, not repositories.
class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final SignInUseCase _signInUseCase;
  final SignUpUseCase _signUpUseCase;
  final SignOutUseCase _signOutUseCase;
  final GetCurrentUserUseCase _getCurrentUserUseCase;

  /// Injected as a callback to avoid cross-feature type coupling.
  /// Returns true when the user has not yet completed onboarding.
  final Future<bool> Function() _needsOnboarding;

  AuthBloc(
    this._signInUseCase,
    this._signUpUseCase,
    this._signOutUseCase,
    this._getCurrentUserUseCase, {
    required Future<bool> Function() needsOnboarding,
  })  : _needsOnboarding = needsOnboarding,
        super(AuthInitial()) {
    on<AuthCheckStatusEvent>(_onCheckStatus);
    on<AuthSignInEvent>(_onSignIn);
    on<AuthSignUpEvent>(_onSignUp);
    on<AuthSignOutEvent>(_onSignOut);
  }

  Future<void> _onCheckStatus(
      AuthCheckStatusEvent event, Emitter<AuthState> emit) async {
    // Use AuthInitializing (not AuthLoading) so main.dart can show the splash
    // screen during startup without unmounting LoginScreen during sign-in.
    emit(AuthInitializing());
    try {
      final user = await _getCurrentUserUseCase();
      if (user != null) {
        final needsOnboarding = await _needsOnboarding();
        emit(AuthAuthenticated(user, requiresOnboarding: needsOnboarding));
      } else {
        emit(AuthUnauthenticated());
      }
    } catch (_) {
      emit(AuthUnauthenticated());
    }
  }

  Future<void> _onSignIn(
      AuthSignInEvent event, Emitter<AuthState> emit) async {
    emit(AuthLoading());
    try {
      final user = await _signInUseCase(
        params: SignInParams(email: event.email, password: event.password),
      );
      final needsOnboarding = await _needsOnboarding();
      emit(AuthAuthenticated(user, requiresOnboarding: needsOnboarding));
    } catch (e) {
      emit(AuthError(_friendlyMessage(e)));
    }
  }

  Future<void> _onSignUp(
      AuthSignUpEvent event, Emitter<AuthState> emit) async {
    emit(AuthLoading());
    try {
      final user = await _signUpUseCase(
        params: SignUpParams(
          email: event.email,
          password: event.password,
          displayName: event.displayName,
        ),
      );
      // New accounts always need onboarding — don't even check local state
      emit(AuthAuthenticated(user, requiresOnboarding: true));
    } catch (e) {
      emit(AuthError(_friendlyMessage(e)));
    }
  }

  Future<void> _onSignOut(
      AuthSignOutEvent event, Emitter<AuthState> emit) async {
    await _signOutUseCase();
    emit(AuthUnauthenticated());
  }

  /// Converts Firebase auth exceptions to user-friendly messages.
  String _friendlyMessage(Object e) {
    final msg = e.toString().toLowerCase();

    // ── Invalid credentials (covers old + new Firebase SDK) ─────────────────
    if (msg.contains('user-not-found') ||
        msg.contains('wrong-password') ||
        msg.contains('invalid-credential') ||
        msg.contains('invalid_credential') ||
        msg.contains('invalid-login-credentials') ||
        msg.contains('invalid_login_credentials') ||
        msg.contains('invalid-password') ||
        msg.contains('user-disabled')) {
      return 'Incorrect email or password. Please try again.';
    }

    // ── Registration errors ──────────────────────────────────────────────────
    if (msg.contains('email-already-in-use') ||
        msg.contains('email_already_in_use')) {
      return 'An account with this email already exists.';
    }
    if (msg.contains('weak-password') || msg.contains('weak_password')) {
      return 'Password must be at least 6 characters.';
    }

    // ── Email format ─────────────────────────────────────────────────────────
    if (msg.contains('invalid-email') || msg.contains('invalid_email')) {
      return 'Please enter a valid email address.';
    }

    // ── Network / setup issues ────────────────────────────────────────────────
    if (msg.contains('network-request-failed') ||
        msg.contains('network_request_failed')) {
      return 'No internet connection. Please check your network.';
    }
    if (msg.contains('too-many-requests') ||
        msg.contains('too_many_requests')) {
      return 'Too many attempts. Please wait a moment and try again.';
    }
    if (msg.contains('operation-not-allowed') ||
        msg.contains('operation_not_allowed')) {
      return 'Email/password sign-in is not enabled. Contact support.';
    }
    if (msg.contains('channel-error') || msg.contains('channel_error') ||
        msg.contains('pigeon')) {
      return 'Firebase is not initialised correctly. Please restart the app.';
    }

    // ── Fallback ─────────────────────────────────────────────────────────────
    return 'Something went wrong. Please try again.\n(${e.runtimeType})';
  }
}
