part of 'google_sign_in_cubit.dart';

enum GoogleStatus { initial, loading, success, failure }

extension GoogleSignInStatusX on GoogleSignInState {
  bool get isLoading => status == GoogleStatus.loading;
  bool get isSuccess => status == GoogleStatus.success;
  bool get isFailure => status == GoogleStatus.failure;
}

class GoogleSignInState extends Equatable {
  final GoogleStatus status;
  final AppFailure? failure;
  final AuthResponseModel? auth;

  const GoogleSignInState({
    this.status = GoogleStatus.initial,
    this.failure,
    this.auth,
  });

  bool get isLoading => status == GoogleStatus.loading;

  // failure بيتصفّر عن قصد
  GoogleSignInState copyWith({
    GoogleStatus? status,
    AppFailure? failure,
    AuthResponseModel? auth,
  }) => GoogleSignInState(
    status: status ?? this.status,
    failure: failure,
    auth: auth ?? this.auth,
  );

  @override
  List<Object?> get props => [status, failure, auth];
}
