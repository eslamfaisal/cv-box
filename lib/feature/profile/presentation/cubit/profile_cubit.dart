import 'package:cv_box/feature/home/data/model/category_model.dart';
import 'package:cv_box/feature/home/data/model/department_model.dart';
import 'package:cv_box/feature/home/domain/usecase/get_category_usecase.dart';
import 'package:cv_box/feature/home/domain/usecase/get_department_usecase.dart';
import 'package:cv_box/feature/profile/domain/profile_usecase.dart';
import 'package:cv_box/feature/user/data/models/all_user_info_model.dart';
import 'package:cv_box/feature/user/data/models/basic_user_info_model.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';

part 'profile_state.dart';

class ProfileCubit extends Cubit<ProfileState> {
  final GetMyProfileUseCase _getMyProfileUseCase;
  final UpdateMyBasicInfoUseCase _updateMyBasicInfoUseCase;
  final UpdateMyHeavyInfoUseCase _updateMyHeavyInfoUseCase;
  final GetDepartmentsUseCase _getDepartmentsUseCase;
  final GetCategoryUseCase _getCategoriesUseCase;

  ProfileCubit({
    required GetMyProfileUseCase getMyProfileUseCase,
    required UpdateMyBasicInfoUseCase updateMyBasicInfoUseCase,
    required UpdateMyHeavyInfoUseCase updateMyHeavyInfoUseCase,
    required GetDepartmentsUseCase getDepartmentsUseCase,
    required GetCategoryUseCase getCategoriesUseCase,
  }) : _getMyProfileUseCase = getMyProfileUseCase,
       _updateMyBasicInfoUseCase = updateMyBasicInfoUseCase,
       _updateMyHeavyInfoUseCase = updateMyHeavyInfoUseCase,
       _getDepartmentsUseCase = getDepartmentsUseCase,
       _getCategoriesUseCase = getCategoriesUseCase,
       super(const ProfileState());

  // (دالة "جديدة" لحساب نسبة اكتمال الملف)
  double _calculateCompleteness(AllUserInfoModel user) {
    double progress = 0;
    const double totalPoints = 8.0; // (8 حقول أساسية نتحقق منها)

    if (user.basicInfo.jobTitle?.isNotEmpty ?? false) progress += 1;
    if (user.basicInfo.city?.isNotEmpty ?? false) progress += 1;
    if (user.phoneNumber?.isNotEmpty ?? false) progress += 1;
    if (user.email?.isNotEmpty ?? false) progress += 1;
    if (user.linkedInUrl?.isNotEmpty ?? false) progress += 1; // (أضفنا لينكدان)
    if (user.summary?.isNotEmpty ?? false) progress += 1;
    if (user.skills.isNotEmpty) progress += 1;
    if (user.experienceHistory.isNotEmpty) progress += 1;
    // (يمكن إضافة التعليم أيضاً إذا أردت)

    return progress / totalPoints;
  }

  // --- 1. جلب البيانات ---
  Future<void> loadMyProfile() async {
    emit(state.copyWith(isLoading: true));
    final result = await _getMyProfileUseCase();

    result.fold(
      (failure) =>
          emit(state.copyWith(isLoading: false, errorMessage: failure)),
      (profileData) {
        // (نحسب النسبة عند التحميل)
        final completeness = _calculateCompleteness(profileData);
        emit(
          state.copyWith(
            isLoading: false,
            user: profileData,
            profileCompleteness: completeness,
          ),
        );
      },
    );
  }

  // --- 2. دوال "تبديل" الـ UI (تم حذفها) ---
  // (تم نقل هذه المسؤولية إلى الـ Widgets نفسها)

  // --- 3. دوال "الحفظ" (الكاملة) ---

  Future<void> _saveHeavyChanges(AllUserInfoModel newFullModel) async {
    emit(state.copyWith(isSaving: true));
    final result = await _updateMyHeavyInfoUseCase(newFullModel);

    result.fold(
      (failure) => emit(state.copyWith(isSaving: false, errorMessage: failure)),
      (_) {
        // (نعيد حساب النسبة بعد الحفظ)
        final newCompleteness = _calculateCompleteness(newFullModel);
        emit(
          state.copyWith(
            isSaving: false,
            user: newFullModel,
            profileCompleteness: newCompleteness,
          ),
        );
      },
    );
  }

  Future<void> _saveLightChanges(BasicUserInfoModel newBasicInfo) async {
    emit(state.copyWith(isSaving: true));
    final result = await _updateMyBasicInfoUseCase(newBasicInfo);

    result.fold(
      (failure) => emit(state.copyWith(isSaving: false, errorMessage: failure)),
      (_) {
        final newFullUser = state.user!.copyWith(basicInfo: newBasicInfo);
        // (نعيد حساب النسبة بعد الحفظ)
        final newCompleteness = _calculateCompleteness(newFullUser);
        emit(
          state.copyWith(
            isSaving: false,
            user: newFullUser,
            profileCompleteness: newCompleteness,
          ),
        );
      },
    );
  }

