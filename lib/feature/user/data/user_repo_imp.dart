import 'package:cv_box/feature/user/data/models/basic_user_info_model.dart';
import 'package:cv_box/feature/user/data/user_firebase_service.dart';
import 'package:cv_box/feature/user/domain/user_repo.dart';
import 'package:dartz/dartz.dart';

class UserRepoImp implements UserRepo {
  final UserFirebaseService _firebaseService;

  UserRepoImp(this._firebaseService);

  @override
  Future<Either<String, List<BasicUserInfoModel>>> getUsersByDepartment(
    String departmentId,
  ) async {
    return await _firebaseService.getUsersByDepartment(departmentId);
  }

  @override
  Future<Either<String, Map<String, dynamic>>> getUserDetailedInfo(
    String userId,
  ) async {
    return await _firebaseService.getUserDetailedInfo(userId);
  }
}
