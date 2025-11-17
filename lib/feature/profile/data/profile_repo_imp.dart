import 'package:cv_box/feature/profile/data/profile_firebase_service.dart';
import 'package:cv_box/feature/profile/domain/profile_repo.dart';
import 'package:cv_box/feature/user/data/models/all_user_info_model.dart';
import 'package:cv_box/feature/user/data/models/basic_user_info_model.dart';
import 'package:dartz/dartz.dart';

class ProfileRepoImpl extends ProfileRepo {
  final ProfileFirebaseService _service;
  ProfileRepoImpl(this._service);

  @override
  Future<Either<String, AllUserInfoModel>> getMyProfile() {
    return _service.getMyProfile();
  }

  @override
  Future<Either<String, void>> updateMyBasicInfo(BasicUserInfoModel basicInfo) {
    return _service.updateMyBasicInfo(basicInfo);
  }

  @override
  Future<Either<String, void>> updateMyHeavyInfo(AllUserInfoModel heavyInfo) {
    return _service.updateMyHeavyInfo(heavyInfo);
  }
}
