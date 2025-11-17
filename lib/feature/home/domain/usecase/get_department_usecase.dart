import 'package:cv_box/feature/home/data/model/department_model.dart';
import 'package:cv_box/feature/home/domain/home_repo.dart';
import 'package:dartz/dartz.dart';

class GetDepartmentsUseCase {
  final HomeRepo _homeRepo;

  GetDepartmentsUseCase(this._homeRepo);

  Future<Either<String, List<DepartmentModel>>> call(String categoryId) async {
    return await _homeRepo.getDepartments(categoryId);
  }
}
