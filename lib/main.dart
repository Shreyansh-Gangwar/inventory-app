import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:inventory_app/firebase_options.dart';
import 'package:inventory_app/pages/add_data_page.dart';
import 'package:inventory_app/pages/data_list_page.dart';
import 'package:inventory_app/pages/doc_display_page.dart';
import 'package:inventory_app/pages/home_page.dart';
import 'package:inventory_app/pages/inventory_data_page.dart';
import 'package:inventory_app/pages/login_page.dart';
import 'package:inventory_app/pages/profile_page.dart';
import 'package:inventory_app/pages/splash_screen.dart';
import 'package:inventory_app/services/firestore_firebase.dart';
import 'package:inventory_app/utilities/routes.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(
    MultiProvider(
      providers: [ChangeNotifierProvider(create: (_) => FirestoreFirebase())],
      child: MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Inventory',
      debugShowCheckedModeBanner: false,
      themeMode: ThemeMode.system,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.green,
          brightness: Brightness.light,
        ),
        useMaterial3: true,
        fontFamily: GoogleFonts.josefinSans().fontFamily,
      ),
      darkTheme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.green,
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
        fontFamily: GoogleFonts.josefinSans().fontFamily,
      ),
      initialRoute: '/splash',
      routes: {
        AppRoutes.home: (context) => const HomePage(),
        AppRoutes.profile: (context) => const ProfilePage(),
        AppRoutes.login: (context) => const LoginPage(),
        AppRoutes.addData: (context) => const AddDataPage(),
        AppRoutes.splash: (context) => const SplashScreen(),
        AppRoutes.datalist: (context) => const DataListPage(),
        AppRoutes.inventory: (context) => const InventoryDataPage(),
        AppRoutes.docDisplay: (context) => const DocDisplayPage(),
        // Add other routes here
      },
    );
  }
}
