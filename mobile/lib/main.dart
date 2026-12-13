import 'package:country_picker/country_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter/services.dart';

import 'auth/auth_outcome.dart';
import 'auth/session.dart';
import 'splash/splash_screen.dart';
import 'theme/colors.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle.dark);
  runApp(FeelFreeApp(signedInAs: await Session.load()));
}

class FeelFreeApp extends StatelessWidget {
  const FeelFreeApp({super.key, this.signedInAs});

  /// Null for a logged-out user.
  final AuthOutcome? signedInAs;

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
      localizationsDelegates: const [
        CountryLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [Locale('en')],
      home: SplashScreen(signedInAs: signedInAs),
    );
  }
}
