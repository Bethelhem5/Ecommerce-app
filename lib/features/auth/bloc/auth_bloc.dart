import 'package:flutter_bloc/flutter_bloc.dart';
import 'auth_event.dart';
import 'auth_state.dart';
import '../data/auth_repository.dart';
import '../../../core/network/network_exceptions.dart';
import '../../../core/network/api_client.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final AuthRepository repository;

  AuthBloc(this.repository) : super(AuthInitial()) {
    on<LoginRequested>(_onLogin);
    on<RegisterRequested>(_onRegister);
    on<LogoutRequested>(_onLogout);
  }

  Future<void> _onLogin(
    LoginRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());
    try {
      final user = await repository.login(
        event.email,
        event.password,
      );

      ApiClient.setToken(user.token);

      emit(AuthAuthenticated(
        user: user,
        token: user.token,
      ));
    } catch (e) {
      emit(AuthError(NetworkExceptions.getErrorMessage(e)));
    }
  }

  Future<void> _onRegister(
    RegisterRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());
    try {
      await repository.register(
        event.name,
        event.email,
        event.password,
      );

      emit(const AuthSuccess(
        message: 'Registration successful. Please log in.',
      ));
    } catch (e) {
      emit(AuthError(NetworkExceptions.getErrorMessage(e)));
    }
  }

  void _onLogout(
    LogoutRequested event,
    Emitter<AuthState> emit,
  ) {
    ApiClient.clearToken(); // optional but recommended
    emit(AuthInitial());
  }
}
