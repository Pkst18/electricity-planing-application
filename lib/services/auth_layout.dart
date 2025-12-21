import 'package:csc234_proj_g1/pages/auth/signin.dart';
import 'package:csc234_proj_g1/pages/loadingpage.dart';
import 'package:flutter/material.dart';
import 'package:csc234_proj_g1/services/auth_service.dart';
import 'package:csc234_proj_g1/pages/homepage.dart';

class AuthLayout extends StatelessWidget {
  const AuthLayout({super.key, this.pageIfNotConnected});

  final Widget? pageIfNotConnected;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: authService,
      builder: (context, authService, child) {
        return StreamBuilder(
          stream: authService.authStateChanges,
          builder: (context, snapshot) {
            Widget widget;
            if (snapshot.connectionState == ConnectionState.waiting) {
              widget = LoadingPage();
            } else if (snapshot.hasData) {
              widget = const HomePage();
            } else {
              widget = pageIfNotConnected ?? const SignInPage();
            }
            return widget;
          },
        );
      },
    );
  }
}
