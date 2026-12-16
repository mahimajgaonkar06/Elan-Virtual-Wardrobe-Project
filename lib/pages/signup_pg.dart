
import 'package:elan/theme/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

// StatefulWidget is used because users enter information
// and we need to manage password visibility.
class SignupPage extends StatefulWidget {
  const SignupPage({super.key});

  @override
  State<SignupPage> createState() => _SignupPageState();
}

class _SignupPageState extends State<SignupPage> {

  // Controllers store the text entered by the user.
  final TextEditingController nameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController confirmPasswordController =
      TextEditingController();

  // These variables control whether passwords are visible or hidden.
  bool hidePassword = true;
  bool hideConfirmPassword = true;

  @override
  void dispose() {
    // Dispose controllers when the page is removed from memory.
    nameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    super.dispose();
  }

  Widget _requiredHint(String text) {
    return RichText(
      text: TextSpan(
        style: const TextStyle(
          color: Colors.black54,
          fontSize: 14,
        ),
        children: [
          TextSpan(text: text),

          const TextSpan(
            text: ' *',
            style: TextStyle(
              color: Color.fromARGB(255, 175, 12, 0),
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Stack places the background image behind the signup form.
      body: Stack(
        fit: StackFit.expand,
        children: [

          // Background fashion image.
          Image.asset(
            'assets/images/signup_bg.png',
            fit: BoxFit.cover,

            // Displays a fallback background if the image is unavailable.
            errorBuilder: (context, error, stackTrace) {
              return Container(color: const Color.fromARGB(255, 71, 71, 71));
            },
          ),

          // Dark overlay improves readability of the signup form.
          Container(
            color: const Color.fromARGB(255, 39, 2, 2).withValues(alpha: 0.35),
          ),

          // Center positions the signup card in the middle.
          // SingleChildScrollView prevents overflow on smaller screens.
          Center(
            child: SingleChildScrollView(
              child: Container(
                width: 420,
                padding: const EdgeInsets.symmetric(
                  horizontal: 40,
                  vertical: 30,
                ),

                // BoxDecoration controls the card's appearance.
                decoration: BoxDecoration(
                  color:const Color.fromARGB(100, 1, 16, 40),
                  borderRadius: BorderRadius.circular(15),
                ),

                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [

                    // Page heading.
                    const Text(
                      'Create Account',
                      style: TextStyle(
                        color:Appcolors.fieldFill,
                        fontSize: 40,
                        fontFamily: 'Gelasio',
                      ),
                    ),

                    const SizedBox(height: 25),

                    // NAME FIELD
                    TextField(
                      controller: nameController,
                      decoration: _inputDecoration('Full Name'),
                    ),

                    const SizedBox(height: 15),

                    // EMAIL FIELD
                    TextField(
                      controller: emailController,
                      keyboardType: TextInputType.emailAddress,
                      decoration: _inputDecoration('Email Address'),
                    ),

                    const SizedBox(height: 15),

                    // PASSWORD FIELD
                    TextField(
                      controller: passwordController,
                      obscureText: hidePassword,
                      decoration: _inputDecoration('Password').copyWith(
                        suffixIcon: IconButton(
                          // Changes the eye icon when password visibility changes.
                          icon: Icon(
                            hidePassword
                                ? Icons.visibility_off
                                : Icons.visibility,
                          ),
                          onPressed: () {
                            setState(() {
                              hidePassword = !hidePassword;
                            });
                          },
                        ),
                      ),
                    ),

                    const SizedBox(height: 15),

                    // CONFIRM PASSWORD FIELD
                    TextField(
                      controller: confirmPasswordController,
                      obscureText: hideConfirmPassword,
                      decoration:
                          _inputDecoration('Confirm Password').copyWith(
                        suffixIcon: IconButton(
                          icon: Icon(
                            hideConfirmPassword
                                ? Icons.visibility_off
                                : Icons.visibility,
                          ),
                          onPressed: () {
                            setState(() {
                              hideConfirmPassword = !hideConfirmPassword;
                            });
                          },
                        ),
                      ),
                    ),

                    const SizedBox(height: 25),

                    // CREATE ACCOUNT BUTTON
                    SizedBox(
                      width: double.infinity,

                      child: ElevatedButton(
                        onPressed: () {

                          // Check whether all fields are filled.
                          if (nameController.text.isEmpty ||
                              emailController.text.isEmpty ||
                              passwordController.text.isEmpty ||
                              confirmPasswordController.text.isEmpty) {
                            _showMessage(
                              context,
                              'Please fill all the fields',
                            );
                          }

                          // Check whether both passwords match.
                          else if (passwordController.text !=
                              confirmPasswordController.text) {
                            _showMessage(
                              context,
                              'Passwords do not match',
                            );
                          }

                          // Actual account creation will be connected
                          // to the backend later.
                          else {
                            _showMessage(
                              context,
                              'Account creation coming soon!',
                            );
                          }
                        },

                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFEAD9C8),
                          foregroundColor: Colors.black,
                          padding: const EdgeInsets.symmetric(vertical: 15),
                        ),

                        child: const Text('Sign Up'),
                      ),
                    ),

                    const SizedBox(height: 15),

                    // Navigate to login page if the user already has an account.
                    TextButton(
                      onPressed: () {
                        context.go('/login');
                      },
                      child: const Text(
                        'Already have an account? Login',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          decoration: TextDecoration.underline,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Reusable function for creating consistently styled text fields.
  // Instead of writing the same decoration four times,
  // we call this function with a different hint for each field.
  InputDecoration _inputDecoration(String hint) {
    return InputDecoration(
      hint: _requiredHint(hint),
      filled: true,
      fillColor: const Color(0xFFF4E9DF),
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 15,
        vertical: 13,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(4),
      ),
    );
  }

  // Reusable function to display validation messages.
  void _showMessage(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }
}
