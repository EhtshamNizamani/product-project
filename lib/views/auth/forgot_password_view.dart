import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:zyneventures/core/services/snackbar_service.dart';
import 'package:zyneventures/core/services/validation_service.dart';
import 'package:zyneventures/core/widgets/custom_button.dart';
import 'package:zyneventures/core/widgets/custom_text_field.dart';
import 'package:zyneventures/core/widgets/custom_text_widget.dart';
import 'package:zyneventures/viewmodels/auth_viewmodel.dart';

class ForgotPasswordView extends StatelessWidget {
  const ForgotPasswordView({super.key});

  @override
  Widget build(BuildContext context) {
    return const _ForgotPasswordViewBody();
  }
}

class _ForgotPasswordViewBody extends StatefulWidget {
  const _ForgotPasswordViewBody();

  @override
  State<_ForgotPasswordViewBody> createState() =>
      _ForgotPasswordViewBodyState();
}

class _ForgotPasswordViewBodyState extends State<_ForgotPasswordViewBody> {
  final _emailController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  /// 🔹 Handles sending password reset email using ViewModel
  Future<void> _handleForgotPassword(AuthViewModel viewModel) async {
    if (_formKey.currentState!.validate()) {
      try {
        await viewModel.sendPasswordResetEmail(
          email: _emailController.text.trim(),
        );
        if (mounted) {
          Navigator.pop(context); // Go back to login after success
        }
      } catch (e) {
        SnackbarService.show(e.toString(), backgroundColor: Colors.red);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = Provider.of<AuthViewModel>(context);

    return Scaffold(
      appBar: AppBar(
        title: const CustomTextWidget(
          text: "Forgot Password",
          fontSize: 18,
          fontWeight: FontWeight.w600,
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              const SizedBox(height: 40),

              /// Page Heading
              const CustomTextWidget(
                text: "Reset your password",
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
              const SizedBox(height: 10),
              const CustomTextWidget(
                text:
                    "Enter your registered email address below. We’ll send you a link to reset your password.",
                textAlign: TextAlign.center,
                color: Colors.grey,
              ),
              const SizedBox(height: 30),

              /// Email Field
              CustomTextField(
                hintText: 'Email',
                controller: _emailController,
                validator: ValidationService.email,
                prefixIcon: Icons.email,
              ),

              const SizedBox(height: 40),

              /// Submit Button
              CustomButton(
                text: "Send Reset Link",
                isLoading: viewModel.state == ViewState.Busy,
                onPressed: () => _handleForgotPassword(viewModel),
              ),

            ],
          ),
        ),
      ),
    );
  }
}
