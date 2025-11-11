import 'package:cv_box/feature/home/data/category_model.dart';
import 'package:cv_box/feature/home/data/department_model.dart';
import 'package:dartz/dartz.dart';

abstract class HomeRepo {
  Future<Either<String, List<CategoryModel>>> getCategories();
  Future<Either<String, List<DepartmentModel>>> getDepartments(
    String categoryId,
  );
}
