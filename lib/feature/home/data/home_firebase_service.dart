import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cv_box/feature/home/data/model/category_model.dart';
import 'package:cv_box/feature/home/data/model/department_model.dart';
import 'package:dartz/dartz.dart';

abstract class HomeFirebaseService {
  Future<Either<String, List<CategoryModel>>> getCategories();
  Future<Either<String, List<DepartmentModel>>> getDepartments(
    String categoryId,
  );
}

class HomeFirebaseServiceImpl extends HomeFirebaseService {
  @override
  Future<Either<String, List<CategoryModel>>> getCategories() async {
    try {
      QuerySnapshot snapshot = await FirebaseFirestore.instance
          .collection('categories_new')
          .get();

      List<CategoryModel> categories = snapshot.docs
          .map(
            (doc) => CategoryModel.fromMap(
              doc.data() as Map<String, dynamic>,
              doc.id,
            ),
          )
          .toList();

      return Right(categories);
    } catch (e) {
      return const Left('Error fetching categories');
    }
  }

  @override
  Future<Either<String, List<DepartmentModel>>> getDepartments(
    String categoryId,
  ) async {
    try {
      final snapshot = await FirebaseFirestore.instance
          .collection('departments_new')
          .where('categoryId', isEqualTo: categoryId)
          .get();

      final departments = snapshot.docs
          .map((doc) => DepartmentModel.fromMap(doc.data(), doc.id))
          .toList();

      return Right(departments);
    } catch (e) {
      return Left('Failed to fetch departments: $e');
    }
  }
}
