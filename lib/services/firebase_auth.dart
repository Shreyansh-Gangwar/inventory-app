import 'dart:developer';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:flutter/material.dart';

class AuthMethods {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  String uid = "";

  showSnackBar(BuildContext context, String text) {
    void showSnackBar(BuildContext context, String text) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            text,
            style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
          ),
          backgroundColor:
              Theme.of(
                context,
              ).colorScheme.secondaryContainer, // Set your desired color here
        ),
      );
    }

    showSnackBar(context, text);
  }

  Future<String> signinwithGoogle(Function(String) showSnackBarCallback) async {
    try {
      final GoogleSignInAccount? gUser = await GoogleSignIn().signIn();
      if (gUser == null) {
        return "Google sign-in aborted";
      }

      final GoogleSignInAuthentication gAuth = await gUser.authentication;
      final OAuthCredential userCred = GoogleAuthProvider.credential(
        accessToken: gAuth.accessToken,
        idToken: gAuth.idToken,
      );

      UserCredential cred = await _auth.signInWithCredential(userCred);
      uid = cred.user!.uid;

      await _firestore.collection("users").doc(uid).set({
        'uid': uid,
        'email': cred.user!.email,
      }, SetOptions(merge: true));

      // await FirestoreFirebase().setInitialData();

      showSnackBarCallback("success");
      log("Google sign-in successful: $uid");

      return "success";
    } on FirebaseAuthException catch (e) {
      showSnackBarCallback(e.message ?? "An unexpected error occurred");
      log(e.toString());
      return e.message ?? "An unexpected error occurred";
    } catch (err) {
      showSnackBarCallback("An unexpected error occurred");
      log(err.toString());
      return "An unexpected error occurred";
    }
  }

  Future<void> signOut() async {
    try {
      await _auth.signOut();
      await GoogleSignIn().signOut();
      log("User signed out");
    } catch (e) {
      log("Error signing out: $e");
    }
  }
}
