import 'package:dartz/dartz.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:konoz/core/error/app_failure.dart';
import 'package:konoz/core/networking/api_service.dart';
import 'package:konoz/core/networking/endpoints.dart';
import 'package:konoz/features/auth/data/model/user_model.dart';
import 'package:konoz/features/auth/data/repo/auth_repo.dart';
import 'package:konoz/features/home/data/repo/home_repo_implementation.dart';
import 'package:konoz/generated/locale_keys.g.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';

class AuthRepoImplmentation implements AuthRepo {
  final ApiService _apiService;

  AuthRepoImplmentation(this._apiService);

  String _msg(String message) =>
      message.isNotEmpty ? message : LocaleKeys.errors_errors_unexpected.tr();

  @override
  Future<Either<AppFailure, AuthResponseModel>> register({
    required String phone,
    required String name,
    required String password,
  }) async {
    try {
      final response = await _apiService.postData(
        endPoint: EndPoint.register,
        data: {'phone': phone, 'name': name, 'password': password},
      );

      final data = response.data as Map<String, dynamic>;

      if (data['succeeded'] != true) {
        return Left(
          RemoteServerFailure(_msg(data['message']?.toString() ?? '')),
        );
      }

      return Right(AuthResponseModel.fromJson(data));
    } catch (e) {
      return Left(toFailure(e));
    }
  }

  @override
  Future<Either<AppFailure, AuthResponseModel>> login({
    required String phone,
    required String password,
  }) async {
    try {
      final response = await _apiService.postData(
        endPoint: EndPoint.login,
        data: {'phone': phone, 'password': password},
      );

      final data = response.data as Map<String, dynamic>;

      if (data['succeeded'] != true) {
        return Left(
          RemoteServerFailure(_msg(data['message']?.toString() ?? '')),
        );
      }

      return Right(AuthResponseModel.fromJson(data));
    } catch (e) {
      return Left(toFailure(e));
    }
  }

  @override
  Future<Either<AppFailure, Unit>> updateName({required String name}) async {
    try {
      await _apiService.putData(endPoint: "", data: {'name': name});

      return const Right(unit);
    } catch (e) {
      return Left(toFailure(e));
    }
  }

  @override
  Future<Either<AppFailure, Unit>> signOut() async {
    try {
      await _apiService.postData(endPoint: EndPoint.logout);

      return const Right(unit);
    } catch (e) {
      return Left(toFailure(e));
    }
  }

  @override
  Future<Either<AppFailure, AuthResponseModel?>> signInWithApple() async {
    try {
      final credential = await SignInWithApple.getAppleIDCredential(
        scopes: [
          AppleIDAuthorizationScopes.email,
          AppleIDAuthorizationScopes.fullName,
        ],
      );

      final identityToken = credential.identityToken;
      if (identityToken == null || identityToken.isEmpty) {
        return Left(RemoteServerFailure(_msg('')));
      }

      // الاسم والإيميل بيجوا أول مرة بس، فبنبعتهم لو موجودين.
      final body = <String, dynamic>{
        'identity_token': identityToken,
        'authorization_code': credential.authorizationCode,
        if ((credential.givenName ?? '').isNotEmpty)
          'first_name': credential.givenName,
        if ((credential.familyName ?? '').isNotEmpty)
          'last_name': credential.familyName,
        if ((credential.email ?? '').isNotEmpty) 'email': credential.email,
      };

      final response = await _apiService.postData(
        endPoint: EndPoint.appleLogin,
        data: body,
      );
      final data = response.data as Map<String, dynamic>;

      if (data['succeeded'] != true) {
        return Left(
          RemoteServerFailure(_msg(data['message']?.toString() ?? '')),
        );
      }
      return Right(AuthResponseModel.fromJson(data));
    } on SignInWithAppleAuthorizationException catch (e) {
      if (e.code == AuthorizationErrorCode.canceled) return const Right(null);
      return Left(RemoteServerFailure(_msg(e.message)));
    } catch (e) {
      return Left(toFailure(e));
    }
  }

  @override
  Future<Either<AppFailure, AuthResponseModel?>> signInWithGoogle() async {
    try {
      // عشان يظهر اختيار الحساب كل مرة
      await GoogleSignIn.instance.signOut();

      final account = await GoogleSignIn.instance.authenticate();

      final idToken = account.authentication.idToken;
      if (idToken == null || idToken.isEmpty) {
        return Left(RemoteServerFailure(_msg('')));
      }

      final response = await _apiService.postData(
        endPoint: EndPoint.googleLogin,
        data: {'id_token': idToken},
      );
      final data = response.data as Map<String, dynamic>;

      if (data['succeeded'] != true) {
        return Left(
          RemoteServerFailure(_msg(data['message']?.toString() ?? '')),
        );
      }
      return Right(AuthResponseModel.fromJson(data));
    } on GoogleSignInException catch (e) {
      final desc = e.description ?? '';

      if (e.code == GoogleSignInExceptionCode.canceled && desc.isEmpty) {
        return const Right(null);
      }
      return Left(RemoteServerFailure(_msg(desc)));
    } catch (e) {
      return Left(toFailure(e));
    }
  }
}
