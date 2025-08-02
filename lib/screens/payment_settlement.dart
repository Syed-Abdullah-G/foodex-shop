import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class PaymentSettlement extends StatefulWidget {
  const PaymentSettlement({super.key});

  @override
  State<PaymentSettlement> createState() => _PaymentSettlementState();
}

class _PaymentSettlementState extends State<PaymentSettlement> {
  final db = FirebaseFirestore.instance;
  final userid = FirebaseAuth.instance.currentUser!.uid;

  List<Map<String, dynamic>> payments = [];

  Future<void> loadSettlementList() async {
    final docRef = FirebaseFirestore.instance.collection("merchant_settlement").doc(userid);

    final docSnapshot = await docRef.get();

    if (docSnapshot.exists) {
      final data = docSnapshot.data();
      final settlements = List<Map<String, dynamic>>.from(data?['settlements'] ?? []);

      setState(() {
        payments = settlements;
        payments = payments.reversed.toList();
      });
    }
  }

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    loadSettlementList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: AppBar(
          backgroundColor: Colors.white,
        ),
        backgroundColor: Colors.white,
        resizeToAvoidBottomInset: true,
        body: ListView.builder(
          itemCount: payments.length,
          itemBuilder: (context, index) {
            final settlement = payments[index];

            return ListTile(
              title: Text("Payment ID: ${settlement['paymentId']}"),
              subtitle: Text("Amount: ₹${settlement['amount']}"),
              trailing: settlement['status'] == "unpaid"
                  ? Text("${settlement['status']}")
                  : const Icon(
                      Icons.check,
                      color: Colors.green,
                    ),
            );
          },
        ));
  }
}
