import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cv_box/feature/user/data/models/basic_user_info_model.dart';
import 'package:dartz/dartz.dart';

abstract class UserFirebaseService {
  Future<Either<String, List<BasicUserInfoModel>>> getUsersByDepartment(
    String departmentId,
  );
  Future<Either<String, Map<String, dynamic>>> getUserDetailedInfo(
    String userId,
  );
}

class UserFirebaseServiceImpl extends UserFirebaseService {
  final _firestore = FirebaseFirestore.instance;

  @override
  Future<Either<String, List<BasicUserInfoModel>>> getUsersByDepartment(
    String departmentId,
  ) async {
    try {
      final snapshot = await _firestore
          .collection('user_new')
          .where('departmentIds', arrayContains: departmentId)
          .get();

      final experts = snapshot.docs
          .map((doc) => BasicUserInfoModel.fromMap(doc.data(), doc.id))
          .toList();

      return Right(experts);
    } catch (e) {
      return Left(e.toString());
    }
  }

  @override
  Future<Either<String, Map<String, dynamic>>> getUserDetailedInfo(
    String userId,
  ) async {
    try {
      final snapshot = await _firestore
          .collection('user_new')
          .doc(userId)
          .collection('profileDetails')
          .doc('test_details')
          .get();

      if (!snapshot.exists || snapshot.data() == null) {
        return const Left('Profile details not found for this user.');
      }

      return Right(snapshot.data()!);
    } catch (e) {
      return Left(e.toString());
    }
  }
}
