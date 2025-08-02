import 'package:cached_network_image/cached_network_image.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:foodex_shop/constants/colors.dart';
import 'package:foodex_shop/widgets/event_details.dart';

final db = FirebaseFirestore.instance;
final storageRef = FirebaseStorage.instance.ref();

// Industrial Theme Colors

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _UploadfoodState();
}

class _UploadfoodState extends State<HomeScreen> with TickerProviderStateMixin {
  // User data
  String account = "";
  String shopnumber = "";
  String shopname = "";
  String address = "";
  String accountType = "";
  String userid = "";
  String areaName = "";
  String? lat;
  String? long;
  String? category;

  // Order state
  List<Map<String, dynamic>> allOrders = [];
  bool isLoading = true;
  Future<List>? dataFuture;

  AnimationController? _fadeController;
  AnimationController? _slideController;
  Animation<double>? _fadeAnimation;
  Animation<Offset>? _slideAnimation;

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(duration: const Duration(milliseconds: 800), vsync: this);
    _slideController = AnimationController(duration: const Duration(milliseconds: 600), vsync: this);

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(CurvedAnimation(parent: _fadeController!, curve: Curves.easeInOut));
    _slideAnimation = Tween<Offset>(begin: const Offset(0, 0.3), end: Offset.zero).animate(CurvedAnimation(parent: _slideController!, curve: Curves.easeOutCubic));

