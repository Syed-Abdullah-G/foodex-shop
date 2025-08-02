import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:foodex_shop/constants/colors.dart';
import 'package:foodex_shop/screens/contact_us.dart';
import 'package:foodex_shop/screens/login.dart';
import 'package:foodex_shop/screens/merchant_orders.dart';
import 'package:foodex_shop/screens/payment_settlement.dart';
import 'package:google_fonts/google_fonts.dart';

class MerchantProfile extends StatefulWidget {
  const MerchantProfile({super.key});

  @override
  State<MerchantProfile> createState() => _MerchantProfileState();
}

class _MerchantProfileState extends State<MerchantProfile> with TickerProviderStateMixin {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final String? _userId = FirebaseAuth.instance.currentUser?.uid;

  String _shopname = "";
  String _shopnumber = "";
  String _area = "";
  String _email = "";
  String _uid = "";
  String? _address;
  String? _lat;
  String? _long;
  bool _isLoading = true;
  bool _hasError = false;
  String _errorMessage = "";

  late Future<void> _dataFuture;
  AnimationController? _fadeController;
  AnimationController? _slideController;
  Animation<double>? _fadeAnimation;
  Animation<Offset>? _slideAnimation;

  @override
  void initState() {
    super.initState();
    _dataFuture = _loadUserData();

    // Initialize animations
    _fadeController = AnimationController(duration: const Duration(milliseconds: 800), vsync: this);
    _slideController = AnimationController(duration: const Duration(milliseconds: 600), vsync: this);

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(CurvedAnimation(parent: _fadeController!, curve: Curves.easeInOut));
    _slideAnimation = Tween<Offset>(begin: const Offset(0, 0.3), end: Offset.zero).animate(CurvedAnimation(parent: _slideController!, curve: Curves.easeOutCubic));

    _fadeController!.forward();
    _slideController!.forward();
  }

  @override
  void dispose() {
    _fadeController?.dispose();
    _slideController?.dispose();
    super.dispose();
  }

