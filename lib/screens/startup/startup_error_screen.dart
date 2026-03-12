import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../Constants.dart';
import '../../startup/app_bootstrap.dart';
import '../homescreen/homescreen.dart';
import '../intro/city_intro_screen.dart';
import 'package:get_storage/get_storage.dart';

class StartupErrorScreen extends StatefulWidget {
  final String message;

  const StartupErrorScreen({super.key, required this.message});

  @override
  State<StartupErrorScreen> createState() => _StartupErrorScreenState();
}

class _StartupErrorScreenState extends State<StartupErrorScreen> {
  bool _loading = false;

  Future<void> _retry() async {
    setState(() => _loading = true);
    final result = await AppBootstrap.initialize();
    if (!mounted) return;

    if (!result.ok) {
      setState(() => _loading = false);
      return;
    }

    final box = GetStorage();
    final hasCity = box.read("nameOfCity") != null;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => hasCity ? HomeScreen() : const CityIntroScreen()),
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: appBarColor,
      body: Stack(
        children: [
          Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.wifi_off_rounded, size: 80, color: Colors.white.withOpacity(.9)),
                  const SizedBox(height: 16),
                  Text(
                    widget.message,
                    textAlign: TextAlign.center,
                    style: GoogleFonts.alata(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 16),
                  OutlinedButton(
                    style: OutlinedButton.styleFrom(backgroundColor: Colors.white),
                    onPressed: _loading ? null : _retry,
                    child: Text("Yenilə", style: TextStyle(color: appBarColor)),
                  ),
                ],
              ),
            ),
          ),
          if (_loading)
            Positioned.fill(
              child: ColoredBox(
                color: Colors.black.withOpacity(.25),
                child: const Center(child: CircularProgressIndicator(color: Colors.white)),
              ),
            ),
        ],
      ),
    );
  }
}

