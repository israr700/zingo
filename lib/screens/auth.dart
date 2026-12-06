import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../kit/kit.dart';
import '../data.dart';
import 'shell.dart';

const _countries = [
  ['🇺🇸', 'United States', '+1'], ['🇬🇧', 'United Kingdom', '+44'], ['🇦🇪', 'UAE', '+971'], ['🇸🇦', 'Saudi Arabia', '+966'], ['🇵🇰', 'Pakistan', '+92'],
  ['🇮🇳', 'India', '+91'], ['🇳🇵', 'Nepal', '+977'], ['🇨🇦', 'Canada', '+1'], ['🇩🇪', 'Germany', '+49'], ['🇹🇷', 'Turkey', '+90'], ['🇪🇸', 'Spain', '+34'], ['🇭🇳', 'Honduras', '+504'],
];

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final phone = TextEditingController();
  int country = 0;
  bool agree = true;
  bool shake = false;

  @override
  void dispose() {
    phone.dispose();
    super.dispose();
  }

  void pickCountry() async {
    final r = await sheet<int>(
      context,
      ListView(shrinkWrap: true, padding: const EdgeInsets.fromLTRB(20, 14, 20, 20), children: [
        Text('Choose country', style: Z.h(20)),
        const SizedBox(height: 12),
        for (var i = 0; i < _countries.length; i++)
          Tap(
            onTap: () => Navigator.pop(context, i),
            child: Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(color: i == country ? Z.greenSoft : Colors.white, borderRadius: BorderRadius.circular(16)),
              child: Row(children: [
                Text(_countries[i][0], style: const TextStyle(fontSize: 22)),
                const SizedBox(width: 12),
                Expanded(child: Text(_countries[i][1], style: Z.h(15, w: FontWeight.w700))),
                Text(_countries[i][2], style: Z.t(14, color: Z.sub, w: FontWeight.w700)),
                if (i == country) ...[const SizedBox(width: 8), const Icon(Icons.check_circle_rounded, color: Z.green, size: 20)],
              ]),
            ),
          ),
      ]),
    );
    if (r != null) setState(() => country = r);
  }

  void cont() {
    if (phone.text.replaceAll(' ', '').length < 7) {
      setState(() => shake = true);
      HapticFeedback.heavyImpact();
      Future.delayed(const Duration(milliseconds: 450), () {
        if (mounted) setState(() => shake = false);
      });
      toast(context, 'Please enter a valid phone number', icon: Icons.error_rounded, color: Z.red);
      return;
    }
    FocusScope.of(context).unfocus();
    go(context, OtpScreen(phone: '${_countries[country][2]} ${phone.text}'));
  }

  Widget social(String label, Widget icon, VoidCallback f) => Expanded(
        child: Tap(
          onTap: f,
          child: Container(
            height: 54,
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18), border: Border.all(color: Z.line, width: 1.3)),
            child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [icon, const SizedBox(width: 8), Text(label, style: Z.h(14, w: FontWeight.w700))]),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.of(context).padding.top;
    return Scaffold(
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Column(children: [
          Stack(clipBehavior: Clip.none, children: [
            ClipPath(
              clipper: _WaveClip(),
              child: Container(
                height: 330 + top,
                width: double.infinity,
                decoration: const BoxDecoration(gradient: Z.grad),
                child: Stack(children: [
                  Positioned(right: -60, top: -40, child: Container(width: 220, height: 220, decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.white.withValues(alpha: .08)))),
                  Positioned(left: -40, bottom: 30, child: Container(width: 140, height: 140, decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.white.withValues(alpha: .07)))),
                  Positioned(
                    left: 24,
                    top: top + 26,
                    child: Reveal(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                          decoration: BoxDecoration(color: Colors.white.withValues(alpha: .18), borderRadius: BorderRadius.circular(20)),
                          child: Text('Welcome to Zingo', style: Z.h(12.5, color: Colors.white, w: FontWeight.w700)),
                        ),
                        const SizedBox(height: 12),
                        Text('Your next meal\nis one tap away', style: Z.h(28, color: Colors.white, w: FontWeight.w900)),
                      ]),
                    ),
                  ),
                ]),
              ),
            ),
            Positioned(right: -10, top: top + 120, child: Reveal(delay: 200, dx: 60, dy: 0, child: Floaty(child: Image.asset(Img.hero, width: 230)))),
          ]),
          Padding(
            padding: const EdgeInsets.fromLTRB(22, 4, 22, 24),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Reveal(delay: 150, child: Text('Log in or sign up', style: Z.h(24))),
              const SizedBox(height: 6),
              Reveal(delay: 200, child: Text('We will send you a 4-digit verification code', style: Z.t(14))),
              const SizedBox(height: 20),
              Reveal(
                delay: 260,
                child: AnimatedSlide(
                  duration: const Duration(milliseconds: 90),
                  offset: shake ? const Offset(.03, 0) : Offset.zero,
                  child: Row(children: [
                    Tap(
                      onTap: pickCountry,
                      child: Container(
                        height: 58,
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18), border: Border.all(color: Z.line, width: 1.3)),
                        child: Row(children: [
                          Text(_countries[country][0], style: const TextStyle(fontSize: 20)),
                          const SizedBox(width: 6),
                          Text(_countries[country][2], style: Z.h(15, w: FontWeight.w700)),
                          const Icon(Icons.keyboard_arrow_down_rounded, color: Z.hint),
                        ]),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(child: ZField(hint: 'Phone number', controller: phone, keyboard: TextInputType.phone, icon: Icons.phone_iphone_rounded)),
                  ]),
                ),
              ),
              const SizedBox(height: 14),
              Reveal(
                delay: 300,
                child: Tap(
                  onTap: () => setState(() => agree = !agree),
                  child: Row(children: [
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      width: 22,
                      height: 22,
                      decoration: BoxDecoration(color: agree ? Z.green : Colors.white, borderRadius: BorderRadius.circular(7), border: Border.all(color: agree ? Z.green : Z.line, width: 1.5)),
                      child: agree ? const Icon(Icons.check_rounded, size: 16, color: Colors.white) : null,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text.rich(TextSpan(text: 'I agree to the ', style: Z.t(12.5), children: [
                        TextSpan(text: 'Terms of Service', style: Z.h(12.5, color: Z.greenDeep, w: FontWeight.w700)),
                        const TextSpan(text: ' and '),
                        TextSpan(text: 'Privacy Policy', style: Z.h(12.5, color: Z.greenDeep, w: FontWeight.w700)),
                      ])),
                    ),
                  ]),
                ),
              ),
              const SizedBox(height: 20),
              Reveal(delay: 340, child: Btn(label: 'Continue', icon: Icons.arrow_forward_rounded, onTap: agree ? cont : null)),
              const SizedBox(height: 22),
              Row(children: [const Expanded(child: Divider(color: Z.line)), Padding(padding: const EdgeInsets.symmetric(horizontal: 12), child: Text('or continue with', style: Z.t(12.5))), const Expanded(child: Divider(color: Z.line))]),
              const SizedBox(height: 16),
              Reveal(
                delay: 400,
                child: Row(children: [
                  social('Google', Container(width: 22, height: 22, decoration: const BoxDecoration(shape: BoxShape.circle, color: Color(0xFF4285F4)), child: const Center(child: Text('G', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 13)))), () => go(context, const ProfileSetupScreen())),
                  const SizedBox(width: 10),
                  social('Apple', const Icon(Icons.apple, size: 24), () => go(context, const ProfileSetupScreen())),
                  const SizedBox(width: 10),
                  social('Email', const Icon(Icons.mail_rounded, size: 21, color: Z.greenDeep), () => go(context, const ProfileSetupScreen())),
                ]),
              ),
              const SizedBox(height: 18),
              Center(
                child: TextButton(
                  onPressed: () => goRoot(context, const Shell()),
                  child: Text('Explore as a guest', style: Z.h(14, color: Z.sub, w: FontWeight.w700)),
                ),
              ),
            ]),
          ),
        ]),
      ),
    );
  }
}

