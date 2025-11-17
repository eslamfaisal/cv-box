import 'package:cv_box/feature/home/domain/usecase/get_category_usecase.dart';
import 'package:cv_box/feature/home/domain/usecase/get_department_usecase.dart';
import 'package:cv_box/feature/profile/data/profile_firebase_service.dart';
import 'package:cv_box/feature/profile/data/profile_repo_imp.dart';
import 'package:cv_box/feature/profile/domain/profile_repo.dart';
import 'package:cv_box/feature/profile/domain/profile_usecase.dart';
import 'package:cv_box/feature/profile/presentation/cubit/profile_cubit.dart';
import 'package:get_it/get_it.dart';

void initProfileDependencies(GetIt sl) {
  // Service
  sl.registerLazySingleton<ProfileFirebaseService>(
    () => ProfileFirebaseServiceImpl(),
  );

  // Repo
  sl.registerLazySingleton<ProfileRepo>(() => ProfileRepoImpl(sl()));

  // UseCases
  sl.registerLazySingleton(() => GetMyProfileUseCase(sl()));
  sl.registerLazySingleton(() => UpdateMyBasicInfoUseCase(sl()));
  sl.registerLazySingleton(() => UpdateMyHeavyInfoUseCase(sl()));

  // Cubit
  sl.registerFactory(
    () => ProfileCubit(
      getMyProfileUseCase: sl(),
      updateMyBasicInfoUseCase: sl(),
      updateMyHeavyInfoUseCase: sl(),
      getDepartmentsUseCase: sl<GetDepartmentsUseCase>(),
      getCategoriesUseCase: sl<GetCategoryUseCase>(),
    ),
  );
}
