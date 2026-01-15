import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/widgets/custom_buttons.dart';
import '../../../core/widgets/custom_textfield.dart';
import '../../../core/utils/validators.dart';
import '../../../core/utils/helper.dart';

import 'login_screen.dart';
import '../bloc/auth_bloc.dart';
import '../bloc/auth_event.dart';
import '../bloc/auth_state.dart';
import '../models/user_model.dart';
import '../models/user_role.dart';

import '../../customer/home/customer_home_screen.dart';
import '../../seller/dashboard/seller_dashboard.dart';
import '../../admin/dashboard/admin_layout.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Register')),
      body: BlocListener<AuthBloc, AuthState>(
        listener: (context, state) {
          /// ❌ Error
          if (state is AuthError) {
            Helpers.showSnackBar(context, state.message);
          }

          /// ✅ Success
          if (state is AuthAuthenticated) {
            debugPrint('REGISTER ROLE: ${state.user.role}');

            Widget destination;

            switch (state.user.role) {
              case UserRole.admin:
                destination = const AdminLayout();
                break;

              case UserRole.seller:
                destination = const SellerDashboardScreen();
                break;

              case UserRole.customer:
              default:
                destination = const CustomerHomeScreen();
            }

            Navigator.of(context).pushAndRemoveUntil(
              MaterialPageRoute(builder: (_) => destination),
              (route) => false,
            );
          }
        },
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'Create an account',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: const Color(0xFF001F3F),
                        fontWeight: FontWeight.bold,
                        fontSize: 24,
                      ),
                ),
                const SizedBox(height: 16),

                /// Full Name
                CustomTextField(
                  label: 'Full name',
                  controller: nameController,
                  validator: (v) =>
                      (v == null || v.isEmpty) ? 'Enter name' : null,
                  labelColor: const Color(0xFF001F3F),
                  textColor: const Color(0xFF001F3F),
                ),
                const SizedBox(height: 12),

                /// Email
                CustomTextField(
                  label: 'Email',
                  controller: emailController,
                  validator: Validators.email,
                  labelColor: const Color(0xFF001F3F),
                  textColor: const Color(0xFF001F3F),
                ),
                const SizedBox(height: 12),

                /// Password
                CustomTextField(
                  label: 'Password',
                  controller: passwordController,
                  obscureText: true,
                  validator: Validators.password,
                  labelColor: const Color(0xFF001F3F),
                  textColor: const Color(0xFF001F3F),
                ),
                const SizedBox(height: 24),

                /// Register Button
                BlocBuilder<AuthBloc, AuthState>(
                  builder: (context, state) {
                    return CustomButton(
                      text: 'Register',
                      isLoading: state is AuthLoading,
                      onPressed: () {
                        if (_formKey.currentState!.validate()) {
                          context.read<AuthBloc>().add(
                                RegisterRequested(
                                  nameController.text.trim(),
                                  emailController.text.trim(),
                                  passwordController.text.trim(),
                                ),
                              );
                        }
                      },
                    );
                  },
                ),

                const SizedBox(height: 12),

                /// Login navigation
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text('Already have an account? '),
                    TextButton(
                      onPressed: () {
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const LoginScreen(),
                          ),
                        );
                      },
                      style: TextButton.styleFrom(
                        foregroundColor: const Color(0xFF001F3F),
                      ),
                      child: const Text('Sign in'),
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
