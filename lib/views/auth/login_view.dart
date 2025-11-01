import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:zyneventures/core/services/snackbar_service.dart';
import 'package:zyneventures/core/services/validation_service.dart';
import 'package:zyneventures/core/widgets/custom_button.dart';
import 'package:zyneventures/core/widgets/custom_text_field.dart';
import 'package:zyneventures/core/widgets/custom_text_widget.dart';
import 'package:zyneventures/viewmodels/auth_viewmodel.dart';
import 'package:zyneventures/views/auth/forgot_password_view.dart';
import 'package:zyneventures/views/auth/signup_view.dart';

class LoginView extends StatelessWidget {
  const LoginView({super.key});

  @override
  Widget build(BuildContext context) {
    return const _LoginViewBody();
  }
}

class _LoginViewBody extends StatefulWidget {
  const _LoginViewBody();

  @override
  State<_LoginViewBody> createState() => _LoginViewBodyState();
}

class _LoginViewBodyState extends State<_LoginViewBody> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Consuming the ViewModel to react to state changes
    final viewModel = Provider.of<AuthViewModel>(context);

    return Scaffold(
      appBar: AppBar(
        title: const CustomTextWidget(
          text: "Login",
          fontSize: 18,
          fontWeight: FontWeight.w600,
        ),
      ),
      body: SingleChildScrollView(
        padding:  EdgeInsets.all(24.0.w),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
               SizedBox(height: 40.h),
              CustomTextField(
                hintText: 'Email',
                controller: _emailController,
                validator: ValidationService.email,
                prefixIcon: Icons.email,
              ),
              const SizedBox(height: 20),
              CustomTextField(
                hintText: 'Password',
                controller: _passwordController,
                suffixIcon: viewModel.isEyeOpen? Icons.visibility: Icons.visibility_off,
                isPassword: true,
                onSuffixIconTap: () => viewModel.togglePassword(),
                validator: ValidationService.password,
                prefixIcon: Icons.lock,
              ),
              SizedBox(height: 8.h),
              Align(
                alignment: Alignment.bottomRight,
                child:GestureDetector(
                  onTap: ()=> Navigator.push(context,MaterialPageRoute(builder: (_)=> ForgotPasswordView()) ),
                  child: CustomTextWidget(text: "Forget Password?"))
              ),
               SizedBox(height: 40.h),
              CustomButton(
                text: "Login",
                isLoading: viewModel.state == ViewState.Busy,
                onPressed: () async {
                  if (_formKey.currentState!.validate()) {
                    try {
                      await viewModel.signIn(
                        email: _emailController.text,
                        password: _passwordController.text,
                      );
                      // On success, wrapper will handle navigation
                    } catch (e) {
                      SnackbarService.show(
                        e.toString(),
                        backgroundColor: Colors.red,
                      );
                    }
                  }
                },
              ),

               SizedBox(height: 20.h),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const CustomTextWidget(text: "Don't have an account? "),
                  GestureDetector(
                    onTap: () {
                      // Navigate to the SignUp screen
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (context) => const SignUpView(),
                        ),
                      );
                    },
                    child: const CustomTextWidget(
                      text: 'Sign Up',
                      color: Colors.indigo, // Or your AppColors.primary
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
