import 'package:cv_box/feature/auth/data/data_source/auth_firebase_service.dart';
import 'package:cv_box/feature/auth/data/repository/auth_repository_imp.dart';
import 'package:cv_box/feature/auth/domain/repository/auth_repository.dart';
import 'package:get_it/get_it.dart';
import 'package:cv_box/feature/auth/domain/usecases/is_logged_in.dart';
import 'package:cv_box/feature/auth/domain/usecases/send_password_reset_email.dart';
import 'package:cv_box/feature/auth/domain/usecases/siginup.dart';
import 'package:cv_box/feature/auth/domain/usecases/sign_out_usecase.dart';
import 'package:cv_box/feature/auth/domain/usecases/signin.dart';
import 'package:cv_box/feature/auth/presentation/cubit/auth_cubit.dart';

void initAuthDependencies(GetIt sl) {
  // Services
  sl.registerLazySingleton<AuthFirebaseService>(
    () => AuthFirebaseServiceImpl(),
  );

  // Repositories
  sl.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(sl<AuthFirebaseService>()),
  );

  // Use cases
  sl.registerLazySingleton<SignupUseCase>(
    () => SignupUseCase(sl<AuthRepository>()),
  );
  sl.registerLazySingleton<SigninUseCase>(
    () => SigninUseCase(sl<AuthRepository>()),
  );
  sl.registerLazySingleton<SendPasswordResetEmailUseCase>(
    () => SendPasswordResetEmailUseCase(sl<AuthRepository>()),
  );
  sl.registerLazySingleton<IsLoggedInUseCase>(
    () => IsLoggedInUseCase(sl<AuthRepository>()),
  );
  sl.registerLazySingleton<SignOutUseCase>(
    () => SignOutUseCase(sl<AuthRepository>()),
  );

  // Cubit (Factory)
  sl.registerFactory<AuthCubit>(
    () => AuthCubit(
      signinUseCase: sl<SigninUseCase>(),
      signupUseCase: sl<SignupUseCase>(),
      sendPasswordResetEmailUseCase: sl<SendPasswordResetEmailUseCase>(),
      signOutUseCase: sl<SignOutUseCase>(),
    ),
  );
}
