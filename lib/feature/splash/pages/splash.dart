import 'package:cv_box/core/constants/app_colors.dart';
import 'package:cv_box/core/go_route/app_routes.dart';
import 'package:cv_box/feature/splash/cubit/splash_cubit.dart';
import 'package:cv_box/feature/splash/cubit/splash_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class SplashPage extends StatelessWidget {
  const SplashPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocListener<SplashCubit, SplashState>(
      listener: (context, state) {
        if (state is UnAuthenticated) {
          context.go(AppRoutes.signin);
        }
        if (state is Authenticated) {
          context.go(AppRoutes.home);
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.primary,
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              //     Image(image: const AssetImage('assets/images/app_logo_12.png')),
              const SizedBox(height: 32),

              const CircularProgressIndicator(color: Colors.white),
            ],
          ),
        ),
      ),
    );
  }
}
