// ملف: feature/user/data/models/all_user_info_model.dart

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cv_box/feature/user/data/models/basic_user_info_model.dart';

class AllUserInfoModel {
  final BasicUserInfoModel basicInfo;

  final String? summary;
  final String? phoneNumber;
  final String? email;
  final Timestamp? birthDate;
  final String? maritalStatus;
  final List<String> skills;
  final String? cvFileUrl;
  final String? cvFileName;

  final List<ExperienceModel> experienceHistory;
  final List<String> educationHistory;

  AllUserInfoModel({
    required this.basicInfo,
    this.summary,
    this.phoneNumber,
    this.email,
    this.birthDate,
    this.maritalStatus,
    this.skills = const [],
    this.cvFileUrl,
    this.cvFileName,
    this.experienceHistory = const [],
    this.educationHistory = const [],
  });

  factory AllUserInfoModel.fromTwoReads(
    BasicUserInfoModel basicUserInfo,
    Map<String, dynamic> detailedUserInfo,
  ) {
    final List<ExperienceModel> experiences =
        (detailedUserInfo['experienceHistory'] as List? ?? [])
            .map(
              (expMap) =>
                  ExperienceModel.fromMap(expMap as Map<String, dynamic>),
            )
            .toList();

    return AllUserInfoModel(
      basicInfo: basicUserInfo,
      summary: detailedUserInfo['summary'],
      phoneNumber: detailedUserInfo['phoneNumber'],
      email: detailedUserInfo['email'],
      birthDate: detailedUserInfo['birthDate'] as Timestamp?,
      maritalStatus: detailedUserInfo['maritalStatus'],
      skills: List<String>.from(detailedUserInfo['skills'] ?? []),
      cvFileUrl: detailedUserInfo['cvFileUrl'],
      cvFileName: detailedUserInfo['cvFileName'],
      experienceHistory: experiences,
      educationHistory: List<String>.from(
        detailedUserInfo['educationHistory'] ?? [],
      ),
    );
  }
}

class ExperienceModel {
  final String jobTitle;
  final String companyName;
  final String? description;
  final Timestamp startDate;
  final Timestamp? endDate;

  ExperienceModel({
    required this.jobTitle,
    required this.companyName,
    this.description,
    required this.startDate,
    this.endDate,
  });

  factory ExperienceModel.fromMap(Map<String, dynamic> map) {
    return ExperienceModel(
      jobTitle: map['jobTitle'] ?? '',
      companyName: map['companyName'] ?? '',
      description: map['description'],
      startDate: map['startDate'] as Timestamp,
      endDate: map['endDate'] as Timestamp?,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'jobTitle': jobTitle,
      'companyName': companyName,
      'description': description,
      'startDate': startDate,
      'endDate': endDate,
    };
  }
}
