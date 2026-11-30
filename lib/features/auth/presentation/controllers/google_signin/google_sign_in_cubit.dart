import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:konoz/core/cubits/safe_cubit.dart';
import 'package:konoz/core/di/dependency_injection.dart';
import 'package:konoz/core/error/app_failure.dart';
import 'package:konoz/core/local_storage/session_storage.dart';
import 'package:konoz/core/notifications/notification_service.dart';
import 'package:konoz/features/auth/data/model/user_model.dart';
import 'package:konoz/features/auth/data/repo/auth_repo.dart';

part 'google_sign_in_state.dart';

class GoogleSignInCubit extends SafeCubit<GoogleSignInState> {
  final AuthRepo _repo;
  GoogleSignInCubit(this._repo) : super(const GoogleSignInState());

  Future<void> signIn() async {
    if (state.isLoading) return;
    emit(state.copyWith(status: GoogleStatus.loading));

    final res = await _repo.signInWithGoogle();
    if (isClosed) return;

    await res.fold<Future<void>>(
      (f) async =>
          emit(state.copyWith(status: GoogleStatus.failure, failure: f)),
      (auth) async {
        if (auth == null) {
          emit(state.copyWith(status: GoogleStatus.initial)); // كنسل
          return;
        }
        // احفظ التوكن الأول، وبعدها emit
        await SessionStorage.save(
          accessToken: auth.token,
          refreshToken: auth.refreshToken,
        );
        unawaited(getIt<NotificationService>().registerToken());
        if (isClosed) return;
        emit(state.copyWith(status: GoogleStatus.success, auth: auth));
      },
    );
  }
}