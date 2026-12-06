import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../kit/kit.dart';
import '../kit/video.dart';
import 'auth.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});
  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> with SingleTickerProviderStateMixin {
  final pc = PageController();
  int page = 0;
  late final AnimationController orbit = AnimationController(vsync: this, duration: const Duration(seconds: 9))..repeat();

  static const titles = ['Crave it.\nTap it. Love it.', 'Hot food,\nfast like a zing', 'Pay your way,\n100% secure'];
  static const subs = [
    'Thousands of restaurants and home chefs near you, all in one beautiful app.',
    'Live tracking from the kitchen to your door. Average delivery in 24 minutes.',
    'Cards, wallet, Apple Pay or cash. Every payment is protected and encrypted.',
  ];
  static const bgs = [Color(0xFFE6F7EC), Color(0xFFFFF6D6), Color(0xFFE6EFFF)];

  @override
  void dispose() {
    pc.dispose();
    orbit.dispose();
    super.dispose();
  }

  void next() {
    if (page < 2) {
      pc.nextPage(duration: const Duration(milliseconds: 600), curve: Curves.easeOutCubic);
    } else {
      goReplace(context, const LoginScreen());
    }
  }

  Widget art(int i) {
    if (i == 0) {
      return Stack(alignment: Alignment.center, clipBehavior: Clip.none, children: [
        Container(
          width: 250,
          height: 340,
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(40), boxShadow: Z.shadow(.18, 40, 20), border: Border.all(color: Colors.white, width: 6)),
          clipBehavior: Clip.antiAlias,
          child: VideoBox(asset: Img.vRide, fallback: Container(color: const Color(0xFFF2E9D2), child: Image.asset(Img.hero))),
        ),
        Positioned(right: -36, bottom: -20, child: Floaty(amp: 10, rotate: .08, child: Image.asset(Img.obOrder, width: 150))),
        Positioned(left: -30, top: 30, child: Floaty(ms: 3000, child: _bubble(Icons.local_fire_department_rounded, '2.4k', 'orders today', Z.orange))),
      ]);
    }
    final img = i == 1 ? Img.obFast : Img.obPay;
    final icons = i == 1 ? [Img.catBurger, Img.catPizza, Img.catSushi, Img.catShake] : [Img.rwCoins, Img.rwWallet, Img.docShield, Img.rwGift];
    return AnimatedBuilder(
      animation: orbit,
      builder: (_, __) => Stack(alignment: Alignment.center, children: [
        Container(width: 280, height: 280, decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: Colors.white, width: 2))),
        Container(width: 200, height: 200, decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.white.withValues(alpha: .55))),
        for (var k = 0; k < icons.length; k++)
          Transform.translate(
            offset: Offset(math.cos(orbit.value * math.pi * 2 + k * math.pi / 2) * 140, math.sin(orbit.value * math.pi * 2 + k * math.pi / 2) * 140),
            child: Container(
              width: 58,
              height: 58,
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(color: Colors.white, shape: BoxShape.circle, boxShadow: Z.shadow(.1, 14, 6)),
              child: Image.asset(icons[k]),
            ),
          ),
        Floaty(amp: 12, child: Image.asset(img, width: 230)),
      ]),
    );
  }

  Widget _bubble(IconData ic, String a, String b, Color c) => Container(
        padding: const EdgeInsets.fromLTRB(10, 10, 14, 10),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18), boxShadow: Z.shadow(.12, 20, 8)),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          IconTile(ic, color: c, size: 34),
          const SizedBox(width: 8),
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(a, style: Z.h(15)), Text(b, style: Z.t(11))]),
        ]),
      );

  @override
  Widget build(BuildContext context) {
    final h = MediaQuery.of(context).size.height;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 600),
      color: bgs[page],
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          child: Column(children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 12, 0),
              child: Row(children: [
                Image.asset(Img.iconCustomer, width: 36),
                const SizedBox(width: 8),
                Text('Zingo', style: Z.h(20, color: Z.greenDeep, w: FontWeight.w900)),
                const Spacer(),
                AnimatedOpacity(
                  duration: const Duration(milliseconds: 300),
                  opacity: page < 2 ? 1.0 : 0.0,
                  child: TextButton(onPressed: () => goReplace(context, const LoginScreen()), child: Text('Skip', style: Z.h(14, color: Z.sub, w: FontWeight.w700))),
                ),
              ]),
            ),
            SizedBox(
              height: h * .47,
              child: PageView.builder(
                controller: pc,
                itemCount: 3,
                onPageChanged: (p) => setState(() => page = p),
                itemBuilder: (_, i) => AnimatedBuilder(
                  animation: pc,
                  builder: (_, child) {
                    double d = 0;
                    if (pc.hasClients && pc.position.haveDimensions) d = (pc.page ?? 0) - i;
                    return Opacity(
                      opacity: (1 - d.abs() * .8).clamp(0.0, 1.0).toDouble(),
                      child: Transform.translate(offset: Offset(-d * 90, 0), child: Transform.scale(scale: 1 - d.abs() * .15, child: child)),
                    );
                  },
                  child: Center(child: art(i)),
                ),
              ),
            ),
            const Spacer(),
            Container(
              margin: const EdgeInsets.fromLTRB(14, 0, 14, 14),
              padding: const EdgeInsets.fromLTRB(24, 26, 24, 22),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(34), boxShadow: Z.shadow(.08, 30, 12)),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 450),
                  transitionBuilder: (c, a) => FadeTransition(opacity: a, child: SlideTransition(position: Tween(begin: const Offset(0, .25), end: Offset.zero).animate(a), child: c)),
                  child: Column(
                    key: ValueKey(page),
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(titles[page], style: Z.h(30, w: FontWeight.w900)),
                      const SizedBox(height: 12),
                      Text(subs[page], style: Z.t(15, height: 1.45)),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                Row(children: [
                  for (var i = 0; i < 3; i++)
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 380),
                      curve: Curves.easeOutBack,
                      margin: const EdgeInsets.only(right: 6),
                      width: i == page ? 30 : 9,
                      height: 9,
                      decoration: BoxDecoration(color: i == page ? Z.green : Z.line, borderRadius: BorderRadius.circular(9)),
                    ),
                  const Spacer(),
                  Tap(
                    onTap: next,
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 400),
                      curve: Curves.easeOutCubic,
                      height: 62,
                      width: page == 2 ? 190 : 62,
                      decoration: BoxDecoration(gradient: Z.grad, borderRadius: BorderRadius.circular(22), boxShadow: Z.glow(Z.green, .4)),
                      child: Center(
                        child: page == 2
                            ? FittedBox(fit: BoxFit.scaleDown, child: Padding(padding: const EdgeInsets.symmetric(horizontal: 12), child: Row(mainAxisSize: MainAxisSize.min, children: [Text('Get started', style: Z.h(16, color: Colors.white)), const SizedBox(width: 8), const Icon(Icons.arrow_forward_rounded, color: Colors.white)])))
                            : const Icon(Icons.arrow_forward_rounded, color: Colors.white, size: 26),
                      ),
                    ),
                  ),
                ]),
              ]),
            ),
          ]),
        ),
      ),
    );
  }
}