    dataFuture = loadData();
    _fadeController!.forward();
    _slideController!.forward();
  }

  @override
  void dispose() {
    _fadeController?.dispose();
    _slideController?.dispose();
    super.dispose();
  }

  Future<List> loadData() async {
    // Load user data
    if (!mounted) return [];
    final docRef = db.collection("user").doc(FirebaseAuth.instance.currentUser!.uid);
    try {
      final doc = await docRef.get();
      if (doc.exists) {
        final data = doc.data() as Map<String, dynamic>;
        setState(() {
          account = data["account"] ?? "";
          shopnumber = data["shopnumber"] ?? "";
          shopname = data["shopname"] ?? "";
          address = data["address"] ?? "";
          accountType = data["accountType"] ?? "";
          userid = data["uid"] ?? "";
          areaName = data["area"] ?? "";
          lat = data["lat"];
          long = data["long"];
          category = data["category"];
        });
      }
    } catch (e) {
      print("Error getting user document: $e");
    }

    // Load food items
    try {
      final restaurant = await db.collection(areaName).doc(userid).get();
      if (restaurant.exists) {
        final foodItemsSet = restaurant["fooditems"];
        setState(() {
          allOrders = List<Map<String, dynamic>>.from(foodItemsSet);
        });
        return allOrders;
      }
      return [];
    } catch (e) {
      print("Error getting restaurant data: $e");
      return [];
    }
  }

  void _deleteFoodItem(Map<String, dynamic> itemToDelete, String imageURL) async {
    // Show confirmation dialog
    bool? confirm = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: cardBg,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Text('Confirm Deletion', style: TextStyle(fontWeight: FontWeight.bold, color: darkGray)),
          content: const Text('Are you sure you want to delete this item? This action cannot be undone.', style: TextStyle(color: mediumGray)),
          actions: [TextButton(onPressed: () => Navigator.of(context).pop(false), child: Text('Cancel', style: TextStyle(color: mediumGray))), ElevatedButton(onPressed: () => Navigator.of(context).pop(true), style: ElevatedButton.styleFrom(backgroundColor: primaryRed, foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))), child: const Text('Delete'))],
        );
      },
    );

    if (confirm != true) return;

    try {
      // Show loading indicator
      showDialog(context: context, barrierDismissible: false, builder: (context) => const Center(child: CircularProgressIndicator(color: primaryRed)));


      // Remove the specific item from the fooditems array
      await db.collection(areaName).doc(userid).update({
        'fooditems': FieldValue.arrayRemove([itemToDelete]),
      });
      if (imageURL.isNotEmpty && (imageURL.startsWith('https://') || imageURL.startsWith('gs://'))) {
        final ref = FirebaseStorage.instance.refFromURL(imageURL);
        await ref.delete();
      }

      // Update the local state
      setState(() {
        allOrders.removeWhere((item) => item['itemDescription'] == itemToDelete['itemDescription'] && item['dateofproduce'] == itemToDelete['dateofproduce'] && item['shopprice'] == itemToDelete['shopprice']);
      });

      Navigator.of(context).pop(); // Close loading dialog

      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: const Row(children: [Icon(Icons.check_circle, color: Colors.white), SizedBox(width: 8), Text('Item deleted successfully')]), backgroundColor: Colors.green, behavior: SnackBarBehavior.floating, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))));
    } catch (e) {
      Navigator.of(context).pop(); // Close loading dialog
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Row(children: [const Icon(Icons.error, color: Colors.white), const SizedBox(width: 8), Expanded(child: Text('Failed to delete item: $e'))]), backgroundColor: primaryRed, behavior: SnackBarBehavior.floating, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: lightGray,
      appBar: AppBar(elevation: 0, backgroundColor: Colors.white, surfaceTintColor: Colors.white, title: Text('Dashboard', style: TextStyle(color: darkGray, fontWeight: FontWeight.bold, fontSize: 24.sp)), bottom: PreferredSize(preferredSize: const Size.fromHeight(1), child: Container(height: 1, color: Colors.grey.shade200))),
      floatingActionButton: Container(
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(16), gradient: const LinearGradient(colors: [primaryRed, darkRed], begin: Alignment.topLeft, end: Alignment.bottomRight), boxShadow: [BoxShadow(color: primaryRed.withOpacity(0.3), blurRadius: 12, offset: const Offset(0, 6))]),
        child: FloatingActionButton.extended(
          onPressed: () async {
            final result = await Navigator.of(context).push(
              PageRouteBuilder(
                pageBuilder: (context, animation, secondaryAnimation) => event_details(shopname: shopname, shopnumber: shopnumber, address: address, userid: userid, lat: lat!, long: long!, area: areaName, category: category!),
                transitionsBuilder: (context, animation, secondaryAnimation, child) {
                  return SlideTransition(position: Tween<Offset>(begin: const Offset(1.0, 0.0), end: Offset.zero).animate(animation), child: child);
                },
              ),
            );

            if (result == true) {
              await loadData();
            }
          },
          backgroundColor: Colors.transparent,
          foregroundColor: Colors.white,
          elevation: 0,
          label: const Text('Add Item', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          icon: const Icon(Icons.add, size: 24),
        ),
      ),
      body:
          _fadeAnimation != null
              ? FadeTransition(
                opacity: _fadeAnimation!,
                child: SlideTransition(
                  position: _slideAnimation!,
                  child: Column(
                    children: [
                      // Section Header
                      Container(
                        width: double.infinity,
                        margin: EdgeInsets.symmetric(horizontal: 16.w),
                        padding: EdgeInsets.symmetric(vertical: 16.h, horizontal: 20.w),
                        decoration: BoxDecoration(gradient: const LinearGradient(colors: [primaryRed, darkRed], begin: Alignment.centerLeft, end: Alignment.centerRight), borderRadius: BorderRadius.circular(12), boxShadow: [BoxShadow(color: primaryRed.withOpacity(0.2), blurRadius: 8, offset: const Offset(0, 4))]),
                        child: Row(
                          children: [
                            const Icon(Icons.inventory_2, color: Colors.white, size: 24),
                            const SizedBox(width: 12),
                            Text('Inventory Management', style: TextStyle(color: Colors.white, fontSize: 18.sp, fontWeight: FontWeight.bold)),
                            const Spacer(),
                            Container(padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6), decoration: BoxDecoration(color: Colors.white.withOpacity(0.2), borderRadius: BorderRadius.circular(20)), child: Text('${allOrders.length} Items', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 12))),
                          ],
                        ),
                      ),

                      SizedBox(height: 16.h),

                      // Orders List
                      Expanded(
                        child: FutureBuilder(
                          future: dataFuture,
                          builder: (context, snapshot) {
                            if (snapshot.connectionState == ConnectionState.waiting) {
                              return const Center(child: CircularProgressIndicator(color: primaryRed, strokeWidth: 3));
                            } else if (snapshot.hasError) {
                              return Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [Icon(Icons.error_outline, size: 64, color: Colors.grey.shade400), const SizedBox(height: 16), Text('Something went wrong', style: TextStyle(fontSize: 18, color: Colors.grey.shade600, fontWeight: FontWeight.w500)), const SizedBox(height: 8), Text('Error: ${snapshot.error}', style: TextStyle(color: Colors.grey.shade500), textAlign: TextAlign.center)]));
                            } else {
                              return _buildOrdersList();
                            }
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              )
              : const Center(child: CircularProgressIndicator(color: primaryRed)),
    );
  }

  Widget _buildOrdersList() {
    return RefreshIndicator(
      color: primaryRed,
      onRefresh: () async {
        await loadData();
      },
      child:
          allOrders.isEmpty
              ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.inventory_2_outlined, size: 80, color: Colors.grey.shade300),
                    const SizedBox(height: 24),
                    Text('No Items Available', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.grey.shade400)),
                    const SizedBox(height: 12),
                    Text('Start by adding your first item to the inventory', style: TextStyle(fontSize: 16, color: Colors.grey.shade500), textAlign: TextAlign.center),
                    const SizedBox(height: 32),
                    ElevatedButton.icon(
                      onPressed: () async {
                        final result = await Navigator.of(context).push(MaterialPageRoute(builder: (context) => event_details(shopname: shopname, shopnumber: shopnumber, address: address, userid: userid, lat: lat!, long: long!, area: areaName, category: category!)));
                        if (result == true) {
                          await loadData();
                        }
                      },
                      style: ElevatedButton.styleFrom(backgroundColor: primaryRed, foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                      icon: const Icon(Icons.add),
                      label: const Text('Add First Item', style: TextStyle(fontWeight: FontWeight.w600)),
                    ),
                  ],
                ),
              )
              : ListView.builder(
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
                itemCount: allOrders.length,
                itemBuilder: (context, index) {
                  final item = allOrders[index];
                  return TweenAnimationBuilder(
                    duration: Duration(milliseconds: 300 + (index * 100)),
                    tween: Tween<double>(begin: 0, end: 1),
                    builder: (context, double value, child) {
                      return Transform.translate(offset: Offset(0, 50 * (1 - value)), child: Opacity(opacity: value, child: FoodItemCard(imageUrl: item["imageFileURL"], itemName: item["itemDescription"], dateOfProduce: item["dateofproduce"], quantity: item["quantity"], price: item["shopprice"], onDelete: () => _deleteFoodItem(item, item["imageFileURL"]))));
                    },
                  );
                },
              ),
    );
  }
}

