import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:konoz/core/cubits/safe_cubit.dart';
import 'package:konoz/core/di/dependency_injection.dart';
import 'package:konoz/core/error/app_failure.dart';
import 'package:konoz/core/local_storage/session_storage.dart';
import 'package:konoz/core/notifications/notification_service.dart';
import 'package:konoz/features/auth/data/model/user_model.dart';
import 'package:konoz/features/auth/data/repo/auth_repo.dart';

part 'apple_sign_in_state.dart';

class AppleSignInCubit extends SafeCubit<AppleSignInState> {
  final AuthRepo _repo;
  AppleSignInCubit(this._repo) : super(const AppleSignInState());

  Future<void> signIn() async {
    if (state.isLoading) return;
    emit(state.copyWith(status: AppleStatus.loading));

    final res = await _repo.signInWithApple();
    if (isClosed) return;

    await res.fold<Future<void>>(
      (f) async =>
          emit(state.copyWith(status: AppleStatus.failure, failure: f)),
      (auth) async {
        // null يعني كنسل، فنرجع للحالة الأولى من غير خطأ
        if (auth == null) {
          emit(state.copyWith(status: AppleStatus.initial));
          return;
        }
        // احفظ التوكن الأول، وبعدها emit، عشان getProfile تلاقيه جاهز
        await SessionStorage.save(
          accessToken: auth.token,
          refreshToken: auth.refreshToken,
        );
        unawaited(getIt<NotificationService>().registerToken());
        if (isClosed) return;
        emit(state.copyWith(status: AppleStatus.success, auth: auth));
      },
    );
  }
}