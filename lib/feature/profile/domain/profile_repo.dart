import 'package:cv_box/feature/user/data/models/all_user_info_model.dart';
import 'package:cv_box/feature/user/data/models/basic_user_info_model.dart';
import 'package:dartz/dartz.dart';

abstract class ProfileRepo {
  Future<Either<String, AllUserInfoModel>> getMyProfile();
  Future<Either<String, void>> updateMyBasicInfo(BasicUserInfoModel basicInfo);
  Future<Either<String, void>> updateMyHeavyInfo(AllUserInfoModel heavyInfo);
}