class _WaveClip extends CustomClipper<Path> {
  @override
  Path getClip(Size s) => Path()
    ..lineTo(0, s.height - 60)
    ..quadraticBezierTo(s.width * .25, s.height, s.width * .55, s.height - 34)
    ..quadraticBezierTo(s.width * .82, s.height - 62, s.width, s.height - 20)
    ..lineTo(s.width, 0)
    ..close();
  @override
  bool shouldReclip(covariant CustomClipper<Path> o) => false;
}

class OtpScreen extends StatefulWidget {
  final String phone;
  const OtpScreen({super.key, required this.phone});
  @override
  State<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends State<OtpScreen> {
  String code = '';
  int sec = 30;
  bool checking = false;
  bool wrong = false;
  Timer? t;

  @override
  void initState() {
    super.initState();
    t = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      if (sec > 0) setState(() => sec--);
    });
  }

  @override
  void dispose() {
    t?.cancel();
    super.dispose();
  }

  void key(String k) {
    if (checking) return;
    HapticFeedback.selectionClick();
    setState(() {
      wrong = false;
      if (k == '<') {
        if (code.isNotEmpty) code = code.substring(0, code.length - 1);
      } else if (code.length < 4) {
        code += k;
      }
    });
    if (code.length == 4) {
      setState(() => checking = true);
      Future.delayed(const Duration(milliseconds: 1300), () {
        if (!mounted) return;
        goReplace(context, const ProfileSetupScreen());
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(children: [
          const TopBar('Verify number'),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const SizedBox(height: 8),
                Reveal(child: Center(child: Floaty(child: Image.asset(Img.docSelfie, height: 120)))),
                const SizedBox(height: 18),
                Reveal(delay: 80, child: Text('Enter the 4-digit code', style: Z.h(26))),
                const SizedBox(height: 8),
                Reveal(
                  delay: 120,
                  child: Text.rich(TextSpan(text: 'Sent by SMS to ', style: Z.t(14.5), children: [TextSpan(text: widget.phone, style: Z.h(14.5, w: FontWeight.w800))])),
                ),
                const SizedBox(height: 26),
                Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                  for (var i = 0; i < 4; i++)
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 220),
                      width: 68,
                      height: 74,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(22),
                        border: Border.all(color: wrong ? Z.red : (i == code.length ? Z.green : (i < code.length ? Z.mint : Z.line)), width: i == code.length ? 2.4 : 1.5),
                        boxShadow: i == code.length ? Z.glow(Z.green, .18) : null,
                      ),
                      child: Center(
                        child: AnimatedSwitcher(
                          duration: const Duration(milliseconds: 200),
                          transitionBuilder: (c, a) => ScaleTransition(scale: a, child: c),
                          child: Text(i < code.length ? code[i] : '', key: ValueKey('$i${i < code.length ? code[i] : ''}'), style: Z.h(30)),
                        ),
                      ),
                    ),
                ]),
                const SizedBox(height: 22),
                Center(
                  child: checking
                      ? Row(mainAxisSize: MainAxisSize.min, children: [
                          const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2.4, color: Z.green)),
                          const SizedBox(width: 10),
                          Text('Verifying...', style: Z.h(14, color: Z.greenDeep, w: FontWeight.w700)),
                        ])
                      : (sec > 0
                          ? Text('Resend code in 0:${sec.toString().padLeft(2, '0')}', style: Z.t(14))
                          : Tap(
                              onTap: () {
                                setState(() => sec = 30);
                                toast(context, 'New code sent');
                              },
                              child: Text('Resend code', style: Z.h(14, color: Z.greenDeep)),
                            )),
                ),
                const Spacer(),
                Center(child: Text('Demo: type any 4 digits', style: Z.t(12, color: Z.hint))),
                const SizedBox(height: 8),
              ]),
            ),
          ),
          Container(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
            decoration: const BoxDecoration(color: Colors.white, borderRadius: BorderRadius.vertical(top: Radius.circular(30))),
            child: Column(children: [
              for (final row in const [
                ['1', '2', '3'],
                ['4', '5', '6'],
                ['7', '8', '9'],
                ['', '0', '<'],
              ])
                Row(children: [
                  for (final k in row)
                    Expanded(
                      child: k.isEmpty
                          ? const SizedBox(height: 58)
                          : Tap(
                              onTap: () => key(k),
                              child: Container(
                                height: 58,
                                margin: const EdgeInsets.all(4),
                                decoration: BoxDecoration(color: k == '<' ? Colors.transparent : Z.bg, borderRadius: BorderRadius.circular(18)),
                                child: Center(child: k == '<' ? const Icon(Icons.backspace_rounded, color: Z.sub) : Text(k, style: Z.h(24, w: FontWeight.w700))),
                              ),
                            ),
                    ),
                ]),
            ]),
          ),
        ]),
      ),
    );
  }
}

