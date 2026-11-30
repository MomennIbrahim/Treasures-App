part of 'apple_sign_in_cubit.dart';

enum AppleStatus { initial, loading, success, failure }

class AppleSignInState extends Equatable {
  final AppleStatus status;
  final AppFailure? failure;
  final AuthResponseModel? auth;

  const AppleSignInState({
    this.status = AppleStatus.initial,
    this.failure,
    this.auth,
  });

  bool get isLoading => status == AppleStatus.loading;

  // failure بيتصفّر عن قصد
  AppleSignInState copyWith({
    AppleStatus? status,
    AppFailure? failure,
    AuthResponseModel? auth,
  }) => AppleSignInState(
    status: status ?? this.status,
    failure: failure,
    auth: auth ?? this.auth,
  );

  @override
  List<Object?> get props => [status, failure, auth];
}