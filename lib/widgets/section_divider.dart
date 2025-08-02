 import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

Widget buildSectionDivider(String title) {
    return Row(
      children: [
        const Expanded(
          child: Divider(
            color: Colors.grey,
            thickness: 0.5,
            endIndent: 10,
          ),
        ),
        Text(
          title,
          style: TextStyle(fontSize: 16.sp, letterSpacing: 5, color: Colors.black38, fontWeight: FontWeight.w600),
        ),
        const Expanded(
          child: Divider(
            color: Colors.grey,
            thickness: 0.5,
            indent: 10,
          ),
        ),
      ],
    );
  }