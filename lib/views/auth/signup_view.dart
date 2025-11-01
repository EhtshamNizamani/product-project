import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:zyneventures/core/services/snackbar_service.dart';
import 'package:zyneventures/core/services/validation_service.dart';
import 'package:zyneventures/core/widgets/custom_button.dart';
import 'package:zyneventures/core/widgets/custom_text_field.dart';
import 'package:zyneventures/core/widgets/custom_text_widget.dart';
import 'package:zyneventures/viewmodels/auth_viewmodel.dart';
import 'package:zyneventures/views/product/product_list_view.dart';

class SignUpView extends StatelessWidget {
  const SignUpView({super.key});

  @override
  Widget build(BuildContext context) {
    return const _SignUpViewBody();
  }
}

class _SignUpViewBody extends StatefulWidget {
  const _SignUpViewBody();

  @override
  State<_SignUpViewBody> createState() => _SignUpViewBodyState();
}

class _SignUpViewBodyState extends State<_SignUpViewBody> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  bool _isPasswordVisible = false;
  bool _isConfirmPasswordVisible = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  /// ✅ Handles the sign-up logic with navigation
  void _signUpUser() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    try {
      final success = await context.read<AuthViewModel>().signUp(
            email: _emailController.text.trim(),
            password: _passwordController.text.trim(),
          );

      if (success && mounted) {
        // ✅ Success message dikhaao
        SnackbarService.show(
          'Account created successfully!',
          backgroundColor: Colors.green,
        );
        
        // ✅ Small delay dedo firebase stream update hone ke liye
        await Future.delayed(const Duration(milliseconds: 500));

        if (mounted) {
          // ✅ Directly ProductListView par navigate karo
          Navigator.of(context).pushAndRemoveUntil(
            MaterialPageRoute(builder: (_) => const ProductListView()),
            (route) => false,
          );
        }
      }
    } catch (e) {
      SnackbarService.show(e.toString(), backgroundColor: Colors.red);
    }
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = Provider.of<AuthViewModel>(context);

    return Scaffold(
      appBar: AppBar(
        title: const CustomTextWidget(
          text: "Create Account",
          fontWeight: FontWeight.w600,
          fontSize: 18,
        ),
        elevation: 0,
        backgroundColor: Colors.transparent,
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const CustomTextWidget(
                  text: 'Join Us!',
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                const CustomTextWidget(
                  text: 'Create an account to start managing your products.',
                  fontSize: 16,
                  color: Colors.grey,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 40),

                // Email Field
                CustomTextField(
                  controller: _emailController,
                  hintText: 'Email',
                  prefixIcon: Icons.email_outlined,
                  keyboardType: TextInputType.emailAddress,
                  validator: ValidationService.email,
                ),
                const SizedBox(height: 20),

                // Password Field
                CustomTextField(
                  controller: _passwordController,
                  hintText: 'Password',
                  prefixIcon: Icons.lock_outline,
                  isPassword: !_isPasswordVisible,
                  validator: ValidationService.password,
                  suffixIcon: _isPasswordVisible
                      ? Icons.visibility_off
                      : Icons.visibility,
                  onSuffixIconTap: () {
                    setState(() {
                      _isPasswordVisible = !_isPasswordVisible;
                    });
                  },
                ),
                const SizedBox(height: 20),

                // Confirm Password Field
                CustomTextField(
                  controller: _confirmPasswordController,
                  hintText: 'Confirm Password',
                  prefixIcon: Icons.lock_outline,
                  isPassword: !_isConfirmPasswordVisible,
                  validator: (value) => ValidationService.confirmPassword(
                    value,
                    _passwordController.text,
                  ),
                  suffixIcon: _isConfirmPasswordVisible
                      ? Icons.visibility_off
                      : Icons.visibility,
                  onSuffixIconTap: () {
                    setState(() {
                      _isConfirmPasswordVisible = !_isConfirmPasswordVisible;
                    });
                  },
                ),
                const SizedBox(height: 40),

                // Sign Up Button
                CustomButton(
                  text: 'Sign Up',
                  onPressed: _signUpUser,
                  isLoading: viewModel.state == ViewState.Busy,
                ),
                const SizedBox(height: 20),

                // Navigation to Login Screen
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const CustomTextWidget(text: "Already have an account? "),
                    GestureDetector(
                      onTap: () {
                        Navigator.of(context).pop();
                      },
                      child: const CustomTextWidget(
                        text: 'Login',
                        color: Colors.indigo,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}