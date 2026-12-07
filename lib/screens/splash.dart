import 'package:flutter/material.dart';
import '../services/session.dart';
import 'login.dart';
import 'user/catalog.dart';
import 'admin/dashboard.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _route();
  }

  Future<void> _route() async {
    await Future.delayed(const Duration(seconds: 1));
    final token = await Session.token();
    final role = await Session.role();
    Widget next = const LoginScreen();
    if (token != null)
      next = role == 'admin' ? const AdminDashboard() : const CatalogScreen();
    if (!mounted) return;
    Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => next));
  }

  @override
  Widget build(BuildContext context) => const Scaffold(
    body: Center(child: Icon(Icons.eco, size: 72, color: Color(0xFF047857))),
  );
}
