import 'package:cv_box/feature/user/data/models/basic_user_info_model.dart';
import 'package:cv_box/feature/user/domain/user_repo.dart';
import 'package:dartz/dartz.dart';

class GetUserUseCase {
  final UserRepo _userRepo;

  GetUserUseCase(this._userRepo);

  Future<Either<String, List<BasicUserInfoModel>>> call(
    String departmentId,
  ) async {
    return await _userRepo.getUsersByDepartment(departmentId);
  }
}
