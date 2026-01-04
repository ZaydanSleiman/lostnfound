import 'package:flutter/material.dart';
import 'report_item.dart';
import 'item_list.dart';

void main() {
  runApp(LostFoundApp());
}

class LostFoundApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Lost & Found Campus',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: ReportItemPage(), 
    );
  }
}
