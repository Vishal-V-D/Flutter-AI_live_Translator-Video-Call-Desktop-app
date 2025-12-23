import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

class AuthMethods {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Stream<User?> get authStateChanges => _auth.authStateChanges();

  User? get user => _auth.currentUser;

  Future<bool> signUpUser(
      {required String email,
      required String password,
      required String username}) async {
    bool res = false;
    try {
      if (email.isNotEmpty && password.isNotEmpty && username.isNotEmpty) {
        UserCredential cred = await _auth.createUserWithEmailAndPassword(
            email: email, password: password);
        await _firestore.collection('users').doc(cred.user!.uid).set({
          'username': username,
          'uid': cred.user!.uid,
          'email': email,
          'profilePhoto': '',
        });
        res = true;
      }
    } catch (e) {
      print(e.toString());
    }
    return res;
  }

  Future<bool> loginUser(
      {required String email, required String password}) async {
    bool res = false;
    try {
      if (email.isNotEmpty && password.isNotEmpty) {
        await _auth.signInWithEmailAndPassword(email: email, password: password);
        res = true;
      }
    } catch (e) {
      print(e.toString());
    }
    return res;
  }

  Future<bool> signInWithGoogle(BuildContext context) async {
    bool res = false;
    try {
      // Universal generic flow for all platforms (Web, Mobile, Desktop)
      // forcing the use of Firebase Auth's built-in provider handling
      // which avoids the native google_sign_in package dependency issues on Windows.
      UserCredential userCredential = await _auth.signInWithProvider(GoogleAuthProvider());

      if (userCredential.user != null) {
        User user = userCredential.user!;
        if (userCredential.additionalUserInfo?.isNewUser == true) {
          await _firestore.collection('users').doc(user.uid).set({
            'username': user.displayName ?? 'User',
            'uid': user.uid,
            'email': user.email ?? '',
            'profilePhoto': user.photoURL ?? '',
          });
        }
        res = true;
      }
    } on FirebaseAuthException catch (e) {
      print(e.message);
    } catch (e) {
      print(e);
    }
    return res;
  }

  void signOut() async {
    await _auth.signOut();
  }
}
