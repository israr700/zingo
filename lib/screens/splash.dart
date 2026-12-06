import 'dart:async';
import 'package:flutter/material.dart';
import '../kit/kit.dart';
import '../kit/video.dart';
import 'onboarding.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  bool brand = false;
  bool gone = false;
  Timer? t1, t2;

  @override
  void initState() {
    super.initState();
    t1 = Timer(const Duration(milliseconds: 3300), () {
      if (mounted) setState(() => brand = true);
    });
    t2 = Timer(const Duration(milliseconds: 8000), _next);
  }

  void _next() {
    if (gone || !mounted) return;
    gone = true;
    goReplace(context, const OnboardingScreen());
  }

  @override
  void dispose() {
    t1?.cancel();
    t2?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFE4E0D6),
      body: Stack(children: [
        Positioned.fill(
          child: VideoBox(
            asset: Img.vSplash,
            loop: false,
            onEnd: () => Future.delayed(const Duration(milliseconds: 500), _next),
            fallback: Center(child: Floaty(child: Image.asset(Img.iconCustomer, width: 130))),
          ),
        ),
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          height: 300,
          child: IgnorePointer(
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [const Color(0xFFE9E7DE).withValues(alpha: 0), const Color(0xFFE9E7DE)]),
              ),
            ),
          ),
        ),
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          child: SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.only(bottom: 22),
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                AnimatedOpacity(
                  duration: const Duration(milliseconds: 700),
                  opacity: brand ? 1.0 : 0.0,
                  child: AnimatedSlide(
                    duration: const Duration(milliseconds: 700),
                    curve: Curves.easeOutCubic,
                    offset: brand ? Offset.zero : const Offset(0, .4),
                    child: Column(mainAxisSize: MainAxisSize.min, children: [
                      ShaderMask(
                        shaderCallback: (r) => Z.grad.createShader(r),
                        child: Text('Zingo', style: Z.h(54, color: Colors.white, w: FontWeight.w800)),
                      ),
                      const SizedBox(height: 4),
                      Text('Food you love, delivered in a zing', style: Z.t(15, color: Z.ink2, w: FontWeight.w500)),
                    ]),
                  ),
                ),
                const SizedBox(height: 34),
                Text.rich(
                  TextSpan(text: 'Developed by ', style: Z.t(12.5, color: Z.sub), children: [TextSpan(text: 'Israr', style: Z.h(12.5, w: FontWeight.w700))]),
                  textAlign: TextAlign.center,
                ),
              ]),
            ),
          ),
        ),
      ]),
    );
  }
}
