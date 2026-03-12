import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'Constants.dart';
import 'screens/homescreen/homescreen.dart';
import 'screens/intro/city_intro_screen.dart';
import 'screens/startup/startup_error_screen.dart';
import 'startup/app_bootstrap.dart';
import 'package:get_storage/get_storage.dart';

Future <void> main() async{
  final binding = WidgetsFlutterBinding.ensureInitialized();
  FlutterNativeSplash.preserve(widgetsBinding: binding);

  SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle(
    systemNavigationBarColor: appBarColor,
    statusBarColor: Colors.transparent,
  ));
  SystemChrome.setEnabledSystemUIMode(
      SystemUiMode.manual, overlays: [SystemUiOverlay.bottom, SystemUiOverlay.top]);

  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);

  final initResult = await AppBootstrap.initialize();
  final box = GetStorage();
  final hasCity = box.read("nameOfCity") != null;

  final Widget home = initResult.ok
      ? (hasCity ? HomeScreen() : const CityIntroScreen())
      : StartupErrorScreen(message: initResult.errorMessage ?? "İnternet bağlantısı yoxdur");

  runApp(MyApp(home: home));

  // İlk frame render olduktan sonra native splash'i kaldır.
  WidgetsBinding.instance.addPostFrameCallback((_) {
    FlutterNativeSplash.remove();
  });
}

class MyApp extends StatelessWidget {
  final Widget home;
  const MyApp({super.key, required this.home});
  
  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
        builder: (context, child) {
          return MediaQuery(
            data: MediaQuery.of(context).copyWith(textScaleFactor: 0.8),
            child: child ?? Container(),
          );
        },
        debugShowCheckedModeBanner: false,
        title: 'Gözəl İslam',
        theme: ThemeData(
          scaffoldBackgroundColor: Colors.amber.shade100,
          appBarTheme: AppBarTheme(iconTheme: IconThemeData(color: Colors.amber.shade100)),
          colorScheme: ColorScheme.fromSeed(seedColor: appBarColor),
          useMaterial3: true,
        ),
        home: home,
    );
  }
}

