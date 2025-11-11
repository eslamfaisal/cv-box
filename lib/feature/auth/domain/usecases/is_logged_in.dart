import 'package:cv_box/feature/auth/domain/repository/auth_repository.dart';

class IsLoggedInUseCase {
  final AuthRepository _repository;
  IsLoggedInUseCase(this._repository);
  Future<bool> call() async {
    return await _repository.isLoggedIn();
  }
}
