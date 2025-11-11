part of 'department_cubit.dart';

sealed class DepartmentState extends Equatable {
  const DepartmentState();

  @override
  List<Object> get props => [];
}

final class DepartmentInitial extends DepartmentState {}

final class DepartmentLoading extends DepartmentState {}

final class DepartmentLoaded extends DepartmentState {
  final List<DepartmentModel> departments;

  const DepartmentLoaded(this.departments);

  @override
  List<Object> get props => [departments];
}

final class DepartmentError extends DepartmentState {
  final String message;

  const DepartmentError(this.message);

  @override
  List<Object> get props => [message];
}
