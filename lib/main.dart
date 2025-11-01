import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:zyneventures/core/services/snackbar_service.dart';
import 'package:zyneventures/firebase_options.dart';
import 'package:zyneventures/locator.dart';
import 'package:zyneventures/viewmodels/auth_viewmodel.dart';
import 'package:zyneventures/viewmodels/product_viewmodel.dart';
import 'package:zyneventures/views/auth/auth_wraper.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Initialize Firebase
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  // Setup GetIt service locator
  setupLocator();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  
  @override
  Widget build(BuildContext context) {
    // Using ScreenUtilInit for responsive UI design
    return MultiProvider(
      providers: [
          ChangeNotifierProvider<AuthViewModel>(
              create: (_) => locator<AuthViewModel>(),
            ),
            ChangeNotifierProvider<ProductViewModel>(
              create: (_) => locator<ProductViewModel>()..fetchInitialProducts(),
            ),
      ],
      child: ScreenUtilInit(
        designSize: const Size(375, 812), // iPhone X reference size
        minTextAdapt: true,
        builder: (context, child) {
          return MaterialApp(
            title: 'Product App MVVM',
            debugShowCheckedModeBanner: false,
            theme: ThemeData(
              primarySwatch: Colors.indigo,
              visualDensity: VisualDensity.adaptivePlatformDensity,
            ),
            // Set the key for our global snackbar service
            scaffoldMessengerKey: SnackbarService.scaffoldMessengerKey,
            home: const AuthWrapper(),
          );
        },
      ),
    );
  }
}