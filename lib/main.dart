import 'package:flutter/material.dart';
import 'package:countries/theme.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Countries',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.system,
      home: const MainScreen(),
    );
  }
}

class MainScreen extends StatelessWidget {
  const MainScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Countries",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      bottomNavigationBar: NavigationBar(
        indicatorColor: Colors.transparent,
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.home_outlined),
            label: "Home",
            selectedIcon: Icon(Icons.home,
                color: isDark ? Colors.white : Colors.black),
          ),
          NavigationDestination(
            icon: const Icon(Icons.favorite_outline),
            label: "Favorite",
            selectedIcon: Icon(Icons.favorite,
                color: isDark ? Colors.white : Colors.black),
          ),
        ],
      ),
    );
  }
}
