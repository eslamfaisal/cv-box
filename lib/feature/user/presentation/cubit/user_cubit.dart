import 'dart:developer';

import 'package:cv_box/feature/user/data/models/all_user_info_model.dart';
import 'package:cv_box/feature/user/data/models/basic_user_info_model.dart';
import 'package:cv_box/feature/user/domain/usecase/get_user_details_usecase.dart';
import 'package:cv_box/feature/user/domain/usecase/get_user_usecase.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';

part 'user_state.dart';

class UserCubit extends Cubit<UserState> {
  final GetUserDetailsUseCase _getUserDetailsUseCase;
  final GetUserUseCase _getUserUseCase;
  UserCubit({
    required GetUserDetailsUseCase getUserDetailsUseCase,
    required GetUserUseCase getUserUseCase,
  }) : _getUserDetailsUseCase = getUserDetailsUseCase,
       _getUserUseCase = getUserUseCase,
       super(UserInitial());

  Future<void> getUserList(String departmentId) async {
    emit(UserListLoading());
    final users = await _getUserUseCase(departmentId);

    return users.fold((failure) => emit(UserListError(failure)), (userList) {
      final allCities = userList
          .map((user) => user.city)
          .whereType<String>()
          .toSet()
          .toList();
      emit(
        UserListLoaded(
          allUsers: userList,
          filteredUsers: userList,
          currentSearchQuery: '',
          selectedCity: null,
          availableCities: allCities,
        ),
      );
    });
  }

  void searchQueryChanged(String query) {
    if (state is UserListLoaded) {
      final currentState = state as UserListLoaded;
      _applyFilters(query: query, city: currentState.selectedCity);
    }
  }

  void cityFilterChanged(String? city) {
    if (state is UserListLoaded) {
      final currentState = state as UserListLoaded;
      _applyFilters(query: currentState.currentSearchQuery, city: city);
    }
  }

  // 4. ⭐️ دالة الفلترة الرئيسية (خاصة) ⭐️
  // هذه الدالة تطبق *كلا* الفلترين (البحث والمدينة) معاً
  void _applyFilters({required String query, required String? city}) {
    final currentState = state as UserListLoaded;
    final allUsers = currentState.allUsers; // القائمة "الجنرال"

    List<BasicUserInfoModel> filteredList = allUsers;

    // --- الخطوة أ: تطبيق فلتر البحث النصي أولاً ---
    if (query.isNotEmpty) {
      final lowerCaseQuery = query.toLowerCase();
      filteredList = filteredList.where((user) {
        final nameMatches = user.name.toLowerCase().contains(lowerCaseQuery);
        return nameMatches;
      }).toList();
    }

    // --- الخطوة ب: تطبيق فلتر المدينة (على نتائج الخطوة أ) ---
    if (city != null) {
      filteredList = filteredList.where((user) {
        return user.city == city;
      }).toList();
    }

    // --- الخطوة ج: إصدار (emit) الحالة النهائية ---
    emit(
      currentState.copyWith(
        filteredUsers: filteredList, // القائمة النهائية المعروضة
        currentSearchQuery: query, // تحديث نص البحث
        selectedCity: city, // تحديث المدينة المختارة
        clearCityFilter: city == null, // (للـ copyWith)
      ),
    );
  }

  Future<void> getUserDetails(BasicUserInfoModel basicUserInfo) async {
    emit(UserDetailsLoading());

    final result = await _getUserDetailsUseCase(basicUserInfo.userId);

    result.fold((failure) => emit(UserDetailsError(failure)), (
      detailedUserInfo,
    ) {
      final fullModel = AllUserInfoModel.fromTwoReads(
        basicUserInfo,
        detailedUserInfo,
      );
      emit(UserDetailsLoaded(fullModel));
    });
  }
}