class ProfileSetupScreen extends StatefulWidget {
  const ProfileSetupScreen({super.key});
  @override
  State<ProfileSetupScreen> createState() => _ProfileSetupScreenState();
}

class _ProfileSetupScreenState extends State<ProfileSetupScreen> {
  final name = TextEditingController(text: 'Ali Hassan');
  final email = TextEditingController(text: 'ali.hassan@mail.com');
  final Set<String> likes = {'Burgers', 'Biryani'};

  @override
  void dispose() {
    name.dispose();
    email.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Page2(
      title: 'Create your profile',
      sub: 'Step 2 of 3',
      bottom: Btn(
        label: 'Save & continue',
        onTap: () {
          Store.i.name = name.text.trim().isEmpty ? 'Guest' : name.text.trim();
          Store.i.email = email.text.trim();
          go(context, const LocationScreen());
        },
      ),
      children: [
        Center(
          child: Reveal(
            scale: .6,
            child: Stack(children: [
              Container(
                width: 112,
                height: 112,
                decoration: BoxDecoration(shape: BoxShape.circle, gradient: Z.gradMint, border: Border.all(color: Colors.white, width: 4), boxShadow: Z.shadow(.1, 20, 8)),
                child: Padding(padding: const EdgeInsets.all(10), child: Image.asset(Img.riderThumb)),
              ),
              Positioned(
                right: 0,
                bottom: 4,
                child: CircleBtn(icon: Icons.camera_alt_rounded, size: 36, bg: Z.green, fg: Colors.white, onTap: () => toast(context, 'Photo picker opens here')),
              ),
            ]),
          ),
        ),
        const SizedBox(height: 22),
        Reveal(delay: 80, child: ZField(label: 'Full name', hint: 'Your name', controller: name, icon: Icons.person_rounded)),
        const SizedBox(height: 14),
        Reveal(delay: 140, child: ZField(label: 'Email', hint: 'you@mail.com', controller: email, icon: Icons.mail_rounded, keyboard: TextInputType.emailAddress)),
        const SizedBox(height: 14),
        Reveal(delay: 200, child: const ZField(label: 'Birthday (optional)', hint: 'DD / MM / YYYY', icon: Icons.cake_rounded, keyboard: TextInputType.datetime)),
        const SizedBox(height: 20),
        Reveal(delay: 260, child: Text('What do you love to eat?', style: Z.h(15, w: FontWeight.w700))),
        const SizedBox(height: 10),
        Reveal(
          delay: 300,
          child: Wrap(spacing: 8, runSpacing: 8, children: [
            for (final c in cats)
              Tap(
                onTap: () => setState(() => likes.contains(c.name) ? likes.remove(c.name) : likes.add(c.name)),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  padding: const EdgeInsets.fromLTRB(6, 6, 14, 6),
                  decoration: BoxDecoration(
                    color: likes.contains(c.name) ? Z.greenSoft : Colors.white,
                    borderRadius: BorderRadius.circular(30),
                    border: Border.all(color: likes.contains(c.name) ? Z.green : Z.line, width: 1.4),
                  ),
                  child: Row(mainAxisSize: MainAxisSize.min, children: [Image.asset(c.img, width: 28, height: 28), const SizedBox(width: 6), Text(c.name, style: Z.h(13, w: FontWeight.w700))]),
                ),
              ),
          ]),
        ),
      ],
    );
  }
}

