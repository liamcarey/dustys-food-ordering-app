import 'package:flutter/material.dart';

void main() {
  runApp(const DustysApp());
}

class DustysApp extends StatelessWidget {
  const DustysApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: "Dusty's",
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        scaffoldBackgroundColor: const Color(0xFFFFF8ED),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFB7472A),
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFFB7472A),
          foregroundColor: Colors.white,
        ),
      ),
      home: const HomeScreen(),
    );
  }
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Dusty's Mexican Kitchen"),
        centerTitle: true,
      ),
      body: const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.restaurant_menu,
              size: 90,
              color: Color(0xFFB7472A),
            ),
            SizedBox(height: 20),
            Text(
              "Welcome to Dusty's!",
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 10),
            Text(
              "Fresh Mexican Food",
              style: TextStyle(fontSize: 18),
            ),
          ],
        ),
      ),
    );
  }
}