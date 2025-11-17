import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cv_box/feature/home/data/model/department_model.dart';
import 'package:cv_box/feature/home/domain/usecase/get_department_usecase.dart';
import 'package:equatable/equatable.dart';

part 'department_state.dart';

class DepartmentCubit extends Cubit<DepartmentState> {
  final GetDepartmentsUseCase _getDepartmentsUseCase;

  DepartmentCubit({required GetDepartmentsUseCase getDepartmentsUseCase})
    : _getDepartmentsUseCase = getDepartmentsUseCase,
      super(DepartmentInitial());

  Future<void> getDepartments(String categoryId) async {
    emit(DepartmentLoading());
    final result = await _getDepartmentsUseCase(categoryId);
    result.fold((error) => emit(DepartmentError(error)), (departments) {
      departments = departments
          .where((dept) => dept.categoryId == categoryId)
          .toList();
      emit(DepartmentLoaded(departments));
    });
  }
}
