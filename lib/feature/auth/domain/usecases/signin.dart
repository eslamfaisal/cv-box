import 'package:cv_box/feature/auth/data/models/user_signin_req.dart';
import 'package:cv_box/feature/auth/domain/repository/auth_repository.dart';
import 'package:dartz/dartz.dart';

class SigninUseCase {
  final AuthRepository _repository;

  SigninUseCase(this._repository);

  Future<Either> call({UserSigninReq? params}) async {
    return _repository.signin(params!);
  }
}
