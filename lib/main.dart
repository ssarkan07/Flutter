// main.dart
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:firebase_core/firebase_core.dart';

// your generated Firebase options file
import 'firebase_options.dart';

// controllers
import 'controllers/auth_controller.dart';
import 'controllers/object_controller.dart';

// screens
import 'screens/splash_screen.dart';
import 'screens/login_screen.dart';
import 'screens/home_screen.dart';
import 'screens/detail_screen.dart';
import 'screens/create_screen.dart';
import 'screens/edit_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  print("MAIN IS RUNNING");

  // initialize firebase safely
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(AppStarter());
}

class AppStarter extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    // initialize GetX controllers after Firebase is ready
    if (!Get.isRegistered<AuthController>()) Get.put(AuthController());
    if (!Get.isRegistered<ObjectController>()) Get.put(ObjectController());

    return MyApp();
  }
}

// CUSTOM SCROLL BEHAVIOR
class CustomScrollBehavior extends MaterialScrollBehavior {
  @override
  Set<PointerDeviceKind> get dragDevices => {
    PointerDeviceKind.touch,
    PointerDeviceKind.mouse,
    PointerDeviceKind.trackpad,
  };
}

// MAIN APP
class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'CRUD Dashboard',
      debugShowCheckedModeBanner: false,
      scrollBehavior: CustomScrollBehavior(),
      theme: ThemeData(
        primarySwatch: Colors.deepPurple,
        scaffoldBackgroundColor: Colors.grey[100],
        appBarTheme: AppBarTheme(
          elevation: 0,
          backgroundColor: Colors.deepPurple,
          centerTitle: true,
          iconTheme: IconThemeData(color: Colors.white),
          titleTextStyle: TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      initialRoute: '/splash',
      getPages: [
        GetPage(name: '/splash', page: () => SplashScreen()),
        GetPage(name: '/login', page: () => LoginScreen()),
        GetPage(name: '/home', page: () => HomeScreen()),
        GetPage(name: '/detail', page: () => DetailScreen()),
        GetPage(name: '/create', page: () => CreateScreen()),
        GetPage(name: '/edit', page: () => EditScreen()),
      ],
    );
  }
}
