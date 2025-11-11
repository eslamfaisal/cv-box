part of 'home_cubit.dart';

sealed class HomeState extends Equatable {
  const HomeState();

  @override
  List<Object> get props => [];
}

final class HomeInitial extends HomeState {}

final class CategoryLoading extends HomeState {}

final class CategoryLoaded extends HomeState {
  final List<CategoryModel> categories;
  const CategoryLoaded(this.categories);
}

final class CategoryError extends HomeState {
  final String message;
  const CategoryError(this.message);
}
