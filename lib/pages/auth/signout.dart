import 'package:csc234_proj_g1/services/auth_service.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'signin.dart';

class SignOutPage extends StatefulWidget {
  const SignOutPage({super.key});

  @override
  State<SignOutPage> createState() => _SignOutPageState();
}

class _SignOutPageState extends State<SignOutPage> {

  void handleSignOut() async {
    try {
      await authService.value.signOut(context);
      Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (context) => const SignInPage()),
          (Route<dynamic> route) => false,
        );
    } on FirebaseAuthException catch (e) {
      print(e.message.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
      title: const Text('Sign Out'),
      ),
      body: Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
        const Text(
          'Are you sure you want to sign out?',
          style: TextStyle(fontSize: 18),
        ),
        const SizedBox(height: 20),
        ElevatedButton(
          onPressed: handleSignOut,
          child: const Text('Sign Out'),
        ),
        const SizedBox(height: 10),
        TextButton(
          onPressed: null,
          child: const Text('Cancel'),
        ),
        ],
      ),
      ),
    );
  }
}