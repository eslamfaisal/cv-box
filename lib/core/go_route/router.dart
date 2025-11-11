import 'package:cv_box/core/bottom_nav.dart';
import 'package:cv_box/core/go_route/app_routes.dart';
import 'package:cv_box/feature/auth/presentation/pages/forget_password_page.dart.dart';
import 'package:cv_box/feature/auth/presentation/pages/siginin_page.dart';
import 'package:cv_box/feature/auth/presentation/pages/signup_page.dart';
import 'package:cv_box/feature/home/presentation/department_page.dart';
import 'package:cv_box/feature/home/presentation/home.dart';
import 'package:cv_box/feature/profile/profile_page.dart';
import 'package:cv_box/feature/search/search_page.dart';
import 'package:cv_box/feature/favorites/favorite_page.dart';
import 'package:cv_box/feature/user/data/models/basic_user_info_model.dart';
import 'package:cv_box/feature/user/presentation/user_details_page.dart';
import 'package:cv_box/feature/user/presentation/user_list_page.dart';
import 'package:cv_box/main.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:cv_box/feature/splash/pages/splash.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>();
final _homeNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'home');
final _profileNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'profile');
final _favoritesNavigatorKey = GlobalKey<NavigatorState>(
  debugLabel: 'favorites',
);
final _searchNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'search');

final GoRouter router = GoRouter(
  initialLocation: AppRoutes.splash,
  navigatorKey: _rootNavigatorKey,
  routes: [
    GoRoute(
      path: AppRoutes.splash,
      builder: (context, state) => const SplashPage(),
    ),
    GoRoute(
      path: AppRoutes.signin,
      builder: (context, state) => const SigninPage(),
    ),
    GoRoute(
      path: AppRoutes.signup,
      builder: (context, state) => const SignupPage(),
    ),

    GoRoute(
      path: AppRoutes.forgetPassword,
      builder: (context, state) => const ForgetPasswordPage(),
    ),

    GoRoute(
      path: '${AppRoutes.userDetails}/:userId',
      name: AppRoutes.userDetails,
      builder: (context, state) {
        final userId = state.pathParameters['userId']!;
        final BasicUserInfoModel user = state.extra as BasicUserInfoModel;
        return UserDetailsPage(userId: userId, basic_info: user);
      },
    ),

    StatefulShellRoute.indexedStack(
      builder: (context, state, navigationShell) {
        return BottomNavBar(navigationShell: navigationShell);
      },
      branches: [
        StatefulShellBranch(
          navigatorKey: _homeNavigatorKey,
          routes: [
            GoRoute(
              path: AppRoutes.home,
              builder: (context, state) => const HomePage(),
              routes: [
                GoRoute(
                  path: '${AppRoutes.department}/:categoryId',
                  builder: (context, state) {
                    final categoryId = state.pathParameters['categoryId']!;
                    return DepartmentPage(categoryId: categoryId);
                  },
                  routes: [
                    GoRoute(
                      name: 'userList',
                      path:
                          '${AppRoutes.userList}/:departmentId/:departmentName',
                      builder: (context, state) {
                        final departmentName =
                            state.pathParameters['departmentName']!;
                        final departmentId =
                            state.pathParameters['departmentId']!;
                        return UserListPage(
                          departmentId: departmentId,
                          departmentName: departmentName,
                        );
                      },
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),

        StatefulShellBranch(
          navigatorKey: _searchNavigatorKey,
          routes: [
            GoRoute(
              path: AppRoutes.search,
              builder: (context, state) => const SearchPage(),
            ),
          ],
        ),

        StatefulShellBranch(
          navigatorKey: _favoritesNavigatorKey,
          routes: [
            GoRoute(
              path: AppRoutes.favorites,
              builder: (context, state) => const FavoritePage(),
            ),
          ],
        ),

        StatefulShellBranch(
          navigatorKey: _profileNavigatorKey,
          routes: [
            GoRoute(
              path: AppRoutes.profile,
              builder: (context, state) => const ProfilePage(),
            ),
          ],
        ),
      ],
    ),
  ],
);
