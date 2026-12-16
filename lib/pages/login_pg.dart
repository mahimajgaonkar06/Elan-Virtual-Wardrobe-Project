
import 'package:elan/theme/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

// StatefulWidget is used because the password visibility
// and text field values can change while the page is running.
class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {

  // Controllers allow us to read what the user types.
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  // This variable controls whether the password is visible.
  bool hidePassword = true;

  @override
  void dispose() {
    // Dispose controllers when the page is removed.
    // This prevents unnecessary memory usage.
    emailController.dispose();
    passwordController.dispose();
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
              color: Color.fromARGB(255, 244, 16, 0),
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
      // Stack allows us to place the background image
      // behind the login form.
      body: Stack(
        fit: StackFit.expand,
        children: [

          // BACKGROUND IMAGE
          Image.asset(
            'assets/images/login_bg.png',
            fit: BoxFit.cover,

            // If the image is missing, show a grey background
            // instead of crashing the page.
            errorBuilder: (context, error, stackTrace) {
              return Container(color:Appcolors.landingGrey);
            },
          ),

          // Dark transparent layer makes the form easier to read.
          Container(
            color:Appcolors.cardDark,
          ),

          // Center places the login card in the middle of the screen.
          Center(
            child: SingleChildScrollView(
              // Prevents overflow when the screen is small.
              child: Container(
                width: 420,
                padding: const EdgeInsets.symmetric(
                  horizontal: 45,
                  vertical: 35,
                ),

                decoration: BoxDecoration(
                  // Transparent dark brown card.
                  color: const Color(0xAA250F0A),
                  borderRadius: BorderRadius.circular(15),
                ),

                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [

                    // LOGIN HEADING
                    const Text(
                      'Welcome Back',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 40,
                        fontFamily: 'Gelasio',
                      ),
                    ),

                    const SizedBox(height: 30),

                    // EMAIL FIELD
                    TextField(
                      controller: emailController,
                      keyboardType: TextInputType.emailAddress,
                      decoration: InputDecoration(
                        hint: _requiredHint('Email address'),
                        filled: true,
                        fillColor: Appcolors.fieldFill,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 15,
                          vertical: 12,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(9),
                        ),
                      ),
                    ),

                    const SizedBox(height: 18),

                    // PASSWORD FIELD
                    TextField(
                      controller: passwordController,

                      // true means password characters are hidden.
                      obscureText: hidePassword,

                      decoration: InputDecoration(
                        hint: _requiredHint('Password'),
                        filled: true,
                        fillColor: Appcolors.fieldFill,

                        // The eye icon toggles password visibility.
                        suffixIcon: IconButton(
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

                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    ),

                    const SizedBox(height: 8),

                    // FORGOT PASSWORD
                    Align(
                      alignment: Alignment.centerLeft,
                      child: TextButton(
                        onPressed: () {
                          // Password recovery will be implemented later.
                        },
                        child: const Text(
                          'Forgot password?',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 15),

                    // LOGIN BUTTON
                    ElevatedButton(
                      onPressed: () {
                        
                        // For now, check whether the fields are filled.
                        if (emailController.text.isEmpty ||
                            passwordController.text.isEmpty) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Please enter email and password'),
                            ),
                          );
                        } else {
                          // Navigate to Homepage after clicking Log-in.
                                  context.go('/home');
                        }
                      },

                      style: ElevatedButton.styleFrom(
                        backgroundColor:Appcolors.buttonBeige,
                        foregroundColor: Colors.black,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 35,
                          vertical: 12,
                        ),
                      ),

                      child: const Text('Log-in'),
                    ),

                    const SizedBox(height: 10),

                    // SIGN UP NAVIGATION
                    TextButton(
                      onPressed: () {
                        context.go('/signup');
                      },
                      child: const Text(
                        "Don't have an account? Sign Up",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          decoration: TextDecoration.underline,
                        ),
                      ),
                    ),

                    const SizedBox(height: 20),

                    // SOCIAL LOGIN ICONS
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [

                        // Google icon placeholder.
                        CircleAvatar(
                          backgroundColor: Colors.white,
                          child: Text(
                            'G',
                            style: TextStyle(
                              color: const Color.fromARGB(255, 0, 156, 47),
                              fontWeight: FontWeight.bold,
                              fontSize: 22,
                            ),
                          ),
                        ),

                        const SizedBox(width: 40),

                        // Apple icon.
                        const CircleAvatar(
                          backgroundColor: Colors.white,
                          child: Icon(
                            Icons.apple,
                            color: Colors.black,
                            size: 25,
                          ),
                        ),
                      ],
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
}
