import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:flutter_application_1/features/main_navigator/main_navigator_screen.dart';

import '../../../core/styles/app_colors.dart';
import '../../../core/styles/app_text_styles.dart';
import '../../../core/widgets/custom_button.dart';

import '../cubit/auth_cubit.dart';
import '../cubit/auth_state.dart';
import '../signup/signup_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();

  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _obscurePassword = true;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _submit() {
    if (_formKey.currentState!.validate()) {
      context.read<AuthCubit>().login(
            email: _emailController.text.trim(),
            password: _passwordController.text,
          );
    }
  }

  @override
  Widget build(BuildContext context) {
    
    
    

    const backgroundColor = Colors.white;
    const textColor = AppColors.textPrimary;
    const secondaryTextColor = AppColors.textSecondary;

    return Scaffold(
      backgroundColor: backgroundColor,

      body: SafeArea(
        child: BlocConsumer<AuthCubit, AuthState>(
          listener: (context, state) {
            if (state.status == AuthStatus.error &&
                state.errorMessage != null) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(state.errorMessage!),
                ),
              );
            }

            if (state.status == AuthStatus.authenticated) {
              Navigator.of(context).pushReplacement(
                MaterialPageRoute(
                  builder: (_) => const MainNavigatorScreen(),
                ),
              );
            }
          },

          builder: (context, state) {
            final isLoading =
                state.status == AuthStatus.loading;

            return SingleChildScrollView(
              padding: const EdgeInsets.symmetric(
                horizontal: 24,
                vertical: 32,
              ),

              child: Form(
                key: _formKey,

                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,

                  children: [
                    const SizedBox(height: 24),

                    

                    Center(
                      child: Image.asset(
                        'images/logo2.png',
                      ),
                    ),
                    const SizedBox(height: 50),
const Text(
  'Email',
  style: TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w600,
    color: AppColors.textPrimary,
  ),
),

const SizedBox(height: 8),

Directionality(
  textDirection: TextDirection.ltr,
  child: TextFormField(
    controller: _emailController,
    keyboardType: TextInputType.emailAddress,

    style: const TextStyle(
      color: textColor,
    ),

    decoration: InputDecoration(
      hintText: 'Email',

      hintStyle: const TextStyle(
        color: secondaryTextColor,
      ),

      filled: true,
      fillColor: AppColors.inputFill,

      contentPadding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 14,
      ),

      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
    ),

    validator: (value) {
      if (value == null || value.isEmpty) {
        return 'Enter your email';
      }

      if (!value.contains('@')) {
        return 'Invalid email';
      }

      return null;
    },
  ),
),

                    const SizedBox(height: 10),

                    const Text(
                      'Password',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),

                    const SizedBox(height: 8),

                    

                    Directionality(
                      textDirection: TextDirection.ltr,

                      child: TextFormField(
                        controller: _passwordController,

                        obscureText: _obscurePassword,

                        style: const TextStyle(
                          color: textColor,
                        ),

                        decoration: InputDecoration(
                          hintText: 'Password',

                          hintStyle: const TextStyle(
                            color: secondaryTextColor,
                          ),

                          filled: true,

                          fillColor:
                              AppColors.inputFill,

                          contentPadding:
                              const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 14,
                          ),

                          suffixIcon: IconButton(
                            icon: Icon(
                              _obscurePassword
                                  ? Icons.visibility_off
                                  : Icons.visibility,

                              color:
                                  AppColors.textSecondary,
                            ),

                            onPressed: () {
                              setState(() {
                                _obscurePassword =
                                    !_obscurePassword;
                              });
                            },
                          ),

                          border: OutlineInputBorder(
                            borderRadius:
                                BorderRadius.circular(12),

                            borderSide: BorderSide.none,
                          ),

                          enabledBorder:
                              OutlineInputBorder(
                            borderRadius:
                                BorderRadius.circular(12),

                            borderSide: BorderSide.none,
                          ),

                          focusedBorder:
                              OutlineInputBorder(
                            borderRadius:
                                BorderRadius.circular(12),

                            borderSide:
                                const BorderSide(
                              color: AppColors.primary,
                              width: 1.5,
                            ),
                          ),

                          errorBorder:
                              OutlineInputBorder(
                            borderRadius:
                                BorderRadius.circular(12),

                            borderSide:
                                const BorderSide(
                              color: AppColors.error,
                              width: 1.2,
                            ),
                          ),
                        ),

                        validator: (value) {
                          if (value == null ||
                              value.length < 6) {
                            return 'Password must be at least 6 characters';
                          }

                          return null;
                        },
                      ),
                    ),

                    const SizedBox(height: 24),

                    

                    CustomButton(
                      label: 'Log in',
                      isLoading: isLoading,
                      onPressed: _submit,
                    ),

                    const SizedBox(height: 24),

                    

                    Center(
                      child: TextButton(
                        onPressed: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) =>
                                  const SignupScreen(),
                            ),
                          );
                        },

                        child: Text(
                          'New user? Create account',

                          style:
                              AppTextStyles.body.copyWith(
                            color: AppColors.primary,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}