import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:inventory_app/services/firestore_firebase.dart';
import 'package:inventory_app/utilities/routes.dart';
import 'package:provider/provider.dart';
import 'dart:developer';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  bool isLoggedIn = false;
  Map<String, dynamic>? userData;
  Map<String, dynamic>? dailyData;
  @override
  void initState() {
    super.initState();
    _initializeState();
  }

  _initializeState() async {
    isLoggedIn = FirebaseAuth.instance.currentUser != null;
    if (isLoggedIn) {
      Provider.of<FirestoreFirebase>(context, listen: false).initListeners();

      Future.delayed(const Duration(seconds: 2), () {
        Navigator.of(context).pushReplacementNamed(AppRoutes.home);
      });

      FirestoreFirebase().addDailyDoc();
    } else {
      userData = null;

      log(userData.toString());

      Future.delayed(const Duration(seconds: 2), () {
        Navigator.of(context).pushReplacementNamed(AppRoutes.login);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              'Inventory',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            const CircularProgressIndicator(),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}
