import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:foodex_shop/constants/colors.dart';
import 'package:foodex_shop/screens/homepage.dart';
import 'package:foodex_shop/screens/merchant_profile.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:vibration/vibration.dart';

final db = FirebaseFirestore.instance;

class MerchantNavigationScreen extends StatefulWidget {
  const MerchantNavigationScreen({super.key});

  @override
  State<MerchantNavigationScreen> createState() => _MerchantNavigationScreenState();
}

class _MerchantNavigationScreenState extends State<MerchantNavigationScreen> with TickerProviderStateMixin {
  int _selectedIndex = 0;
  late PageController _pageController;
  late AnimationController _animationController;
  late AnimationController _fabAnimationController;
  late Animation<double> _fabAnimation;

  @override
  void initState() {
    super.initState();
    print("--------------------------------------------");
    _pageController = PageController();
    _animationController = AnimationController(duration: const Duration(milliseconds: 300), vsync: this);
    _fabAnimationController = AnimationController(duration: const Duration(milliseconds: 200), vsync: this);
    _fabAnimation = Tween<double>(begin: 0.8, end: 1.0).animate(CurvedAnimation(parent: _fabAnimationController, curve: Curves.elasticOut));
    _fabAnimationController.forward();
  }



  @override
  void dispose() {
    _pageController.dispose();
    _animationController.dispose();
    _fabAnimationController.dispose();
    super.dispose();
  }

  final List<Widget> _widgetOptions = <Widget>[const HomeScreen(), const MerchantProfile()];

  final List<NavItem> _navItems = [NavItem(icon: Icons.home_rounded, activeIcon: Icons.home, label: "Home", color: primaryRed), NavItem(icon: Icons.person_outline_rounded, activeIcon: Icons.person_rounded, label: "Profile", color: primaryRed)];

  void _onItemTapped(int index) {
    if (_selectedIndex != index) {
      // Haptic feedback for better UX
Vibration.vibrate(duration: 50);
      setState(() {
        _selectedIndex = index;
      });

      _pageController.animateToPage(index, duration: const Duration(milliseconds: 300), curve: Curves.easeInOutCubic);

      // Reset and trigger FAB animation
      _fabAnimationController.reset();
      _fabAnimationController.forward();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      bottomNavigationBar: SafeArea(child: FloatingBottomNavigation(selectedIndex: _selectedIndex, onItemTapped: _onItemTapped, items: _navItems)),

      resizeToAvoidBottomInset: false,
      backgroundColor: lightGray,
      body: Stack(
        children: [
          // Main content
          PageView(
            controller: _pageController,
            onPageChanged: (index) {
              setState(() {
                _selectedIndex = index;
              });
            },
            children: _widgetOptions,
          ),
          // Floating Navigation Bar
        ],
      ),
    );
  }

  Widget _buildNavItem(NavItem item, int index, bool isSelected) {
    return GestureDetector(
      onTap: () => _onItemTapped(index),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOutCubic,
          padding: EdgeInsets.symmetric(horizontal: isSelected ? 20 : 16, vertical: 12),
          decoration: BoxDecoration(color: isSelected ? primaryRed.withOpacity(0.1) : Colors.transparent, borderRadius: BorderRadius.circular(25)),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Icon with animation
              ScaleTransition(scale: _fabAnimation, child: Container(padding: const EdgeInsets.all(2), child: Icon(isSelected ? item.activeIcon : item.icon, color: isSelected ? primaryRed : mediumGray, size: isSelected ? 26 : 24))),

              // Animated label
              AnimatedContainer(duration: const Duration(milliseconds: 300), curve: Curves.easeInOutCubic, width: isSelected ? null : 0, child: isSelected ? Padding(padding: const EdgeInsets.only(left: 8), child: Text(item.label, style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w600, color: primaryRed))) : const SizedBox.shrink()),
            ],
          ),
        ),
      ),
    );
  }
}

// Enhanced Navigation Item Model
class NavItem {
  final IconData icon;
  final IconData activeIcon;
  final String label;
  final Color color;

  NavItem({required this.icon, required this.activeIcon, required this.label, required this.color});
}

// Floating Navigation Bar Component
class FloatingBottomNavigation extends StatelessWidget {
  final int selectedIndex;
  final Function(int) onItemTapped;
  final List<NavItem> items;

  const FloatingBottomNavigation({super.key, required this.selectedIndex, required this.onItemTapped, required this.items});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(20),
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.15), blurRadius: 25, offset: const Offset(0, 5), spreadRadius: 0),
          // Additional inner shadow for depth
          BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 2), spreadRadius: 0),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children:
            items.asMap().entries.map((entry) {
              int index = entry.key;
              NavItem item = entry.value;
              bool isSelected = selectedIndex == index;

              return GestureDetector(
                onTap: () {
                  HapticFeedback.lightImpact();
                  onItemTapped(index);
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  curve: Curves.easeInOutCubic,
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  decoration: BoxDecoration(color: isSelected ? primaryRed.withOpacity(0.1) : Colors.transparent, borderRadius: BorderRadius.circular(20)),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      AnimatedScale(scale: isSelected ? 1.1 : 1.0, duration: const Duration(milliseconds: 200), child: Icon(isSelected ? item.activeIcon : item.icon, color: isSelected ? primaryRed : mediumGray, size: 24)),
                      AnimatedContainer(duration: const Duration(milliseconds: 300), width: isSelected ? null : 0, child: isSelected ? Padding(padding: const EdgeInsets.only(left: 8), child: Text(item.label, style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w600, color: primaryRed))) : const SizedBox.shrink()),
                    ],
                  ),
                ),
              );
            }).toList(),
      ),
    );
  }
}
