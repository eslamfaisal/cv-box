part of 'profile_cubit.dart';

// (تم تنظيف الحالة، وأصبحت أصغر)
class ProfileState extends Equatable {
  // 1. حالة البيانات
  final AllUserInfoModel? user;
  final bool isLoading;
  final String errorMessage;
  final double profileCompleteness; // (جديد: لنسبة الاكتمال)

  // 2. حالات الـ Modal (بقيت كما هي)
  final List<CategoryModel> allCategories;
  final List<DepartmentModel> modalDepartments;
  final bool isLoadingModalData;

  // 3. حالة الحفظ (بقيت كما هي)
  final bool isSaving;

  const ProfileState({
    this.user,
    this.isLoading = true,
    this.errorMessage = '',
    this.profileCompleteness = 0.0,
    this.allCategories = const [],
    this.modalDepartments = const [],
    this.isLoadingModalData = false,
    this.isSaving = false,
  });

  ProfileState copyWith({
    AllUserInfoModel? user,
    bool? isLoading,
    String? errorMessage,
    double? profileCompleteness,
    List<CategoryModel>? allCategories,
    List<DepartmentModel>? modalDepartments,
    bool? isLoadingModalData,
    bool? isSaving,
  }) {
    return ProfileState(
      user: user ?? this.user,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage ?? this.errorMessage,
      profileCompleteness: profileCompleteness ?? this.profileCompleteness,
      allCategories: allCategories ?? this.allCategories,
      modalDepartments: modalDepartments ?? this.modalDepartments,
      isLoadingModalData: isLoadingModalData ?? this.isLoadingModalData,
      isSaving: isSaving ?? this.isSaving,
    );
  }

  @override
  List<Object?> get props => [
    user,
    isLoading,
    errorMessage,
    profileCompleteness,
    allCategories,
    modalDepartments,
    isLoadingModalData,
    isSaving,
  ];
}
