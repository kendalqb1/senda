// Senda — Splash con logo animado (sendero + hoja de cafeto).
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:senda/features/auth/auth_gate.dart';
import 'package:senda/theme/app_tokens.dart';
import 'package:senda/theme/app_typography.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 1900), () {
      if (!mounted) return;
      Navigator.of(context).pushReplacement(PageRouteBuilder(
        transitionDuration: Motion.slow,
        pageBuilder: (_, a, __) =>
            FadeTransition(opacity: a, child: const AuthGate()),
      ));
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [SendaColors.forest700, SendaColors.forest900],
          ),
        ),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Símbolo: hoja de cafeto sobre un sendero.
              const _Logo()
                  .animate()
                  .scale(
                      begin: const Offset(0.7, 0.7),
                      end: const Offset(1, 1),
                      duration: Motion.slow,
                      curve: Curves.easeOutBack)
                  .fadeIn(duration: Motion.base),
              const SizedBox(height: Space.s5),
              Text('SENDA',
                      style: AppType.display.copyWith(
                          color: SendaColors.paper0, letterSpacing: 2))
                  .animate(delay: 350.ms)
                  .fadeIn(duration: Motion.base)
                  .slideY(begin: 0.4, end: 0, curve: Motion.standard),
              const SizedBox(height: Space.s1),
              Text('sabor de altura',
                      style: AppType.body.copyWith(
                          color: SendaColors.forest100, letterSpacing: 4))
                  .animate(delay: 600.ms)
                  .fadeIn(duration: Motion.base),
            ],
          ),
        ),
      ),
    );
  }
}

class _Logo extends StatelessWidget {
  const _Logo();
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 96,
      height: 96,
      decoration: BoxDecoration(
        color: SendaColors.paper0.withValues(alpha: 0.08),
        borderRadius: Radii.brXxl,
        border: Border.all(color: SendaColors.forest100.withValues(alpha: 0.3)),
      ),
      child: const Icon(Icons.eco_rounded,
          size: 52, color: SendaColors.paper0),
    );
  }
}
