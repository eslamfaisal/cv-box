import 'package:cv_box/feature/auth/domain/repository/auth_repository.dart';
import 'package:dartz/dartz.dart';

class SignOutUseCase {
  final AuthRepository _repository;
  SignOutUseCase(this._repository);
  Future<Either> call() async {
    return await _repository.signOut();
  }
}
