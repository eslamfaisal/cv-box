import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cv_box/feature/user/data/models/all_user_info_model.dart';
import 'package:cv_box/feature/user/data/models/basic_user_info_model.dart';
import 'package:dartz/dartz.dart';
import 'package:firebase_auth/firebase_auth.dart';

abstract class ProfileFirebaseService {
  Future<Either<String, AllUserInfoModel>> getMyProfile();
  Future<Either<String, void>> updateMyBasicInfo(BasicUserInfoModel basicInfo);
  Future<Either<String, void>> updateMyHeavyInfo(AllUserInfoModel heavyInfo);
}

class ProfileFirebaseServiceImpl extends ProfileFirebaseService {
  final _firestore = FirebaseFirestore.instance;
  final _auth = FirebaseAuth.instance;

  String get _currentUserId => _auth.currentUser!.uid;

  DocumentReference get _userLightDoc =>
      _firestore.collection('user_new').doc(_currentUserId);
  DocumentReference get _userHeavyDoc => _firestore
      .collection('user_new')
      .doc(_currentUserId)
      .collection('profileDetails')
      .doc('main_details');

  @override
  Future<Either<String, AllUserInfoModel>> getMyProfile() async {
    try {
      final lightDoc = await _userLightDoc.get();
      if (!lightDoc.exists || lightDoc.data() == null) {
        return const Left('Basic user data not found!');
      }
      final lightData = BasicUserInfoModel.fromMap(
        lightDoc.data() as Map<String, dynamic>,
        lightDoc.id,
      );

      final heavyDoc = await _userHeavyDoc.get();

      Map<String, dynamic> heavyData;

      if (!heavyDoc.exists || heavyDoc.data() == null) {
        heavyData = {
          'summary': '',
          'skills': [],
          'experienceHistory': [],
          'educationHistory': [],
          'phoneNumber': null,
          'email': '',
          'birthDate': null,
          'maritalStatus': null,
          'cvFileUrl': null,
          'cvFileName': null,
          'linkedInUrl': null,
        };
        await _userHeavyDoc.set(heavyData);
      } else {
        heavyData = heavyDoc.data() as Map<String, dynamic>;
      }

      final fullProfile = AllUserInfoModel.fromTwoReads(lightData, heavyData);
      return Right(fullProfile);
    } catch (e) {
      return Left(e.toString());
    }
  }

  @override
  Future<Either<String, void>> updateMyBasicInfo(
    BasicUserInfoModel basicInfo,
  ) async {
    try {
      // (استخدام 'toMap' من الموديل الخفيف)
      await _userLightDoc.update(basicInfo.toMap());
      return const Right(null);
    } catch (e) {
      return Left(e.toString());
    }
  }

  @override
  Future<Either<String, void>> updateMyHeavyInfo(
    AllUserInfoModel heavyInfo,
  ) async {
    try {
      // (استخدام 'toHeavyMap' من الموديل الثقيل)
      await _userHeavyDoc.update(heavyInfo.toHeavyMap());
      return const Right(null);
    } catch (e) {
      return Left(e.toString());
    }
  }
}
