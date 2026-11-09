import 'package:device_preview/device_preview.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'screens/catalog_screen.dart';
import 'screens/login_screen.dart';
import 'theme/app_palette.dart';

void main() {
  runApp(
    DevicePreview(
      enabled: true,
      builder: (context) => const ResponsiApp(),
    ),
  );
}

class ResponsiApp extends StatelessWidget {
  const ResponsiApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Responsi UTS - N-Flix Streaming',
      locale: DevicePreview.locale(context),
      builder: DevicePreview.appBuilder,
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        textTheme: GoogleFonts.poppinsTextTheme(),
      ),
      home: const ResponsiPage(),
    );
  }
}

class ResponsiPage extends StatefulWidget {
  const ResponsiPage({super.key});

  @override
  State<ResponsiPage> createState() => _ResponsiPageState();
}

class _ResponsiPageState extends State<ResponsiPage> {
  bool _isDarkMode = true;
  bool _isLoggedIn = false;
  String _userName = 'Ali Sahat Pardomuan';
  String _userEmail = 'ali.sahat@netflix.id';

  void _toggleTheme() {
    setState(() {
      _isDarkMode = !_isDarkMode;
    });
  }

  void _handleLogin(String email, String name) {
    setState(() {
      _userEmail = email;
      _userName = name;
      _isLoggedIn = true;
    });
  }

  void _handleLogout() {
    setState(() {
      _isLoggedIn = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette(isDark: _isDarkMode);

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 350),
      child: _isLoggedIn
          ? CatalogScreen(
              key: const ValueKey('catalog_screen'),
              palette: palette,
              userName: _userName,
              userEmail: _userEmail,
              onToggleTheme: _toggleTheme,
              onLogout: _handleLogout,
            )
          : LoginScreen(
              key: const ValueKey('login_screen'),
              palette: palette,
              onToggleTheme: _toggleTheme,
              onLoginSuccess: _handleLogin,
            ),
    );
  }
}
