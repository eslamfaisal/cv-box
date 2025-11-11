import 'package:cv_box/feature/auth/domain/repository/auth_repository.dart';
import 'package:dartz/dartz.dart';

class SendPasswordResetEmailUseCase {
  final AuthRepository _repository;
  SendPasswordResetEmailUseCase(this._repository);

  Future<Either> call({String? params}) async {
    return _repository.sendPasswordResetEmail(params!);
  }
}
