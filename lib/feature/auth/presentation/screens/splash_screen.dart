import 'package:aqua_nexis/feature/auth/presentation/screens/sign_in_screen.dart';
import 'package:aqua_nexis/feature/auth/presentation/widgets/logo_animation.dart';
import 'package:flutter/material.dart';
import 'package:aqua_nexis/core/service/alert_notification/notification_services.dart';
import 'package:aqua_nexis/core/storage/auth_storage.dart';
import 'package:lottie/lottie.dart';
import '../../../../app/app_colors.dart';
import '../../../../app/asset_paths.dart';
import '../../../home/presentation/screens/home_screen.dart';
import '../../../shared/widgets/customed_progress_indecator.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});
  static const String routeName = '/splash';
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 4600), () async {
      if (!mounted) return;

      final hasUserData = AuthStorage.hasUserData;
      if (hasUserData) {
        await NotificationService().initialize();
      }

      if (!mounted) return;
      final destination = hasUserData
          ? HomeScreen.routeName
          : SignInScreen.routeName;
      Navigator.pushNamedAndRemoveUntil(context, destination, (route) => false);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage(AssetPaths.splashImage),
            fit: BoxFit.cover,
            colorFilter: ColorFilter.mode(
              AppColors.backgroundColorDark,
              BlendMode.darken,
            ),
          ),
        ),
        child: Center(
          child: Padding(
            padding: const .all(12.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              // spacing: 200,
              children: [
                Spacer(),
                Lottie.asset(AssetPaths.logo, width: 80, height: 80),
                LogoAnimation(width: MediaQuery.of(context).size.width * .75),
                Spacer(),
                CustomedProgressIndecator(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
