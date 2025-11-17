import 'package:cv_box/feature/home/data/model/category_model.dart';
import 'package:cv_box/feature/home/domain/home_repo.dart';
import 'package:dartz/dartz.dart';

class GetCategoryUseCase {
  final HomeRepo _homeRepo;

  GetCategoryUseCase(this._homeRepo);

  Future<Either<String, List<CategoryModel>>> call() async {
    return await _homeRepo.getCategories();
  }
}
