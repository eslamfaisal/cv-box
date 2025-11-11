import 'package:cv_box/feature/user/data/models/basic_user_info_model.dart';
import 'package:dartz/dartz.dart';

abstract class UserRepo {
  Future<Either<String, List<BasicUserInfoModel>>> getUsersByDepartment(
    String departmentId,
  );
  Future<Either<String, Map<String, dynamic>>> getUserDetailedInfo(
    String userId,
  );
}
