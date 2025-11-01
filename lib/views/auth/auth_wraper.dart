import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:zyneventures/data/repositories/auth_repository.dart';
import 'package:zyneventures/locator.dart';
import 'package:zyneventures/views/auth/login_view.dart';
import 'package:zyneventures/views/product/product_list_view.dart';

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    final authRepository = locator<AuthRepository>();
    return StreamProvider<User?>.value(
      value: authRepository.authStateChanges,
      initialData: null,
      child: Consumer<User?>(
        builder: (_, user, __) {
          if (user == null) {
            return const LoginView();
          } else {
            return const ProductListView();
          }
        },
      ),
    );
  }
}