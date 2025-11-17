import 'package:cv_box/feature/home/data/home_firebase_service.dart';
import 'package:cv_box/feature/home/data/home_repo_imp.dart';
import 'package:cv_box/feature/home/domain/usecase/get_category_usecase.dart';
import 'package:cv_box/feature/home/domain/usecase/get_department_usecase.dart';
import 'package:cv_box/feature/home/domain/home_repo.dart';
import 'package:cv_box/feature/home/presentation/dep_cubit/department_cubit.dart';
import 'package:cv_box/feature/home/presentation/home_cubit/home_cubit.dart';
import 'package:get_it/get_it.dart';

void initHomeDependencies(GetIt sl) {
  // Services
  sl.registerLazySingleton<HomeFirebaseService>(
    () => HomeFirebaseServiceImpl(),
  );

  // Repositories
  sl.registerLazySingleton<HomeRepo>(
    () => HomeRepoImpl(sl<HomeFirebaseService>()),
  );

  // Use cases
  sl.registerLazySingleton<GetCategoryUseCase>(
    () => GetCategoryUseCase(sl<HomeRepo>()),
  );

  sl.registerLazySingleton<GetDepartmentsUseCase>(
    () => GetDepartmentsUseCase(sl<HomeRepo>()),
  );

  // home Cubit
  sl.registerFactory<HomeCubit>(
    () => HomeCubit(getCategoryUseCase: sl<GetCategoryUseCase>()),
  );

  // Department Cubit
  sl.registerFactory<DepartmentCubit>(
    () => DepartmentCubit(getDepartmentsUseCase: sl<GetDepartmentsUseCase>()),
  );
}
