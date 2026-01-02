import 'package:flutter/material.dart';
import 'package:google_book/screens/book_list.dart';

class HomeActivity extends StatefulWidget {
  const HomeActivity({super.key});

  @override
  State<HomeActivity> createState() => _HomeActivityState();
}

class _HomeActivityState extends State<HomeActivity> {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(home: Books());
  }
}
