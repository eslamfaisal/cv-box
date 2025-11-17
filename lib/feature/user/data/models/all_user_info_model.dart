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
  final String? linkedInUrl;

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
    this.linkedInUrl,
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
      linkedInUrl: detailedUserInfo['linkedInUrl'],
    );
  }

  AllUserInfoModel copyWith({
    BasicUserInfoModel? basicInfo,
    String? summary,
    String? phoneNumber,
    String? email,
    Timestamp? birthDate,
    String? maritalStatus,
    List<String>? skills,
    String? cvFileUrl,
    String? cvFileName,
    List<ExperienceModel>? experienceHistory,
    List<String>? educationHistory,
    String? linkedInUrl,
  }) {
    return AllUserInfoModel(
      basicInfo: basicInfo ?? this.basicInfo,
      summary: summary ?? this.summary,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      email: email ?? this.email,
      birthDate: birthDate ?? this.birthDate,
      maritalStatus: maritalStatus ?? this.maritalStatus,
      skills: skills ?? this.skills,
      cvFileUrl: cvFileUrl ?? this.cvFileUrl,
      cvFileName: cvFileName ?? this.cvFileName,
      experienceHistory: experienceHistory ?? this.experienceHistory,
      educationHistory: educationHistory ?? this.educationHistory,
      linkedInUrl: linkedInUrl ?? this.linkedInUrl,
    );
  }

  Map<String, dynamic> toHeavyMap() {
    return {
      'summary': summary,
      'phoneNumber': phoneNumber,
      'email': email,
      'birthDate': birthDate,
      'maritalStatus': maritalStatus,
      'skills': skills,
      'cvFileUrl': cvFileUrl,
      'cvFileName': cvFileName,
      'experienceHistory': experienceHistory.map((exp) => exp.toMap()).toList(),
      'educationHistory': educationHistory,
      'linkedInUrl': linkedInUrl,
    };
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

  //copyWith method
  ExperienceModel copyWith({
    String? jobTitle,
    String? companyName,
    String? description,
    Timestamp? startDate,
    Timestamp? endDate,
  }) {
    return ExperienceModel(
      jobTitle: jobTitle ?? this.jobTitle,
      companyName: companyName ?? this.companyName,
      description: description ?? this.description,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
    );
  }
}