  Future<void> _loadUserData() async {
    if (_userId == null) {
      setState(() {
        _hasError = true;
        _errorMessage = "No user is currently logged in";
        _isLoading = false;
      });
      return;
    }

    try {
      final docRef = _db.collection("user").doc(_userId);
      final docSnapshot = await docRef.get();

      if (docSnapshot.exists) {
        final data = docSnapshot.data() as Map<String, dynamic>;

        if (mounted) {
          setState(() {
            _shopname = data['shopname'] ?? "";
            _shopnumber = data['shopnumber'] ?? "";
            _area = data['area'] ?? "";
            _email = data['email'] ?? "";
            _uid = data['uid'] ?? "";
            _lat = data['lat'];
            _long = data['long'];
            _address = data['address'];
            _hasError = false;
            _isLoading = false;
          });
        }
      } else {
        if (mounted) {
          setState(() {
            _hasError = true;
            _errorMessage = "User data not found";
            _isLoading = false;
          });
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _hasError = true;
          _errorMessage = "Error loading data: $e";
          _isLoading = false;
        });
      }
    }
  }

  Future<bool?> _showLogoutDialog(BuildContext context) {
    return showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20.0)),
          title: Row(children: [Container(padding: const EdgeInsets.all(8), decoration: BoxDecoration(color: primaryRed.withOpacity(0.1), borderRadius: BorderRadius.circular(10)), child: const Icon(Icons.logout_rounded, color: primaryRed, size: 24)), const SizedBox(width: 12), Text('Log Out', style: GoogleFonts.inter(fontWeight: FontWeight.w600, color: darkGray))]),
          content: Text('Are you sure you want to log out of your account?', style: GoogleFonts.inter(color: mediumGray, fontSize: 16)),
          actions: <Widget>[
            TextButton(onPressed: () => Navigator.of(context).pop(false), style: TextButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12)), child: Text('Cancel', style: GoogleFonts.inter(color: mediumGray, fontWeight: FontWeight.w500))),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: primaryRed, foregroundColor: Colors.white, elevation: 0, padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
              onPressed: () async {
                await FirebaseAuth.instance.signOut();
                Navigator.pop(context);
              },
              child: Text('Log Out', style: GoogleFonts.inter(fontWeight: FontWeight.w600)),
            ),
          ],
        );
      },
    );
  }

  void _logout(BuildContext context) async {
    final result = await _showLogoutDialog(context);

    if (result == true) {
      if (!mounted) return;
      Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (context) => const Login()));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: lightGray,
      body: SafeArea(
        child: FutureBuilder(
          future: _dataFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting && _isLoading) {
              return _buildLoadingState();
            }

            if (_hasError) {
              return _buildErrorState();
            }

            return _buildProfileContent();
          },
        ),
      ),
    );
  }

  Widget _buildLoadingState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(padding: const EdgeInsets.all(20), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 20, offset: const Offset(0, 4))]), child: const CircularProgressIndicator(valueColor: AlwaysStoppedAnimation<Color>(primaryRed), strokeWidth: 3)),
          const SizedBox(height: 24),
          Text('Loading your profile...', style: GoogleFonts.inter(fontSize: 16, color: mediumGray, fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(padding: const EdgeInsets.all(20), decoration: BoxDecoration(color: primaryRed.withOpacity(0.1), borderRadius: BorderRadius.circular(20)), child: const Icon(Icons.error_outline_rounded, size: 48, color: primaryRed)),
            const SizedBox(height: 24),
            Text('Oops! Something went wrong', style: GoogleFonts.inter(fontSize: 20, fontWeight: FontWeight.w600, color: darkGray)),
            const SizedBox(height: 8),
            Text(_errorMessage, textAlign: TextAlign.center, style: GoogleFonts.inter(fontSize: 14, color: mediumGray)),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () {
                setState(() {
                  _isLoading = true;
                  _dataFuture = _loadUserData();
                });
              },
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Try Again'),
              style: ElevatedButton.styleFrom(backgroundColor: primaryRed, foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)), elevation: 0),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileContent() {
    return FadeTransition(
      opacity: _fadeAnimation ?? const AlwaysStoppedAnimation(1.0),
      child: SlideTransition(
        position: _slideAnimation ?? const AlwaysStoppedAnimation(Offset.zero),
        child: CustomScrollView(
          slivers: [
            // Custom App Bar
            SliverAppBar(
              expandedHeight: 120.0,
              floating: false,
              pinned: true,
              backgroundColor: Colors.transparent,
              elevation: 0,
              leading: Container(),
              flexibleSpace: FlexibleSpaceBar(centerTitle: true, title: Text('Profile', style: GoogleFonts.inter(fontSize: 20, fontWeight: FontWeight.w700, color: darkGray)), background: Container(decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [primaryRed.withOpacity(0.1), Colors.transparent])))),
            ),

            // Profile Content
            SliverToBoxAdapter(child: Padding(padding: const EdgeInsets.all(20.0), child: Column(children: [_buildProfileHeader(), const SizedBox(height: 32), _buildStatsRow(), const SizedBox(height: 32), _buildMenuOptions()]))),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileHeader() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(24), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.08), blurRadius: 20, offset: const Offset(0, 4), spreadRadius: 0)]),
      child: Column(
        children: [
          // Profile Avatar
          Hero(
            tag: 'profile_avatar',
            child: Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(borderRadius: BorderRadius.circular(25), gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [primaryRed.withOpacity(0.8), darkRed]), boxShadow: [BoxShadow(color: primaryRed.withOpacity(0.3), blurRadius: 20, offset: const Offset(0, 8))]),
              child: Center(child: Text(_shopname.isNotEmpty ? _shopname.substring(0, _shopname.length >= 2 ? 2 : 1).toUpperCase() : '?', style: GoogleFonts.inter(fontSize: 36, fontWeight: FontWeight.w700, color: Colors.white))),
            ),
          ),
          const SizedBox(height: 20),

          // Shop Name
          Text(_shopname, style: GoogleFonts.inter(fontSize: 24, fontWeight: FontWeight.w700, color: darkGray), textAlign: TextAlign.center),
          const SizedBox(height: 8),

          // Email
          Container(padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8), decoration: BoxDecoration(color: lightGray, borderRadius: BorderRadius.circular(20)), child: Text(_shopnumber, style: GoogleFonts.inter(fontSize: 14, color: mediumGray, fontWeight: FontWeight.w500))),

          if (_area.isNotEmpty) ...[
            const SizedBox(height: 12),
            Row(mainAxisAlignment: MainAxisAlignment.center, children: [Icon(Icons.location_on_outlined, size: 16, color: mediumGray), const SizedBox(width: 4), Text(_area, style: GoogleFonts.inter(fontSize: 14, color: mediumGray, fontWeight: FontWeight.w500))]),
          ],
        ],
      ),
    );
  }

  Widget _buildStatsRow() {
    return Row(children: [Expanded(child: _buildStatCard(icon: Icons.store_outlined, label: 'Shop ID', value: _shopnumber.isNotEmpty ? _email : 'N/A')), const SizedBox(width: 16), Expanded(child: _buildStatCard(icon: Icons.verified_outlined, label: 'Status', value: 'Active', valueColor: Colors.green))]);
  }

  Widget _buildStatCard({required IconData icon, required String label, required String value, Color? valueColor}) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: cardBg, borderRadius: BorderRadius.circular(16), border: Border.all(color: Colors.grey.withOpacity(0.1), width: 1)),
      child: Column(children: [Icon(icon, size: 24, color: primaryRed), const SizedBox(height: 12), Text(label, style: GoogleFonts.inter(fontSize: 12, color: mediumGray, fontWeight: FontWeight.w500)), const SizedBox(height: 4), Text(value, style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w600, color: valueColor ?? darkGray))]),
    );
  }

  Widget _buildMenuOptions() {
    final options = [
      MenuOption(icon: Icons.receipt_long_outlined, title: 'Orders', subtitle: 'View and manage your orders', page: const merchantOrders()),
      MenuOption(icon: Icons.payment_outlined, title: 'Payment Settlements', subtitle: 'Track your earnings and payouts', page: const PaymentSettlement()),
      MenuOption(icon: Icons.support_agent_outlined, title: 'Contact Us', subtitle: 'Get help and support', page: const ContactUsPage()),
      MenuOption(icon: Icons.logout_rounded, title: 'Log Out', subtitle: 'Sign out of your account', isLogout: true),
    ];

    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('Menu', style: GoogleFonts.inter(fontSize: 20, fontWeight: FontWeight.w700, color: darkGray)), const SizedBox(height: 16), ...options.map((option) => _buildMenuTile(option))]);
  }

  Widget _buildMenuTile(MenuOption option) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 10, offset: const Offset(0, 2))]),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () {
            if (option.isLogout) {
              _logout(context);
            } else if (option.page != null) {
              Navigator.push(context, MaterialPageRoute(builder: (context) => option.page!));
            }
          },
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Container(padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: option.isLogout ? primaryRed.withOpacity(0.1) : primaryRed.withOpacity(0.1), borderRadius: BorderRadius.circular(12)), child: Icon(option.icon, size: 24, color: option.isLogout ? primaryRed : primaryRed)),
                const SizedBox(width: 16),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(option.title, style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w600, color: darkGray)), const SizedBox(height: 4), Text(option.subtitle, style: GoogleFonts.inter(fontSize: 13, color: mediumGray))])),
                const SizedBox(width: 12),
                Icon(Icons.arrow_forward_ios_rounded, size: 16, color: mediumGray.withOpacity(0.6)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class MenuOption {
  final IconData icon;
  final String title;
  final String subtitle;
  final Widget? page;
  final bool isLogout;

  MenuOption({required this.icon, required this.title, required this.subtitle, this.page, this.isLogout = false});
}
