import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'splash/splash_screen.dart';
import 'theme/colors.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle.dark);
  runApp(const FeelFreeApp());
}

class FeelFreeApp extends StatelessWidget {
  const FeelFreeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'FeelFree',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        scaffoldBackgroundColor: AppColors.base,
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.forest,
          surface: AppColors.base,
        ),
      ),
      home: const SplashScreen(),
    );
  }
}