  // (حفظ البيانات الخفيفة)
  void saveHeader(String name, String jobTitle, String city, String country) {
    if (state.user == null) return;
    final newBasicInfo = state.user!.basicInfo.copyWith(
      name: name,
      jobTitle: jobTitle,
      city: city,
      country: country,
    );
    _saveLightChanges(newBasicInfo);
  }

  // (حفظ الأقسام - خفيف)
  void saveDepartments(List<String> departmentIds) {
    if (state.user == null) return;
    final newBasicInfo = state.user!.basicInfo.copyWith(
      departmentIds: departmentIds,
    );
    _saveLightChanges(newBasicInfo);
  }

  // (حفظ البيانات الثقيلة)
  // (تم تعديلها لتستقبل لينكدان)
  void saveContact(String phone, String email, String linkedIn) {
    if (state.user == null) return;
    final newModel = state.user!.copyWith(
      phoneNumber: phone,
      email: email,
      linkedInUrl: linkedIn, // (تمت الإضافة)
    );
    _saveHeavyChanges(newModel);
  }

  void saveSummary(String summary) {
    if (state.user == null) return;
    final newModel = state.user!.copyWith(summary: summary);
    _saveHeavyChanges(newModel);
  }

  // (تم تعديلها لتستقبل قائمة)
  void saveSkills(List<String> skillsList) {
    if (state.user == null) return;
    final newModel = state.user!.copyWith(skills: skillsList);
    _saveHeavyChanges(newModel);
  }

  // (باقي دوال الحفظ تبقى كما هي)
  void saveNewExperience(ExperienceModel newExp) {
    if (state.user == null) return;
    final newHistory = [newExp, ...state.user!.experienceHistory];
    final newModel = state.user!.copyWith(experienceHistory: newHistory);
    _saveHeavyChanges(newModel);
  }

  void updateExperience(ExperienceModel oldExp, ExperienceModel newExp) {
    if (state.user == null) return;
    final currentHistory = state.user!.experienceHistory;
    // (ملاحظة: هذا الكود يفترض أن ExperienceModel يدعم Equatable أو له ID فريد)
    final index = currentHistory.indexOf(oldExp);
    if (index == -1) return;

    final newHistory = List<ExperienceModel>.from(currentHistory);
    newHistory[index] = newExp;

    final newModel = state.user!.copyWith(experienceHistory: newHistory);
    _saveHeavyChanges(newModel);
  }

  void deleteExperience(ExperienceModel exp) {
    if (state.user == null) return;
    final currentHistory = state.user!.experienceHistory;
    final newHistory = List<ExperienceModel>.from(currentHistory)..remove(exp);
    final newModel = state.user!.copyWith(experienceHistory: newHistory);
    _saveHeavyChanges(newModel);
  }

  void saveNewEducation(String degree, String schoolName) {
    if (state.user == null) return;
    final newEduString = schoolName.isEmpty ? degree : '$degree at $schoolName';
    final newHistory = [newEduString, ...state.user!.educationHistory];
    final newModel = state.user!.copyWith(educationHistory: newHistory);
    _saveHeavyChanges(newModel);
  }

  void updateEducation(String oldEdu, String newEduString) {
    if (state.user == null) return;
    final currentHistory = state.user!.educationHistory;
    final index = currentHistory.indexOf(oldEdu);
    if (index == -1) return;

    final newHistory = List<String>.from(currentHistory);
    newHistory[index] = newEduString;

    final newModel = state.user!.copyWith(educationHistory: newHistory);
    _saveHeavyChanges(newModel);
  }

  void deleteEducation(String edu) {
    if (state.user == null) return;
    final currentHistory = state.user!.educationHistory;
    final newHistory = List<String>.from(currentHistory)..remove(edu);
    final newModel = state.user!.copyWith(educationHistory: newHistory);
    _saveHeavyChanges(newModel);
  }

  void saveCvFile(String url, String fileName) {
    if (state.user == null) return;
    final newModel = state.user!.copyWith(cvFileUrl: url, cvFileName: fileName);
    _saveHeavyChanges(newModel);
  }

  void deleteCvFile() {
    if (state.user == null) return;
    final newModel = state.user!.copyWith(cvFileUrl: null, cvFileName: null);
    _saveHeavyChanges(newModel);
  }

  // --- (الدوال "الجديدة" الخاصة بالـ Modal) ---
  // (تبقى كما هي)
  Future<void> fetchAllCategories() async {
    if (state.allCategories.isNotEmpty) return;
    emit(state.copyWith(isLoadingModalData: true));
    final result = await _getCategoriesUseCase();

    result.fold(
      (failure) => emit(
        state.copyWith(isLoadingModalData: false, errorMessage: failure),
      ),
      (categories) => emit(
        state.copyWith(isLoadingModalData: false, allCategories: categories),
      ),
    );
  }

  Future<void> fetchDepartmentsForCategory(String categoryId) async {
    emit(state.copyWith(isLoadingModalData: true, modalDepartments: []));
    final result = await _getDepartmentsUseCase(categoryId);

    result.fold(
      (failure) => emit(
        state.copyWith(isLoadingModalData: false, errorMessage: failure),
      ),
      (departments) => emit(
        state.copyWith(
          isLoadingModalData: false,
          modalDepartments: departments,
        ),
      ),
    );
  }
}
