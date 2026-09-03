import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/styles/app_colors.dart';
import '../../../core/widgets/custom_button.dart';

import '../cubit/auth_cubit.dart';
import '../cubit/auth_state.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final _formKey = GlobalKey<FormState>();

  final _usernameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController =
      TextEditingController();

  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;

  @override
  void dispose() {
    _usernameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();

    super.dispose();
  }

  void _submit() {
    if (_formKey.currentState!.validate()) {
      context.read<AuthCubit>().signUp(
            name: _usernameController.text.trim(),
            email: _emailController.text.trim(),
            password: _passwordController.text,
          );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final isDark = theme.brightness == Brightness.dark;

    final backgroundColor =
        theme.scaffoldBackgroundColor;

    final textColor =
        theme.colorScheme.onSurface;

    final secondaryTextColor = isDark
        ? Colors.white70
        : AppColors.textSecondary;

    final hintColor = isDark
        ? Colors.white54
        : Colors.grey[400]!;

    return Scaffold(
      backgroundColor: Colors.white,

      

      appBar: AppBar(
        
        title: Text(
          'Create new account',

          style: TextStyle(
            color: textColor,
            fontWeight: FontWeight.w600,
          ),
        ),

        backgroundColor: Colors.white,

        elevation: 0,

        foregroundColor: textColor,
      ),

      

      body: SafeArea(
      
        child: BlocConsumer<AuthCubit, AuthState>(
          listener: (context, state) {
            if (state.status == AuthStatus.error &&
                state.errorMessage != null) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    state.errorMessage!,
                  ),
                ),
              );
            }

            if (state.status ==
                AuthStatus.authenticated) {
              Navigator.of(context).pop();

              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text(
                    'Account created successfully, please log in',
                  ),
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
                vertical: 16,
              ),

              child: Form(
                key: _formKey,

                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,

                  children: [
                    

                    Text(
                      'Welcome to Second Chance!',

                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: textColor,
                      ),
                    ),

                    const SizedBox(height: 6),

                    

                    Text(
                      'Create your account now to list and resell your items or discover great deals with ease.',

                      style: TextStyle(
                        fontSize: 14,
                        color: secondaryTextColor,
                        height: 1.4,
                      ),
                    ),

                    const SizedBox(height: 32),

                    

                    Text(
                      'Username',

                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: textColor,
                      ),
                    ),

                    const SizedBox(height: 6),

                    

                    Directionality(
                      textDirection: TextDirection.ltr,

                      child: TextFormField(
                        controller:
                            _usernameController,

                        style: TextStyle(
                          color: textColor,
                        ),

                        decoration: InputDecoration(
                          hintText:
                              'Enter your username',

                          hintStyle: TextStyle(
                            color: hintColor,
                            fontSize: 14,
                          ),

                          border: OutlineInputBorder(
                            borderRadius:
                                BorderRadius.circular(12),
                          ),

                          contentPadding:
                              const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 14,
                          ),
                        ),

                        validator: (value) {
                          if (value == null ||
                              value.isEmpty) {
                            return 'Please enter your username';
                          }

                          return null;
                        },
                      ),
                    ),

                    const SizedBox(height: 20),

                    

                    Text(
                      'Email Address',

                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: textColor,
                      ),
                    ),

                    const SizedBox(height: 6),

                    

                    Directionality(
                      textDirection: TextDirection.ltr,

                      child: TextFormField(
                        controller:
                            _emailController,

                        keyboardType:
                            TextInputType.emailAddress,

                        style: TextStyle(
                          color: textColor,
                        ),

                        decoration: InputDecoration(
                          hintText:
                              'Enter your email',

                          hintStyle: TextStyle(
                            color: hintColor,
                            fontSize: 14,
                          ),

                          border: OutlineInputBorder(
                            borderRadius:
                                BorderRadius.circular(12),
                          ),

                          contentPadding:
                              const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 14,
                          ),
                        ),

                        validator: (value) {
                          if (value == null ||
                              !value.contains('@')) {
                            return 'Please enter a valid email';
                          }

                          return null;
                        },
                      ),
                    ),

                    const SizedBox(height: 20),

                    

                    Text(
                      'Password',

                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: textColor,
                      ),
                    ),

                    const SizedBox(height: 6),

                    

                    Directionality(
                      textDirection: TextDirection.ltr,

                      child: TextFormField(
                        controller:
                            _passwordController,

                        obscureText:
                            _obscurePassword,

                        style: TextStyle(
                          color: textColor,
                        ),

                        decoration: InputDecoration(
                          hintText:
                              'Enter your password',

                          hintStyle: TextStyle(
                            color: hintColor,
                            fontSize: 14,
                          ),

                          suffixIcon: IconButton(
                            icon: Icon(
                              _obscurePassword
                                  ? Icons.visibility_off
                                  : Icons.visibility,

                              color:
                                  secondaryTextColor,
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
                          ),

                          contentPadding:
                              const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 14,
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

                    const SizedBox(height: 20),

                    

                    Text(
                      'Confirm Password',

                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: textColor,
                      ),
                    ),

                    const SizedBox(height: 6),

                    

                    Directionality(
                      textDirection: TextDirection.ltr,

                      child: TextFormField(
                        controller:
                            _confirmPasswordController,

                        obscureText:
                            _obscureConfirmPassword,

                        style: TextStyle(
                          color: textColor,
                        ),

                        decoration: InputDecoration(
                          hintText:
                              'Confirm your password',

                          hintStyle: TextStyle(
                            color: hintColor,
                            fontSize: 14,
                          ),

                          suffixIcon: IconButton(
                            icon: Icon(
                              _obscureConfirmPassword
                                  ? Icons.visibility_off
                                  : Icons.visibility,

                              color:
                                  secondaryTextColor,
                            ),

                            onPressed: () {
                              setState(() {
                                _obscureConfirmPassword =
                                    !_obscureConfirmPassword;
                              });
                            },
                          ),

                          border: OutlineInputBorder(
                            borderRadius:
                                BorderRadius.circular(12),
                          ),

                          contentPadding:
                              const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 14,
                          ),
                        ),

                        validator: (value) {
                          if (value !=
                              _passwordController.text) {
                            return 'Passwords do not match';
                          }

                          return null;
                        },
                      ),
                    ),

                    const SizedBox(height: 50),

                    

                    CustomButton(
                      label: 'Create account',
                      isLoading: isLoading,
                      onPressed: _submit,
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