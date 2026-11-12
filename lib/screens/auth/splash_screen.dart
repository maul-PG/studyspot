import 'dart:async';
import 'package:flutter/material.dart';
import '../../services/session_service.dart';
import '../../widgets/logo/studyspot_logo_widget.dart';
import '../root_screen.dart';
import 'login_screen.dart';
import 'saved_session_login_screen.dart';

class _SplashColors {
  static const Color canvas = Color(0xFFF2F4F0);
  static const Color barBg = Color(0xFFE4E7E2);
  static const Color barProgress = Color(0xFF111412);
  static const Color statusText = Color(0xFF525954);
}

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  LogoStage _logoStage = LogoStage.seed;
  double _progress = 0.25;

  @override
  void initState() {
    super.initState();
    _runSplashSequence();
  }

  Future<void> _runSplashSequence() async {
    // 00A: Seed
    await Future.delayed(const Duration(milliseconds: 400));
    if (!mounted) return;
    setState(() {
      _logoStage = LogoStage.structure;
      _progress = 0.50;
    });

    // 00B: Structure
    await Future.delayed(const Duration(milliseconds: 400));
    if (!mounted) return;
    setState(() {
      _logoStage = LogoStage.signal;
      _progress = 0.75;
    });

    // 00C: Signal
    await Future.delayed(const Duration(milliseconds: 400));
    if (!mounted) return;
    setState(() {
      _logoStage = LogoStage.lockup;
      _progress = 1.0;
    });

    // 00D: Lockup & Session check
    await Future.delayed(const Duration(milliseconds: 500));
    if (!mounted) return;

    final isLoggedIn = await SessionService.isLoggedIn();
    final savedAccounts = await SessionService.getSavedAccounts();

    if (!mounted) return;

    if (isLoggedIn) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const RootScreen()),
      );
    } else if (savedAccounts.isNotEmpty) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => SavedSessionLoginScreen(initialUser: savedAccounts.first),
        ),
      );
    } else {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const LoginScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _SplashColors.canvas,
      body: SafeArea(
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              StudySpotLogo(
                stage: _logoStage,
                size: 72,
                showText: _logoStage == LogoStage.lockup,
              ),
              const SizedBox(height: 32),
              Container(
                width: 140,
                height: 3,
                decoration: BoxDecoration(
                  color: _SplashColors.barBg,
                  borderRadius: BorderRadius.circular(1.5),
                ),
                alignment: Alignment.centerLeft,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 350),
                  width: 140 * _progress,
                  height: 3,
                  decoration: BoxDecoration(
                    color: _SplashColors.barProgress,
                    borderRadius: BorderRadius.circular(1.5),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'Memeriksa sesi perangkat lokal...',
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 12,
                  fontWeight: FontWeight.w400,
                  color: _SplashColors.statusText,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
