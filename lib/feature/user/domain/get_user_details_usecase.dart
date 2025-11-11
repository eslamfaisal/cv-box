import 'package:cv_box/feature/user/domain/user_repo.dart';
import 'package:dartz/dartz.dart';

class GetUserDetailsUseCase {
  final UserRepo userRepository;

  GetUserDetailsUseCase(this.userRepository);

  Future<Either<String, Map<String, dynamic>>> call(String userId) {
    return userRepository.getUserDetailedInfo(userId);
  }
}
