import 'package:flutter/material.dart';
import 'package:mobile_3/theme.dart';

void main() {
  runApp(const MomsKitchenApp());
}

/// Root widget: sets the app title and applies the Mom's Kitchen theme.
class MomsKitchenApp extends StatelessWidget {
  const MomsKitchenApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: "Mom's Kitchen",
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(),
      home: const HomePlaceholder(),
    );
  }
}

/// Temporary home screen for commit 1.
class HomePlaceholder extends StatelessWidget {
  const HomePlaceholder({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Mom's Kitchen")),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: const [
            Icon(Icons.soup_kitchen, size: 96, color: AppColors.brickRed),
            SizedBox(height: 16),
            Text(
              "Mom's Kitchen",
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 8),
            Text('Home-style comfort food, budgeted by the day.'),
          ],
        ),
      ),
    );
  }
}