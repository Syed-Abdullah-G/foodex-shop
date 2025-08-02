import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:foodex_shop/constants/colors.dart';
import 'package:foodex_shop/screens/get_shop_details.dart';
import 'package:foodex_shop/screens/homepage.dart';
import 'package:foodex_shop/screens/merchant_navigation.dart';

import 'package:google_fonts/google_fonts.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:url_launcher/url_launcher_string.dart';
import 'package:vibration/vibration.dart';

class Login extends StatefulWidget {
  const Login({super.key});

  @override
  State<Login> createState() => _LoginState();
}

class _LoginState extends State<Login> {
  String accountType = "";
  bool isLoading = false;
  TextEditingController mobileController = TextEditingController();

  Future<String> merchantLogin() async {
    setState(() => isLoading = true);
    try {
      // Trigger the authentication flow
      final GoogleSignInAccount? googleUser = await GoogleSignIn().signIn();
      if (googleUser == null) {
        if (mounted) {
          setState(() => isLoading = false);
        }

        return "";
      }

      // Obtain the auth details from the request
      final GoogleSignInAuthentication googleAuth = await googleUser.authentication;

      // Create a new credential
      final credential = GoogleAuthProvider.credential(accessToken: googleAuth.accessToken, idToken: googleAuth.idToken);
      // Sign in to Firebase with the Google credential
      print('44444444444444444444444444444444');
      await FirebaseAuth.instance.signInWithCredential(credential);

    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error signing in: ${e.toString()}')));
      }
    }
    if (mounted) {
      setState(() {
        isLoading = false;
      });
    }

    return "";
  }


   void _launchURL(String url) async {
    final Uri uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      throw 'Could not launch $url';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFFFF6B6B), Color.fromARGB(255, 170, 66, 66)])),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 32.w),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // App Logo/Icon
                    SizedBox(height: 40.h),

                    // App Name
                    Text("Foodex", style: TextStyle(fontSize: 45.sp, fontWeight: FontWeight.bold, color: Colors.white, letterSpacing: 1.2)),

                    SizedBox(height: 8.h),

                    // Tagline
                    Text("Discover. Order. Enjoy.", style: TextStyle(fontSize: 16.sp, color: Colors.white.withOpacity(0.8), fontWeight: FontWeight.w300)),

                    SizedBox(height: 60.h),

                    // Login Card
                    Container(
                      width: double.infinity,
                      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 30, offset: Offset(0, 15))]),
                      child: Padding(
                        padding: EdgeInsets.all(32.w),
                        child: Column(
                          children: [
                            // Welcome Text
                            Text("Welcome Back!", style: TextStyle(fontSize: 24.sp, fontWeight: FontWeight.bold, color: Color(0xFF2D3748))),

                            SizedBox(height: 8.h),

                            Text("Sign in to continue your culinary journey", style: TextStyle(fontSize: 14.sp, color: Color(0xFF718096), fontWeight: FontWeight.w400), textAlign: TextAlign.center),

                            SizedBox(height: 24.h),

                            // Google Sign In Button
                            SizedBox(
                              width: double.infinity,
                              height: 56.h,
                              child: ElevatedButton(
                                onPressed:
                                    isLoading
                                        ? null
                                        : () async {
                                          if (await Vibration.hasVibrator()) {
                                            Vibration.vibrate(duration: 100);
                                          }
                                          merchantLogin();
                                        },
                                style: ElevatedButton.styleFrom(backgroundColor: Colors.white, foregroundColor: Color(0xFF2D3748), elevation: 0, side: BorderSide(color: Color(0xFFE2E8F0), width: 1.5), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
                                child: FittedBox(fit: BoxFit.scaleDown,child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [SizedBox(width: 24.w, height: 24.h, child: Image.asset("assets/userPhoto/google_logo.png", fit: BoxFit.contain)), SizedBox(width: 16.w), Text("Continue with Google", style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.w600, color: Color(0xFF2D3748)))])),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    SizedBox(height: 32.h),

                    // Terms and Conditions
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16.w),
                      child: RichText(
                        textAlign: TextAlign.center,
                        text: TextSpan(
                          style: TextStyle(fontSize: 12.sp, color: Colors.white.withOpacity(0.8), height: 1.4),
                          children: [
                            TextSpan(text: "By continuing, you agree to our "),
                            TextSpan(
                              text: "Terms of Service",
                              style: TextStyle(fontWeight: FontWeight.w600, color: Colors.white, decoration: TextDecoration.underline),
                              recognizer: TapGestureRecognizer()
                              ..onTap= () {
                                _launchURL("https://app.websitepolicies.com/policies/view/wtheewol");
                              }
                              // Add recognizer for tap handling
                            ),
                            TextSpan(text: " and "),
                            TextSpan(
                              text: "Privacy Policy",
                              style: TextStyle(fontWeight: FontWeight.w600, color: Colors.white, decoration: TextDecoration.underline),
                               recognizer: TapGestureRecognizer()
                              ..onTap= () {
                                _launchURL("https://www.termsfeed.com/live/709ffdda-d786-4ce5-8726-16c5f58ada3e");
                              }
                              
                              // Add recognizer for tap handling
                            ),
                          ],
                        ),
                      ),
                    ),

                    SizedBox(height: 40.h),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
