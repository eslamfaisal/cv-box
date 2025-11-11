part of 'user_cubit.dart';

sealed class UserState extends Equatable {
  const UserState();

  @override
  List<Object?> get props => []; // ⭐️ تم التعديل إلى List<Object?>
}

final class UserInitial extends UserState {}

final class UserListLoading extends UserState {}

final class UserListLoaded extends UserState {
  final List<BasicUserInfoModel> allUsers;
  final List<BasicUserInfoModel> filteredUsers;
  final List<String> availableCities;
  final String currentSearchQuery;
  final String? selectedCity;

  const UserListLoaded({
    required this.allUsers,
    required this.filteredUsers,
    required this.availableCities,
    this.currentSearchQuery = '',
    this.selectedCity,
  });

  // ⭐️⭐️ [تم التعديل] إلغاء التعليق وتصحيح النوع ⭐️⭐️
  @override
  List<Object?> get props => [
    allUsers,
    filteredUsers,
    availableCities,
    currentSearchQuery,
    selectedCity,
  ];

  UserListLoaded copyWith({
    List<BasicUserInfoModel>? allUsers,
    List<BasicUserInfoModel>? filteredUsers,
    List<String>? availableCities,
    String? currentSearchQuery,
    String? selectedCity,
    bool clearCityFilter = false,
  }) {
    return UserListLoaded(
      allUsers: allUsers ?? this.allUsers,
      filteredUsers: filteredUsers ?? this.filteredUsers,
      availableCities: availableCities ?? this.availableCities,
      currentSearchQuery: currentSearchQuery ?? this.currentSearchQuery,
      selectedCity: clearCityFilter
          ? null
          : (selectedCity ?? this.selectedCity),
    );
  }
}

final class UserListError extends UserState {
  final String message;
  const UserListError(this.message);
  @override
  List<Object> get props => [message];
}

//second part user details
final class UserDetailsLoading extends UserState {}

final class UserDetailsLoaded extends UserState {
  final AllUserInfoModel user;
  const UserDetailsLoaded(this.user);
  @override
  List<Object> get props => [user];
}

final class UserDetailsError extends UserState {
  final String message;
  const UserDetailsError(this.message);
  @override
  List<Object> get props => [message];
}
