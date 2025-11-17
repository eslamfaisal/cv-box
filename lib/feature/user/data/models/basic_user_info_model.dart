// ملف: feature/user/data/models/basic_user_info_model.dart

/// يمثل البيانات "الخفيفة" (بطاقة الفهرس) للمستخدم.
class BasicUserInfoModel {
  final String userId; // (يأتي من doc.id)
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

  /// Factory constructor لتحويل المستند "الخفيف" (الـ doc) إلى موديل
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

  /// 💡 --- (التعديل 1: إصلاح CopyWith) ---
  /// (دالة copyWith "الصحيحة" - الـ ID لا يتغير)
  BasicUserInfoModel copyWith({
    String? name,
    String? jobTitle,
    String? profileImage,
    String? availabilityStatus,
    String? city,
    String? country,
    List<String>? departmentIds,
  }) {
    return BasicUserInfoModel(
      userId: userId, // (يبقى الـ ID كما هو)
      name: name ?? this.name,
      jobTitle: jobTitle ?? this.jobTitle,
      profileImage: profileImage ?? this.profileImage,
      availabilityStatus: availabilityStatus ?? this.availabilityStatus,
      city: city ?? this.city,
      country: country ?? this.country,
      departmentIds: departmentIds ?? this.departmentIds,
    );
  }

  /// 💡 --- (التعديل 2: إضافة toMap) ---
  /// (دالة لتحويل "الخفيف" إلى Map لحفظه في 'users')
  /// (هذه الدالة مطلوبة لـ ProfileFirebaseService)
  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'jobTitle': jobTitle,
      'profileImage': profileImage,
      'availabilityStatus': availabilityStatus,
      'city': city,
      'country': country,
      'departmentIds': departmentIds,
      // (لا نضع الـ userId أو email هنا لأنها ثابتة من Auth)
    };
  }
}
