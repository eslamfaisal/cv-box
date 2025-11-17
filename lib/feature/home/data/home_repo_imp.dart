import 'package:cv_box/feature/home/data/model/category_model.dart';
import 'package:cv_box/feature/home/data/model/department_model.dart';
import 'package:cv_box/feature/home/data/home_firebase_service.dart';
import 'package:cv_box/feature/home/domain/home_repo.dart';
import 'package:dartz/dartz.dart';

class HomeRepoImpl extends HomeRepo {
  final HomeFirebaseService _homeFirebaseService;

  HomeRepoImpl(this._homeFirebaseService);

  @override
  Future<Either<String, List<CategoryModel>>> getCategories() {
    return _homeFirebaseService.getCategories();
  }

  @override
  Future<Either<String, List<DepartmentModel>>> getDepartments(
    String categoryId,
  ) {
    return _homeFirebaseService.getDepartments(categoryId);
  }
}
