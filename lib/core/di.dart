import 'package:cv_box/feature/auth/auth_di.dart';
import 'package:cv_box/feature/home/home_di.dart';
import 'package:cv_box/feature/profile/profile_di.dart';
import 'package:cv_box/feature/user/user_di.dart';
import 'package:get_it/get_it.dart';

final sl = GetIt.instance;

Future<void> initializeDependencies() async {
  initAuthDependencies(sl);
  initHomeDependencies(sl);
  initUserDependencies(sl);
  initProfileDependencies(sl);
}
