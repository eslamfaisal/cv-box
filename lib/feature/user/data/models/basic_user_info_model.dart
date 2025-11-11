class BasicUserInfoModel {
  final String userId;
  final String name;
  final String? jobTitle;
  final String? profileImage;
  final String? availabilityStatus;
  final String? city;
  final String? country;
  final List<String> departmentIds;

  BasicUserInfoModel({
    required this.userId,
    required this.name,
    this.jobTitle,
    this.profileImage,
    this.availabilityStatus,
    this.city,
    this.country,
    this.departmentIds = const [],
  });

  factory BasicUserInfoModel.fromMap(Map<String, dynamic> map, String docId) {
    return BasicUserInfoModel(
      userId: docId,
      name: map['name'] ?? 'No Name',
      jobTitle: map['jobTitle'],
      profileImage: map['profileImage'],
      availabilityStatus: map['availabilityStatus'] ?? 'Not Available',
      city: map['city'],
      country: map['country'],
      departmentIds: List<String>.from(map['departmentIds'] ?? []),
    );
  }
}
