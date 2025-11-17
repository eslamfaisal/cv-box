import 'package:get_it/get_it.dart';

import 'package:cv_box/feature/user/data/user_firebase_service.dart';
import 'package:cv_box/feature/user/data/user_repo_imp.dart';
import 'package:cv_box/feature/user/domain/usecase/get_user_details_usecase.dart';
import 'package:cv_box/feature/user/domain/usecase/get_user_usecase.dart';
import 'package:cv_box/feature/user/domain/user_repo.dart';
import 'package:cv_box/feature/user/presentation/cubit/user_cubit.dart';

void initUserDependencies(GetIt sl) {
  // Services
  sl.registerLazySingleton<UserFirebaseService>(
    () => UserFirebaseServiceImpl(),
  );

  // Repositories
  sl.registerLazySingleton<UserRepo>(
    () => UserRepoImp(sl<UserFirebaseService>()),
  );

  // Use cases
  sl.registerLazySingleton<GetUserDetailsUseCase>(
    () => GetUserDetailsUseCase(sl<UserRepo>()),
  );
  sl.registerLazySingleton<GetUserUseCase>(
    () => GetUserUseCase(sl<UserRepo>()),
  );

  // Cubit (Factory)
  sl.registerFactory<UserCubit>(
    () => UserCubit(
      getUserDetailsUseCase: sl<GetUserDetailsUseCase>(),
      getUserUseCase: sl<GetUserUseCase>(),
    ),
  );
}
