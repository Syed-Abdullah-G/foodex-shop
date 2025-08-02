import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:foodex_shop/constants/colors.dart';
import 'package:foodex_shop/firebase_options.dart';
import 'package:foodex_shop/screens/get_shop_details.dart';
import 'package:foodex_shop/screens/homepage.dart';
import 'package:foodex_shop/screens/login.dart';
import 'package:foodex_shop/screens/merchant_navigation.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  runApp(const ProviderScope(child: MyApp()));
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: const Size(390, 844),
      minTextAdapt: true,
      splitScreenMode: true,
      builder:
          (context, child) => MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: ThemeData(colorScheme: ColorScheme.fromSeed(seedColor: primaryColorLight), useMaterial3: true),
            home: StreamBuilder<User?>(
              stream: FirebaseAuth.instance.authStateChanges(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                } else if (snapshot.hasData) {

                  return FutureBuilder<DocumentSnapshot>(
                    future: FirebaseFirestore.instance.collection("user").doc(FirebaseAuth.instance.currentUser!.uid).get(),
                    builder: (context, userSnapshot) {
                      if (userSnapshot.connectionState == ConnectionState.waiting) {
                        return const Center(child: CircularProgressIndicator());
                      }

                      if (userSnapshot.hasData && userSnapshot.data!.exists) {


                        return const MerchantNavigationScreen(); // 👈 Authenticated + Firestore doc exists
                      } else {
                      

                        return GetDetailsShop(); // 👈 Authenticated but Firestore doc missing
                      }
                    },
                  );
                } else {
                  return const Login(); // 👈 If not logged in
                }
              },
            ),
            routes: {"/login": (context) => const Login(), "/getShopDetails": (context) => GetDetailsShop(), "/merchantNavigation": (context) => const MerchantNavigationScreen()},
          ),
    );
  }
}