class LocationScreen extends StatelessWidget {
  const LocationScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 10, 24, 20),
          child: Column(children: [
            const Align(alignment: Alignment.centerLeft, child: TopBar('', back: true)),
            const Spacer(),
            Pulse(color: Z.yellow, size: 280, ms: 2400, child: Floaty(child: Image.asset(Img.stSearch, width: 210))),
            const SizedBox(height: 18),
            Reveal(child: Text('Where should we\ndeliver your food?', textAlign: TextAlign.center, style: Z.h(28, w: FontWeight.w900))),
            const SizedBox(height: 10),
            Reveal(delay: 100, child: Text('Allow location to see restaurants near you and get accurate delivery times.', textAlign: TextAlign.center, style: Z.t(15))),
            const Spacer(),
            Reveal(
              delay: 180,
              child: Btn(
                label: 'Use my current location',
                icon: Icons.my_location_rounded,
                onTap: () async {
                  showDialog(context: context, barrierDismissible: false, builder: (_) => const _Locating());
                  await Future.delayed(const Duration(milliseconds: 1700));
                  if (!context.mounted) return;
                  Navigator.pop(context);
                  goRoot(context, const Shell());
                },
              ),
            ),
            const SizedBox(height: 12),
            Reveal(delay: 220, child: GhostBtn(label: 'Enter address manually', icon: Icons.edit_location_alt_rounded, small: false, onTap: () => goRoot(context, const Shell()))),
          ]),
        ),
      ),
    );
  }
}

class _Locating extends StatelessWidget {
  const _Locating();
  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      child: Padding(
        padding: const EdgeInsets.all(26),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Pulse(color: Z.green, size: 110, child: Image.asset(Img.pinHome, width: 52)),
          const SizedBox(height: 14),
          Text('Finding you...', style: Z.h(18)),
          const SizedBox(height: 4),
          Text('24 Green Avenue, Apt 5B', style: Z.t(13.5)),
        ]),
      ),
    );
  }
}