class FoodItemCard extends StatelessWidget {
  final String imageUrl;
  final String itemName;
  final String dateOfProduce;
  final int quantity;
  final int price;
  final VoidCallback onDelete;

  const FoodItemCard({super.key, required this.imageUrl, required this.itemName, required this.dateOfProduce, required this.quantity, required this.price, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 12, offset: const Offset(0, 4))]),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Stack(
          children: [
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Image container
                  Container(
                    width: 90,
                    height: 90,
                    decoration: BoxDecoration(borderRadius: BorderRadius.circular(12), color: lightGray),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child:
                          (imageUrl != null && imageUrl.isNotEmpty)
                              ? CachedNetworkImage(imageUrl: imageUrl, fit: BoxFit.cover, placeholder: (context, url) => Container(color: lightGray, child: const Center(child: CircularProgressIndicator(color: primaryRed, strokeWidth: 2))), errorWidget: (context, url, error) => Container(color: lightGray, child: const Icon(Icons.restaurant, color: mediumGray, size: 32)))
                              : Container(color: lightGray, child: const Icon(Icons.restaurant, color: mediumGray, size: 32)),
                    ),
                  ),

                  const SizedBox(width: 16),

                  // Content
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(itemName, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: darkGray), maxLines: 2, overflow: TextOverflow.ellipsis),

                        const SizedBox(height: 12),

                        // Date and Quantity row
                        Row(children: [_buildInfoChip(Icons.calendar_today, dateOfProduce, Colors.blue.shade600), const SizedBox(width: 12), _buildInfoChip(Icons.inventory, '$quantity pcs', Colors.green.shade600)]),

                        const SizedBox(height: 12),

                        // Price
                        Container(padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8), decoration: BoxDecoration(gradient: const LinearGradient(colors: [primaryRed, darkRed], begin: Alignment.centerLeft, end: Alignment.centerRight), borderRadius: BorderRadius.circular(8)), child: Text('₹$price', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16))),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // Delete button
            Positioned(top: 8, right: 8, child: Container(decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(8), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 4, offset: const Offset(0, 2))]), child: IconButton(onPressed: onDelete, icon: Icon(Icons.delete_outline, color: primaryRed, size: 20), constraints: const BoxConstraints(minWidth: 36, minHeight: 36), padding: EdgeInsets.zero))),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoChip(IconData icon, String text, Color color) {
    return Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4), decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(6), border: Border.all(color: color.withOpacity(0.3))), child: Row(mainAxisSize: MainAxisSize.min, children: [Icon(icon, size: 14, color: color), const SizedBox(width: 4), Text(text, style: TextStyle(fontSize: 12, color: color, fontWeight: FontWeight.w600))]));
  }
}
