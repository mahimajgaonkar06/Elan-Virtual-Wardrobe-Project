import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
// THIS FILE HOLDS ALL THE REPEATING DATA OR WIDGETS ON SIGNUP  AND LOGIN PAGE SO THAT WE 
// DONT HAVE TO WRITE IT AGAIN AND AGAIN
// ---------- 1. Poora auth page ka dhaancha ----------

class AuthLayout extends StatelessWidget
{
  const AuthLayout
  (
    {
      super.key,
      required this.backgroundImage,
      required this.title,
      required this.children
    }
  );

   // final = ye values widget banne ke baad badalti nahi
  final String backgroundImage;
  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) 
  {
    return Scaffold(
      backgroundColor: Appcolors.maroon,
      body: Stack(
        // Stack = widgets ek ke UPAR ek like layers
        fit: StackFit.expand, //poori screen pr
        children: [
          // layer 1: background image
          Image.asset(
            backgroundImage,fit: BoxFit.cover,
            errorBuilder: (context,error,stackTrace)=> Container(color: Appcolors.maroon),
            // image na mile toh crash nahi, maroon dabba dikhao

          ),
          //layer 2: blackish card
          Container(color: const Color(0x40000000)),
          //layer 3:card
          Center(
            child:Container(
              width:380,
              padding: const EdgeInsets.all(28),
                decoration: BoxDecoration(
                  color: Appcolors.cardDark,
                  borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                        fontFamily: 'Times New Roman',
                        fontSize: 34,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 24),
                    ...children,
                ],
              ),
            ),
          ),
          
        ],
      ),
    );
  }
}


// ---------- 2. Text box ----------
class AuthTextField extends StatelessWidget {
  const AuthTextField({
    super.key,
    required this.controller,
    required this.hint,
    this.obscure = false, // default false, dena zaroori nahi
    this.suffix,          // aankh wala icon (optional)
    this.onChanged,       // har akshar type hone pe (optional)
  });

  final TextEditingController controller;
  final String hint;
  final bool obscure;
  final Widget? suffix; // ? = null (khaali) bhi ho sakta hai
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      obscureText: obscure,
      onChanged: onChanged,
      style: const TextStyle(fontSize: 14, color: Colors.black),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(fontSize: 13, color: Colors.black54),
        filled: true,
        fillColor: Appcolors.fieldFill,
        isDense: true,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        suffixIcon: suffix,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(4),
          borderSide: BorderSide.none, // border ki line nahi
        ),
      ),
    );
  }
}

// ---------- 3. Button ----------
class AuthButton extends StatelessWidget {
  const AuthButton({super.key, required this.label, required this.onPressed});

  final String label;
  final VoidCallback onPressed; // VoidCallback = "kuch return na karne wala function"

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: Appcolors.buttonBeige,
        foregroundColor: Colors.black,
        padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
      ),
      child: Text(label),
    );
  }
}

// ---------- 4. "Or Login with" + Google/Apple ----------
class SocialLoginRow extends StatelessWidget {
  const SocialLoginRow({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const Text(
          'Or Login with',
          style: TextStyle(
            color: Colors.white70,
            fontSize: 12,
            decoration: TextDecoration.underline,
          ),
        ),
        const SizedBox(height: 12),
        const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _SocialCircle(asset: 'assets/images/google-logo.jpg', fallback: Icons.g_mobiledata),
            SizedBox(width: 32),
            _SocialCircle(asset: 'assets/images/apple_logo.jpg', fallback: Icons.apple),
          ],
        ),
      ],
    );
  }
}

// _ se shuru hone wala naam = PRIVATE, sirf isi file mein dikhega
class _SocialCircle extends StatelessWidget {
  const _SocialCircle({required this.asset, required this.fallback});

  final String asset;
  final IconData fallback;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      // GestureDetector = kisi bhi widget ko "dabne wala" bana deta hai
      onTap: () {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Coming soon')),
        );
      },
      child: CircleAvatar(
        radius: 16,
        backgroundColor: Colors.white,
        child: Image.asset(
          asset,
          width: 18,
          height: 18,
          errorBuilder: (context, error, stackTrace) =>
              Icon(fallback, color: Colors.black, size: 20),
        ),
      ),
    );
  }
}