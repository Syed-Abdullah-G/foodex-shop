import 'package:animated_custom_dropdown/custom_dropdown.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:foodex_shop/constants/area_names.dart';
import 'package:foodex_shop/constants/colors.dart';
import 'package:foodex_shop/location%20services/current_location.dart';
import 'package:foodex_shop/models/shop_details.dart';
import 'package:foodex_shop/screens/merchant_navigation.dart';
import 'package:foodex_shop/widgets/food_category_chips.dart';
import 'package:foodex_shop/widgets/textfield.dart';



class GetDetailsShop extends StatefulWidget {
  GetDetailsShop({super.key});

  @override
  State<GetDetailsShop> createState() => _GetDetailsShopState();
}

class _GetDetailsShopState extends State<GetDetailsShop> with WidgetsBindingObserver {
  final TextEditingController shopMobileNumberController = TextEditingController();
  final TextEditingController shopAddressController = TextEditingController();
  final TextEditingController shopnamecontroller = TextEditingController();

  final db = FirebaseFirestore.instance;

  String area = "";
  String selectedCategory = "";
  bool isLoading = false;

  Future<void> _signOutAndNavigateToLogin() async {
    try {
      await FirebaseAuth.instance.signOut();
      if (mounted) {
        Navigator.pushReplacementNamed(context, '/login');
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error signing out: ${e.toString()}'),
            backgroundColor: primaryRed,
          ),
        );
      }
    }
  }

  Future<bool> storeShopDetails(String shopmobilenumber, String shopname, String address, String area) async {
    if (!mounted) return false;
    setState(() => isLoading = true);
    try {
      final position = await AppUtils.getCurrentLocation(context);
      if (position == null) {
        setState(() => isLoading = false);
        return false;
      }
      var lat = position.latitude;
      var long = position.longitude;

      final userid = FirebaseAuth.instance.currentUser!.uid;

      final userdetails = ShopDetails(
        shopmobilenumber: shopmobilenumber,
        shopname: shopname,
        address: address,
        area: area,
        accountType: "shop",
        uid: userid,
        email: FirebaseAuth.instance.currentUser!.email!,
        lat: lat,
        long: long,
        category: selectedCategory,
      );

      await db.collection("user").doc(userid).set(userdetails.toJson());
      if (!mounted) return false;

      Navigator.pushNamedAndRemoveUntil(context, '/merchantNavigation', (route) => false);
      return true;
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error creating account: ${e.toString()}'),
            backgroundColor: primaryRed,
          ),
        );
      }
      setState(() {
        isLoading = false;
      });
      return false;
    }
  }

  Widget _buildModernTextField(String label, TextEditingController controller, {String? hint, IconData? icon}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 14.sp,
            fontWeight: FontWeight.w600,
            color: darkGray,
            letterSpacing: 0.3,
          ),
        ),
        SizedBox(height: 8.h),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: lightGray, width: 1.5),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.04),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: TextField(
            controller: controller,
            style: TextStyle(
              fontSize: 15.sp,
              color: darkGray,
              fontWeight: FontWeight.w500,
            ),
            decoration: InputDecoration(
              hintText: hint ?? label,
              hintStyle: TextStyle(
                color: mediumGray,
                fontSize: 14.sp,
                fontWeight: FontWeight.w400,
              ),
              prefixIcon: icon != null
                  ? Icon(icon, color: mediumGray, size: 20.sp)
                  : null,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
              contentPadding: EdgeInsets.symmetric(
                vertical: 16.h,
                horizontal: 16.w,
              ),
              filled: true,
              fillColor: Colors.white,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildModernDropdown() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Service Area",
          style: TextStyle(
            fontSize: 14.sp,
            fontWeight: FontWeight.w600,
            color: darkGray,
            letterSpacing: 0.3,
          ),
        ),
        SizedBox(height: 8.h),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: lightGray, width: 1.5),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.04),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: CustomDropdown.search(
            decoration: CustomDropdownDecoration(
              closedFillColor: Colors.white,
              expandedFillColor: Colors.white,
              hintStyle: TextStyle(
                fontSize: 14.sp,
                fontWeight: FontWeight.w400,
                color: mediumGray,
              ),
              headerStyle: TextStyle(
                fontSize: 15.sp,
                fontWeight: FontWeight.w500,
                color: darkGray,
              ),
        
            ),
            items: Area_list,
            hintText: "Select your service area",
            excludeSelected: false,
            onChanged: (value) {
              if (value != null) {
                setState(() {
                  area = value.toString();
                });
              }
            },
          ),
        ),
      ],
    );
  }

  @override
  void dispose() {
    shopMobileNumberController.dispose();
    shopAddressController.dispose();
    shopnamecontroller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: lightGray,
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            // Modern App Bar - Reduced height
            SliverAppBar(
              expandedHeight: 100.h,
              floating: false,
              pinned: false,
              backgroundColor: Colors.white,
              elevation: 0,
              automaticallyImplyLeading: false,
              flexibleSpace: FlexibleSpaceBar(
                background: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        primaryRed.withOpacity(0.05),
                        Colors.white,
                      ],
                    ),
                  ),
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        SizedBox(height: 15.h),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              padding: EdgeInsets.all(8.w),
                              decoration: BoxDecoration(
                                color: primaryRed.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Icon(
                                Icons.store_rounded,
                                color: primaryRed,
                                size: 20.sp,
                              ),
                            ),
                            SizedBox(width: 8.w),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  "Setup Your Shop",
                                  style: TextStyle(
                                    fontSize: 20.sp,
                                    fontWeight: FontWeight.w700,
                                    color: darkGray,
                                    letterSpacing: -0.5,
                                  ),
                                ),
                                Text(
                                  "Let's get your business online",
                                  style: TextStyle(
                                    fontSize: 12.sp,
                                    fontWeight: FontWeight.w400,
                                    color: mediumGray,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            
            // Form Content
            SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.all(20.w),
                child: Column(
                  children: [
                    // Main Form Card
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.08),
                            blurRadius: 20,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Padding(
                        padding: EdgeInsets.all(24.w),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Progress Indicator
                            Container(
                              padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
                              decoration: BoxDecoration(
                                color: primaryRed.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                "Step 1 of 1",
                                style: TextStyle(
                                  fontSize: 12.sp,
                                  fontWeight: FontWeight.w600,
                                  color: primaryRed,
                                ),
                              ),
                            ),
                            SizedBox(height: 15.h),

                            // Shop Details Section
                            Text(
                              "Shop Information",
                              style: TextStyle(
                                fontSize: 16.sp,
                                fontWeight: FontWeight.w700,
                                color: darkGray,
                                letterSpacing: -0.3,
                              ),
                            ),
                            SizedBox(height: 2.h),
                            Text(
                              "Basic details about your business",
                              style: TextStyle(
                                fontSize: 12.sp,
                                color: mediumGray,
                                fontWeight: FontWeight.w400,
                              ),
                            ),
                            SizedBox(height: 18.h),

                            _buildModernTextField(
                              "Shop Name",
                              shopnamecontroller,
                              hint: "Enter your shop name",
                              icon: Icons.storefront_rounded,
                            ),
                            SizedBox(height: 15.h),

                            _buildModernTextField(
                              "Phone Number",
                              shopMobileNumberController,
                              hint: "Enter contact number",
                              icon: Icons.phone_rounded,
                            ),
                            SizedBox(height: 15.h),

                            _buildModernDropdown(),
                            SizedBox(height: 15.h),

                            // Food Category Section
                            Text(
                              "Food Category",
                              style: TextStyle(
                                fontSize: 14.sp,
                                fontWeight: FontWeight.w600,
                                color: darkGray,
                                letterSpacing: 0.3,
                              ),
                            ),
                            SizedBox(height: 8.h),
                            Container(
                              decoration: BoxDecoration(
                                color: cardBg,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: lightGray, width: 1),
                              ),
                              padding: EdgeInsets.all(16.w),
                              child: FoodCategoryChips(
                                option: "2",
                                onCategorySelected: (selected) {
                                  setState(() {
                                    selectedCategory = selected;
                                  });
                                },
                              ),
                            ),
                            SizedBox(height: 15.h),

                            _buildModernTextField(
                              "Business Address",
                              shopAddressController,
                              hint: "Enter complete address or Google Maps link",
                              icon: Icons.location_on_rounded,
                            ),
                            SizedBox(height: 24.h),

                            // Action Buttons
                            Row(
                              children: [
                                // Back Button
                                Expanded(
                                  flex: 1,
                                  child: Container(
                                    height: 50.h,
                                    child: OutlinedButton(
                                      onPressed: isLoading ? null : _signOutAndNavigateToLogin,
                                      style: OutlinedButton.styleFrom(
                                        side: BorderSide(color: mediumGray, width: 1.5),
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(12),
                                        ),
                                        backgroundColor: Colors.white,
                                      ),
                                      child: Row(
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        children: [
                                          Icon(
                                            Icons.arrow_back_rounded,
                                            color: mediumGray,
                                            size: 18.sp,
                                          ),
                                          SizedBox(width: 4.w),
                                          Text(
                                            "Back",
                                            style: TextStyle(
                                              fontSize: 14.sp,
                                              fontWeight: FontWeight.w600,
                                              color: mediumGray,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                                SizedBox(width: 12.w),
                                // Create Account Button
                                Expanded(
                                  flex: 2,
                                  child: Container(
                                    height: 50.h,
                                    child: ElevatedButton(
                                      onPressed: isLoading
                                          ? null
                                          : () async {
                                              if (area.isEmpty ||
                                                  shopnamecontroller.text.isEmpty ||
                                                  shopMobileNumberController.text.isEmpty ||
                                                  shopAddressController.text.isEmpty ||
                                                  selectedCategory == "") {
                                                ScaffoldMessenger.of(context).showSnackBar(
                                                  SnackBar(
                                                    content: const Text('Please fill all the details'),
                                                    backgroundColor: primaryRed,
                                                    behavior: SnackBarBehavior.floating,
                                                    shape: RoundedRectangleBorder(
                                                      borderRadius: BorderRadius.circular(10),
                                                    ),
                                                  ),
                                                );
                                              } else if (shopAddressController.text.length < 12) {
                                                ScaffoldMessenger.of(context).showSnackBar(
                                                  SnackBar(
                                                    content: const Text('Address should be at least 12 characters'),
                                                    backgroundColor: primaryRed,
                                                    behavior: SnackBarBehavior.floating,
                                                    shape: RoundedRectangleBorder(
                                                      borderRadius: BorderRadius.circular(10),
                                                    ),
                                                  ),
                                                );
                                              } else {
                                                final success = await storeShopDetails(
                                                  shopMobileNumberController.text,
                                                  shopnamecontroller.text,
                                                  shopAddressController.text,
                                                  area,
                                                );
                                                if (!success) {
                                                  ScaffoldMessenger.of(context).showSnackBar(
                                                    SnackBar(
                                                      content: const Text("Unable to create account. Please ensure location is enabled"),
                                                      backgroundColor: primaryRed,
                                                      behavior: SnackBarBehavior.floating,
                                                      shape: RoundedRectangleBorder(
                                                        borderRadius: BorderRadius.circular(10),
                                                      ),
                                                    ),
                                                  );
                                                }
                                              }
                                            },
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: primaryRed,
                                        foregroundColor: Colors.white,
                                        elevation: 0,
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(12),
                                        ),
                                        shadowColor: primaryRed.withOpacity(0.3),
                                      ),
                                      child: isLoading
                                          ? SizedBox(
                                              width: 20.w,
                                              height: 20.h,
                                              child: const CircularProgressIndicator(
                                                color: Colors.white,
                                                strokeWidth: 2,
                                              ),
                                            )
                                          : Row(
                                              mainAxisAlignment: MainAxisAlignment.center,
                                              children: [
                                                Text(
                                                  "Create Account",
                                                  style: TextStyle(
                                                    fontSize: 15.sp,
                                                    fontWeight: FontWeight.w600,
                                                    letterSpacing: 0.3,
                                                  ),
                                                ),
                                                SizedBox(width: 6.w),
                                                Icon(
                                                  Icons.arrow_forward_rounded,
                                                  size: 18.sp,
                                                ),
                                              ],
                                            ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                    SizedBox(height: 20.h),
                    
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}