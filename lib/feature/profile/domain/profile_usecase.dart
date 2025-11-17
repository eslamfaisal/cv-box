import 'package:cv_box/feature/profile/domain/profile_repo.dart';
import 'package:cv_box/feature/user/data/models/all_user_info_model.dart';
import 'package:cv_box/feature/user/data/models/basic_user_info_model.dart';
import 'package:dartz/dartz.dart';

class GetMyProfileUseCase {
  final ProfileRepo _repo;
  GetMyProfileUseCase(this._repo);
  Future<Either<String, AllUserInfoModel>> call() => _repo.getMyProfile();
}

class UpdateMyBasicInfoUseCase {
  final ProfileRepo _repo;
  UpdateMyBasicInfoUseCase(this._repo);
  Future<Either<String, void>> call(BasicUserInfoModel info) =>
      _repo.updateMyBasicInfo(info);
}

class UpdateMyHeavyInfoUseCase {
  final ProfileRepo _repo;
  UpdateMyHeavyInfoUseCase(this._repo);
  Future<Either<String, void>> call(AllUserInfoModel info) =>
      _repo.updateMyHeavyInfo(info);
}
