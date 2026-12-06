import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../kit/kit.dart';
import '../kit/zmap.dart';
import '../data.dart';
import '../widgets.dart';
import 'auth.dart';
import 'tracking.dart';

// ───────────────────────── profile ─────────────────────────
class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});
  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  late final name = TextEditingController(text: Store.i.name);
  late final email = TextEditingController(text: Store.i.email);
  late final phone = TextEditingController(text: Store.i.phone);
  String gender = 'Male';

  @override
  void dispose() {
    name.dispose();
    email.dispose();
    phone.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Page2(
      title: 'Personal info',
      bottom: Btn(
        label: 'Save changes',
        onTap: () {
          Store.i.name = name.text.trim().isEmpty ? Store.i.name : name.text.trim();
          Store.i.email = email.text.trim();
          Store.i.phone = phone.text.trim();
          Store.i.ping();
          Navigator.pop(context);
          toast(context, 'Profile updated');
        },
      ),
      children: [
        Center(
          child: Stack(children: [
            Container(
              width: 110,
              height: 110,
              decoration: BoxDecoration(shape: BoxShape.circle, gradient: Z.gradMint, border: Border.all(color: Colors.white, width: 4), boxShadow: Z.shadow(.08, 20, 8)),
              child: Center(child: Text(Store.i.name.trim().split(' ').where((w) => w.isNotEmpty).take(2).map((w) => w[0].toUpperCase()).join(), style: Z.h(38, color: Z.greenDeep, w: FontWeight.w800))),
            ),
            Positioned(right: 2, bottom: 2, child: CircleBtn(icon: Icons.photo_camera_rounded, size: 36, bg: Z.green, fg: Colors.white, onTap: () => toast(context, 'Choose from gallery or camera'))),
          ]),
        ),
        const SizedBox(height: 22),
        ZField(label: 'Full name', hint: 'Name', controller: name, icon: Icons.person_rounded),
        const SizedBox(height: 14),
        ZField(label: 'Phone', hint: 'Phone', controller: phone, icon: Icons.phone_rounded, keyboard: TextInputType.phone, suffix: const Tag('Verified', icon: Icons.verified_rounded)),
        const SizedBox(height: 14),
        ZField(label: 'Email', hint: 'Email', controller: email, icon: Icons.mail_rounded, keyboard: TextInputType.emailAddress),
        const SizedBox(height: 14),
        Text('Gender', style: Z.h(13.5, w: FontWeight.w700)),
        const SizedBox(height: 8),
        Row(children: [for (final g in const ['Male', 'Female', 'Other']) Padding(padding: const EdgeInsets.only(right: 8), child: ZChip(g, on: gender == g, color: Z.green, onTap: () => setState(() => gender = g)))]),
        const SizedBox(height: 26),
        Tap(
          onTap: () async {
            if (await confirm(context, title: 'Delete account?', body: 'This permanently removes your profile, orders and wallet balance. This cannot be undone.', yes: 'Delete')) {
              if (!context.mounted) return;
              goRoot(context, const LoginScreen());
            }
          },
          child: Center(child: Text('Delete my account', style: Z.h(14, color: Z.red, w: FontWeight.w700))),
        ),
      ],
    );
  }
}

// ───────────────────────── addresses ─────────────────────────
class AddressesScreen extends StatelessWidget {
  const AddressesScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Store.i,
      builder: (_, __) {
        final s = Store.i;
        return Page2(
          title: 'Saved addresses',
          bottom: Btn(label: 'Add new address', icon: Icons.add_location_alt_rounded, onTap: () => go(context, const AddAddressScreen())),
          children: [
            for (var i = 0; i < s.addresses.length; i++)
              Reveal(
                delay: 70 * i,
                child: Box(
                  onTap: () {
                    s.addr = i;
                    s.ping();
                  },
                  border: Border.all(color: s.addr == i ? Z.green : Colors.transparent, width: 2),
                  child: Row(children: [
                    IconTile(s.addresses[i].icon, color: s.addr == i ? Z.greenDeep : Z.sub, size: 48),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Row(children: [Text(s.addresses[i].label, style: Z.h(15.5)), if (s.addr == i) ...[const SizedBox(width: 8), const Tag('Default')]]),
                        const SizedBox(height: 2),
                        Text(s.addresses[i].line, style: Z.t(13)),
                        if (s.addresses[i].note.isNotEmpty) Text(s.addresses[i].note, style: Z.t(12, color: Z.hint)),
                      ]),
                    ),
                    PopupMenuButton<String>(
                      icon: const Icon(Icons.more_vert_rounded, color: Z.sub),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      onSelected: (v) {
                        if (v == 'del' && s.addresses.length > 1) {
                          s.addresses.removeAt(i);
                          if (s.addr >= s.addresses.length) s.addr = 0;
                          s.ping();
                          toast(context, 'Address removed');
                        } else if (v == 'edit') {
                          go(context, const AddAddressScreen());
                        }
                      },
                      itemBuilder: (_) => const [PopupMenuItem(value: 'edit', child: Text('Edit')), PopupMenuItem(value: 'del', child: Text('Delete'))],
                    ),
                  ]),
                ),
              ),
          ].expand((w) => [w, const SizedBox(height: 12)]).toList(),
        );
      },
    );
  }
}

class AddAddressScreen extends StatefulWidget {
  const AddAddressScreen({super.key});
  @override
  State<AddAddressScreen> createState() => _AddAddressScreenState();
}

class _AddAddressScreenState extends State<AddAddressScreen> {
  String label = 'Home';
  final street = TextEditingController(text: '81 Park Street');
  final apt = TextEditingController();
  final note = TextEditingController();

  @override
  void dispose() {
    street.dispose();
    apt.dispose();
    note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Page2(
      title: 'New address',
      bottom: Btn(
        label: 'Save address',
        onTap: () {
          final icon = label == 'Home' ? Icons.home_rounded : (label == 'Work' ? Icons.work_rounded : Icons.place_rounded);
          Store.i.addresses.add(Addr(label, '${street.text}${apt.text.isEmpty ? '' : ', ${apt.text}'}', icon, note: note.text));
          Store.i.ping();
          Navigator.pop(context);
          toast(context, 'Address saved');
        },
      ),
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: SizedBox(
            height: 210,
            child: Stack(children: [
              const Positioned.fill(child: MiniMap()),
              Positioned(
                left: 12,
                right: 12,
                bottom: 12,
                child: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
                  child: Row(children: [const Icon(Icons.open_with_rounded, color: Z.greenDeep, size: 18), const SizedBox(width: 8), Expanded(child: Text('Drag the map to place the pin exactly', style: Z.t(12.5, color: Z.ink)))]),
                ),
              ),
            ]),
          ),
        ),
        const SizedBox(height: 16),
        Row(children: [
          for (final l in const ['Home', 'Work', 'Other'])
            Padding(padding: const EdgeInsets.only(right: 8), child: ZChip(l, on: label == l, color: Z.green, icon: l == 'Home' ? Icons.home_rounded : (l == 'Work' ? Icons.work_rounded : Icons.place_rounded), onTap: () => setState(() => label = l))),
        ]),
        const SizedBox(height: 16),
        ZField(label: 'Street address', hint: 'Street and number', controller: street, icon: Icons.signpost_rounded),
        const SizedBox(height: 12),
        ZField(label: 'Apartment / floor', hint: 'Apt, suite, floor (optional)', controller: apt, icon: Icons.apartment_rounded),
        const SizedBox(height: 12),
        ZField(label: 'Note for rider', hint: 'Gate code, landmark...', controller: note, icon: Icons.sticky_note_2_rounded),
      ],
    );
  }
}

// ───────────────────────── payments ─────────────────────────
class _CardView extends StatelessWidget {
  final String brand, number, name, exp;
  final Color color;
  const _CardView({required this.brand, required this.number, required this.name, required this.exp, this.color = Z.ink});
  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 1.62,
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(colors: [Color.lerp(color, Colors.white, .12)!, color], begin: Alignment.topLeft, end: Alignment.bottomRight),
          borderRadius: BorderRadius.circular(26),
          boxShadow: Z.glow(color, .35),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(26),
          child: Shine(
            opacity: .16,
            child: Stack(children: [
              Positioned(right: -40, top: -50, child: Container(width: 180, height: 180, decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.white.withValues(alpha: .07)))),
              Positioned(left: -30, bottom: -60, child: Container(width: 160, height: 160, decoration: BoxDecoration(shape: BoxShape.circle, color: Z.green.withValues(alpha: .18)))),
              Padding(
                padding: const EdgeInsets.all(20),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(children: [
                    Container(width: 42, height: 30, decoration: BoxDecoration(gradient: Z.gradSun, borderRadius: BorderRadius.circular(6))),
                    const Spacer(),
                    Text(brand, style: Z.h(18, color: Colors.white, w: FontWeight.w900)),
                  ]),
                  const Spacer(),
                  Text(number, style: const TextStyle(color: Colors.white, fontSize: 21, letterSpacing: 2.4, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 14),
                  Row(children: [
                    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('CARD HOLDER', style: Z.t(9.5, color: Colors.white54, w: FontWeight.w700)), Text(name, style: Z.h(14, color: Colors.white))])),
                    Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('EXPIRES', style: Z.t(9.5, color: Colors.white54, w: FontWeight.w700)), Text(exp, style: Z.h(14, color: Colors.white))]),
                  ]),
                ]),
              ),
            ]),
          ),
        ),
      ),
    );
  }
}

class PaymentsScreen extends StatelessWidget {
  const PaymentsScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Store.i,
      builder: (_, __) {
        final s = Store.i;
        return Page2(
          title: 'Payment methods',
          bottom: Btn(label: 'Add new card', icon: Icons.add_card_rounded, onTap: () => go(context, const AddCardScreen())),
          children: [
            SizedBox(
              height: 210,
              child: PageView(
                controller: PageController(viewportFraction: .92),
                children: [
                  for (final c in s.cards) Padding(padding: const EdgeInsets.symmetric(horizontal: 6), child: _CardView(brand: c.brand, number: '••••  ••••  ••••  ${c.last4}', name: c.holder, exp: c.exp, color: c.color)),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Text('Other methods', style: Z.h(17)),
            const SizedBox(height: 10),
            Box(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
              child: Column(children: [
                RowItem(icon: Icons.account_balance_wallet_rounded, title: 'Zingo Wallet', sub: Z.money(s.wallet), onTap: () => go(context, const WalletScreen())),
                RowItem(icon: Icons.g_mobiledata_rounded, title: 'Google Pay', sub: 'Connected', color: Z.blue, trailing: const Tag('Active')),
                RowItem(icon: Icons.apple, title: 'Apple Pay', sub: 'Available on iPhone', color: Z.ink, trailing: const SizedBox()),
                const RowItem(icon: Icons.payments_rounded, title: 'Cash on delivery', sub: 'Pay your rider in cash', color: Z.orange, last: true, trailing: Tag('Enabled', color: Z.orange, bg: Z.orangeSoft)),
              ]),
            ),
            const SizedBox(height: 14),
            Box(
              color: Z.greenSoft,
              shadow: const [],
              child: Row(children: [
                Image.asset(Img.docShield, width: 44),
                const SizedBox(width: 12),
                Expanded(child: Text('Your card details are encrypted and never stored on your phone. PCI-DSS compliant.', style: Z.t(12.5, color: Z.ink2))),
              ]),
            ),
          ],
        );
      },
    );
  }
}

class AddCardScreen extends StatefulWidget {
  const AddCardScreen({super.key});
  @override
  State<AddCardScreen> createState() => _AddCardScreenState();
}

class _AddCardScreenState extends State<AddCardScreen> {
  final cardNo = TextEditingController();
  final name = TextEditingController();
  final exp = TextEditingController();
  final cvv = TextEditingController();
  bool flip = false;
  bool save = true;

  @override
  void dispose() {
    cardNo.dispose();
    name.dispose();
    exp.dispose();
    cvv.dispose();
    super.dispose();
  }

  String get pretty {
    final d = cardNo.text.replaceAll(' ', '').padRight(16, '•');
    return '${d.substring(0, 4)}  ${d.substring(4, 8)}  ${d.substring(8, 12)}  ${d.substring(12, 16)}';
  }

  @override
  Widget build(BuildContext context) {
    final brand = cardNo.text.startsWith('5') ? 'MASTERCARD' : 'VISA';
    return Page2(
      title: 'Add card',
      bottom: Btn(
        label: 'Save card',
        icon: Icons.lock_rounded,
        onTap: cardNo.text.replaceAll(' ', '').length < 16
            ? null
            : () {
                final d = cardNo.text.replaceAll(' ', '');
                Store.i.cards.add(PayCard(brand, d.substring(12), exp.text.isEmpty ? '12/29' : exp.text, name.text.isEmpty ? 'CARD HOLDER' : name.text.toUpperCase(), Z.greenDeep));
                Store.i.ping();
                Navigator.pop(context);
                toast(context, 'Card added securely');
              },
      ),
      children: [
        TweenAnimationBuilder<double>(
          tween: Tween(end: flip ? 1.0 : 0.0),
          duration: const Duration(milliseconds: 600),
          curve: Curves.easeInOutCubic,
          builder: (_, v, __) => Transform(
            alignment: Alignment.center,
            transform: Matrix4.identity()
              ..setEntry(3, 2, .001)
              ..rotateY(v * math.pi),
            child: v < .5
                ? _CardView(brand: brand, number: pretty, name: name.text.isEmpty ? 'YOUR NAME' : name.text.toUpperCase(), exp: exp.text.isEmpty ? 'MM/YY' : exp.text, color: Z.ink)
                : Transform(
                    alignment: Alignment.center,
                    transform: Matrix4.rotationY(math.pi),
                    child: AspectRatio(
                      aspectRatio: 1.62,
                      child: Container(
                        decoration: BoxDecoration(color: Z.ink2, borderRadius: BorderRadius.circular(26)),
                        child: Column(children: [
                          const SizedBox(height: 26),
                          Container(height: 44, color: Colors.black),
                          const SizedBox(height: 18),
                          Row(children: [
                            const SizedBox(width: 20),
                            Expanded(child: Container(height: 38, color: Colors.white70)),
                            Container(width: 70, height: 38, color: Colors.white, alignment: Alignment.center, child: Text(cvv.text.isEmpty ? 'CVV' : cvv.text, style: Z.h(15))),
                            const SizedBox(width: 20),
                          ]),
                        ]),
                      ),
                    ),
                  ),
          ),
        ),
        const SizedBox(height: 22),
        ZField(label: 'Card number', hint: '1234 5678 9012 3456', controller: cardNo, icon: Icons.credit_card_rounded, keyboard: TextInputType.number, onChanged: (_) => setState(() => flip = false)),
        const SizedBox(height: 12),
        ZField(label: 'Name on card', hint: 'Full name', controller: name, icon: Icons.person_rounded, onChanged: (_) => setState(() => flip = false)),
        const SizedBox(height: 12),
        Row(children: [
          Expanded(child: ZField(label: 'Expiry', hint: 'MM/YY', controller: exp, icon: Icons.event_rounded, keyboard: TextInputType.datetime, onChanged: (_) => setState(() => flip = false))),
          const SizedBox(width: 12),
          Expanded(child: ZField(label: 'CVV', hint: '•••', controller: cvv, icon: Icons.lock_rounded, keyboard: TextInputType.number, onChanged: (_) => setState(() => flip = true))),
        ]),
        const SizedBox(height: 14),
        Row(children: [ZSwitch(save, (v) => setState(() => save = v)), const SizedBox(width: 10), Text('Save for faster checkout', style: Z.h(14, w: FontWeight.w600))]),
      ],
    );
  }
}

// ───────────────────────── favourites ─────────────────────────
class FavouritesScreen extends StatefulWidget {
  const FavouritesScreen({super.key});
  @override
  State<FavouritesScreen> createState() => _FavouritesScreenState();
}

class _FavouritesScreenState extends State<FavouritesScreen> {
  int tab = 0;
  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Store.i,
      builder: (_, __) {
        final s = Store.i;
        final rs = rests.where((r) => s.favRests.contains(r.id)).toList();
        final ds = allDishes.where((d) => s.favDishes.contains(d.id)).toList();
        return Page2(
          title: 'Favourites',
          children: [
            Row(children: [
              ZChip('Restaurants (${rs.length})', on: tab == 0, onTap: () => setState(() => tab = 0)),
              const SizedBox(width: 8),
              ZChip('Dishes (${ds.length})', on: tab == 1, onTap: () => setState(() => tab = 1)),
            ]),
            const SizedBox(height: 16),
            if (tab == 0 && rs.isEmpty) const EmptyState(image: Img.stEmpty, title: 'No favourites yet', sub: 'Tap the heart on any restaurant to save it here.'),
            if (tab == 1 && ds.isEmpty) const EmptyState(image: Img.stEmpty, title: 'No favourite dishes', sub: 'Tap the heart on any dish to save it here.'),
            if (tab == 0) for (final r in rs) RestRow(r),
            if (tab == 1)
              GridView.count(padding: EdgeInsets.zero, 
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 14,
                crossAxisSpacing: 14,
                childAspectRatio: .72,
                children: [for (final d in ds) DishCard(d)],
              ),
          ],
        );
      },
    );
  }
}

// ───────────────────────── wallet ─────────────────────────
class WalletScreen extends StatelessWidget {
  const WalletScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Store.i,
      builder: (_, __) {
        final s = Store.i;
        return Page2(
          title: 'Zingo Wallet',
          children: [
            Reveal(
              child: Container(
                height: 200,
                decoration: BoxDecoration(gradient: Z.grad, borderRadius: BorderRadius.circular(28), boxShadow: Z.glow(Z.green, .35)),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(28),
                  child: Shine(
                    opacity: .2,
                    child: Stack(children: [
                      Positioned(right: -10, bottom: -10, child: Floaty(child: Image.asset(Img.rwWallet, width: 150))),
                      Padding(
                        padding: const EdgeInsets.all(22),
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text('Available balance', style: Z.t(13.5, color: Colors.white70, w: FontWeight.w600)),
                          const SizedBox(height: 6),
                          CountUp(value: s.wallet, decimals: 2, prefix: '\$', style: Z.h(38, color: Colors.white, w: FontWeight.w900)),
                          const Spacer(),
                          Row(children: [
                            _pill(context, Icons.add_rounded, 'Top up', () => _topUp(context)),
                            const SizedBox(width: 8),
                            _pill(context, Icons.send_rounded, 'Send', () => toast(context, 'Send money to a friend')),
                          ]),
                        ]),
                      ),
                    ]),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 14),
            Reveal(
              delay: 80,
              child: Box(
                child: Row(children: [
                  Image.asset(Img.rwCoins, width: 58),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text('Zingo points', style: Z.t(12.5)),
                      CountUp(value: s.points.toDouble(), style: Z.h(24)),
                      Text('= ${Z.money(s.points / 100)} you can redeem', style: Z.t(12, color: Z.greenDeep, w: FontWeight.w700)),
                    ]),
                  ),
                  Tap(
                    onTap: () {
                      if (s.points < 500) {
                        toast(context, 'You need at least 500 points', icon: Icons.info_rounded, color: Z.yellow);
                        return;
                      }
                      s.wallet += s.points / 100;
                      s.points = 0;
                      s.ping();
                      toast(context, 'Points converted to wallet cash');
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                      decoration: BoxDecoration(color: Z.yellow, borderRadius: BorderRadius.circular(12)),
                      child: Text('Redeem', style: Z.h(13)),
                    ),
                  ),
                ]),
              ),
            ),
            const SectionHead('Transactions'),
            for (final t in [
              ['Burger Lab order', 'Today, 7:42 PM', '-24.80', Icons.shopping_bag_rounded],
              ['Wallet top up', 'Yesterday', '+50.00', Icons.add_card_rounded],
              ['Refund · Napoli Fire', '28 Nov', '+29.80', Icons.replay_rounded],
              ['Royal Biryani House', '26 Nov', '-27.40', Icons.shopping_bag_rounded],
              ['Referral bonus', '20 Nov', '+10.00', Icons.card_giftcard_rounded],
            ])
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Box(
                  padding: const EdgeInsets.all(12),
                  child: Row(children: [
                    IconTile(t[3] as IconData, color: (t[2] as String).startsWith('+') ? Z.greenDeep : Z.sub),
                    const SizedBox(width: 12),
                    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(t[0] as String, style: Z.h(14.5)), Text(t[1] as String, style: Z.t(12))])),
                    Text('${(t[2] as String)[0]}\$${(t[2] as String).substring(1)}', style: Z.h(15, color: (t[2] as String).startsWith('+') ? Z.greenDeep : Z.ink)),
                  ]),
                ),
              ),
          ],
        );
      },
    );
  }

  Widget _pill(BuildContext c, IconData i, String t, VoidCallback f) => Tap(
        onTap: f,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14)),
          child: Row(children: [Icon(i, size: 18, color: Z.greenDeep), const SizedBox(width: 6), Text(t, style: Z.h(13.5, color: Z.greenDeep))]),
        ),
      );

  void _topUp(BuildContext context) async {
    final v = await sheet<double>(
      context,
      ListView(shrinkWrap: true, padding: const EdgeInsets.fromLTRB(20, 14, 20, 20), children: [
        Text('Top up wallet', style: Z.h(22)),
        const SizedBox(height: 4),
        Text('Pay with VISA •••• 4242', style: Z.t(13)),
        const SizedBox(height: 16),
        GridView.count(padding: EdgeInsets.zero, 
          crossAxisCount: 3,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 10,
          crossAxisSpacing: 10,
          childAspectRatio: 1.6,
          children: [
            for (final a in const [10.0, 20.0, 25.0, 50.0, 75.0, 100.0])
              Tap(
                onTap: () => Navigator.pop(context, a),
                child: Container(
                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18), border: Border.all(color: Z.line)),
                  child: Center(child: Text('\$${a.toStringAsFixed(0)}', style: Z.h(20))),
                ),
              ),
          ],
        ),
      ]),
    );
    if (v != null) {
      Store.i.wallet += v;
      Store.i.ping();
      if (context.mounted) toast(context, '${Z.money(v)} added to your wallet');
    }
  }
}

// ───────────────────────── vouchers ─────────────────────────
class VouchersScreen extends StatelessWidget {
  const VouchersScreen({super.key});
  @override
  Widget build(BuildContext context) {
    const vs = [
      ['50% OFF', 'ZINGO50', 'First order · max \$10', 'Ends in 3 days', Z.green],
      ['FREE', 'FREEDEL', 'Free delivery on any order', 'Ends Sunday', Z.blue],
      ['30% OFF', 'ROYAL30', 'Royal Biryani House only', 'Ends in 6 days', Z.orange],
    ];
    return Page2(
      title: 'Vouchers & promos',
      children: [
        const ZField(hint: 'Enter a promo code', icon: Icons.confirmation_number_rounded),
        const SizedBox(height: 18),
        for (var i = 0; i < vs.length; i++)
          Reveal(
            delay: 90 * i,
            child: Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: ClipPath(
                clipper: _Ticket(),
                child: Container(
                  height: 118,
                  color: Colors.white,
                  child: Row(children: [
                    Container(
                      width: 108,
                      color: vs[i][4] as Color,
                      child: Center(child: Text(vs[i][0] as String, textAlign: TextAlign.center, style: Z.h(24, color: Colors.white, w: FontWeight.w900))),
                    ),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(18, 14, 14, 14),
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center, children: [
                          Text(vs[i][2] as String, style: Z.h(14.5)),
                          const SizedBox(height: 4),
                          Text(vs[i][3] as String, style: Z.t(12, color: Z.red, w: FontWeight.w700)),
                          const Spacer(),
                          Row(children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                              decoration: BoxDecoration(color: Z.bg, borderRadius: BorderRadius.circular(10), border: Border.all(color: Z.line)),
                              child: Text(vs[i][1] as String, style: Z.h(13, w: FontWeight.w900)),
                            ),
                            const Spacer(),
                            Tap(
                              onTap: () {
                                Clipboard.setData(ClipboardData(text: vs[i][1] as String));
                                Store.i.promo = vs[i][1] as String;
                                Store.i.ping();
                                toast(context, 'Code ${vs[i][1]} applied to your bag');
                              },
                              child: Text('Apply', style: Z.h(14, color: Z.greenDeep)),
                            ),
                          ]),
                        ]),
                      ),
                    ),
                  ]),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _Ticket extends CustomClipper<Path> {
  @override
  Path getClip(Size s) {
    final p = Path()..addRRect(RRect.fromRectAndRadius(Offset.zero & s, const Radius.circular(22)));
    final holes = Path()
      ..addOval(Rect.fromCircle(center: Offset(108, 0), radius: 11))
      ..addOval(Rect.fromCircle(center: Offset(108, s.height), radius: 11));
    return Path.combine(PathOperation.difference, p, holes);
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> o) => false;
}

// ───────────────────────── refer ─────────────────────────
class ReferScreen extends StatefulWidget {
  const ReferScreen({super.key});
  @override
  State<ReferScreen> createState() => _ReferScreenState();
}

class _ReferScreenState extends State<ReferScreen> {
  bool copied = false;

  void copy() {
    Clipboard.setData(const ClipboardData(text: 'ALI-ZING10'));
    HapticFeedback.lightImpact();
    setState(() => copied = true);
    Future.delayed(const Duration(milliseconds: 2200), () {
      if (mounted) setState(() => copied = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Page2(
      title: 'Refer & earn',
      children: [
        Reveal(scale: .6, child: Center(child: Floaty(child: Image.asset(Img.rwGift, height: 170)))),
        const SizedBox(height: 10),
        Center(child: Text('Give \$10, get \$10', style: Z.h(28, w: FontWeight.w800))),
        const SizedBox(height: 6),
        Center(child: Text('Your friend gets \$10 off their first order.\nYou get \$10 when they order.', textAlign: TextAlign.center, style: Z.t(14.5))),
        const SizedBox(height: 22),
        Container(
          padding: const EdgeInsets.fromLTRB(18, 14, 10, 14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Z.green.withValues(alpha: .35), width: 1.5),
          ),
          child: Row(children: [
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('YOUR INVITE CODE', style: Z.t(11, w: FontWeight.w600).copyWith(letterSpacing: 1.1)),
                const SizedBox(height: 4),
                Text('ALI-ZING10', style: Z.h(24, w: FontWeight.w800).copyWith(letterSpacing: 1.5)),
              ]),
            ),
            Tap(
              onTap: copy,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                height: 44,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(color: copied ? Z.green : Z.ink, borderRadius: BorderRadius.circular(14)),
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 220),
                    child: Icon(copied ? Icons.check_rounded : Icons.copy_rounded, key: ValueKey(copied), size: 18, color: Colors.white),
                  ),
                  const SizedBox(width: 6),
                  Text(copied ? 'Copied' : 'Copy', style: Z.h(14, color: Colors.white, w: FontWeight.w600)),
                ]),
              ),
            ),
          ]),
        ),
        const SizedBox(height: 8),
        Center(child: Text('or share your link: zingo.app/i/ali-zing10', style: Z.t(12.5))),
        const SizedBox(height: 14),
        Row(children: [
          for (final s in [['WhatsApp', Icons.chat_rounded, const Color(0xFF25D366)], ['Messages', Icons.sms_rounded, Z.blue], ['Email', Icons.mail_rounded, Z.orange], ['More', Icons.more_horiz_rounded, Z.ink]])
            Expanded(
              child: Tap(
                onTap: () => toast(context, 'Sharing via ${s[0]}'),
                child: Column(children: [CircleBtn(icon: s[1] as IconData, bg: s[2] as Color, fg: Colors.white, size: 54), const SizedBox(height: 6), Text(s[0] as String, style: Z.h(12, w: FontWeight.w700))]),
              ),
            ),
        ]),
        Padding(padding: const EdgeInsets.only(top: 24, bottom: 12), child: Text('How it works', style: Z.h(18))),
        for (final st in const [['1', 'Share your code with friends'], ['2', 'They sign up and place their first order'], ['3', 'You both get \$10 in your wallet']])
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Row(children: [
              Container(width: 36, height: 36, decoration: const BoxDecoration(gradient: Z.grad, shape: BoxShape.circle), child: Center(child: Text(st[0], style: Z.h(15, color: Colors.white)))),
              const SizedBox(width: 12),
              Expanded(child: Text(st[1], style: Z.h(14.5, w: FontWeight.w600))),
            ]),
          ),
        const SizedBox(height: 10),
        Box(color: Z.yellowSoft, shadow: const [], child: Row(children: [const Icon(Icons.groups_rounded), const SizedBox(width: 10), Expanded(child: Text('4 friends joined · \$40 earned so far', style: Z.h(14, w: FontWeight.w700)))])),
      ],
    );
  }
}

// ───────────────────────── pro ─────────────────────────
class ProScreen extends StatefulWidget {
  const ProScreen({super.key});
  @override
  State<ProScreen> createState() => _ProScreenState();
}

class _ProScreenState extends State<ProScreen> {
  int plan = 1;
  bool joined = false;
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Z.ink,
      body: Stack(children: [
        if (joined) const Positioned.fill(child: Confetti()),
        SafeArea(
          child: Column(children: [
            TopBar('', actions: const [], fg: Colors.white),
            Expanded(
              child: ListView(physics: const BouncingScrollPhysics(), padding: const EdgeInsets.fromLTRB(22, 0, 22, 20), children: [
                Reveal(scale: .5, child: Center(child: Pulse(color: Z.yellow, size: 220, child: Floaty(child: Image.asset(Img.rwTrophy, height: 150))))),
                Center(child: Text.rich(TextSpan(text: 'Zingo ', style: Z.h(34, color: Colors.white, w: FontWeight.w900), children: [TextSpan(text: 'PRO', style: Z.h(34, color: Z.yellow, w: FontWeight.w900))]))),
                const SizedBox(height: 6),
                Center(child: Text(joined ? 'Welcome to the club! 🎉' : 'Unlimited free delivery and more', style: Z.t(15, color: Colors.white70))),
                const SizedBox(height: 22),
                for (final b in const [
                  [Icons.delivery_dining_rounded, 'Free delivery', 'On every order over \$12'],
                  [Icons.local_offer_rounded, 'Exclusive deals', 'Up to 25% off at top restaurants'],
                  [Icons.bolt_rounded, 'Priority support', 'Skip the queue, 24/7'],
                  [Icons.stars_rounded, '2x points', 'Earn double Zingo points'],
                ])
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Row(children: [
                      Container(width: 46, height: 46, decoration: BoxDecoration(color: Z.yellow.withValues(alpha: .14), borderRadius: BorderRadius.circular(15)), child: Icon(b[0] as IconData, color: Z.yellow)),
                      const SizedBox(width: 12),
                      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(b[1] as String, style: Z.h(15.5, color: Colors.white)), Text(b[2] as String, style: Z.t(12.5, color: Colors.white60))])),
                      const Icon(Icons.check_circle_rounded, color: Z.green),
                    ]),
                  ),
                const SizedBox(height: 10),
                for (final p in const [[0, 'Monthly', '\$5.99', 'per month', ''], [1, 'Yearly', '\$49.99', 'per year', 'SAVE 30%']])
                  Tap(
                    onTap: () => setState(() => plan = p[0] as int),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 250),
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(color: Colors.white.withValues(alpha: plan == p[0] ? .1 : .04), borderRadius: BorderRadius.circular(20), border: Border.all(color: plan == p[0] ? Z.yellow : Colors.white12, width: 2)),
                      child: Row(children: [
                        Icon(plan == p[0] ? Icons.radio_button_checked_rounded : Icons.radio_button_off_rounded, color: plan == p[0] ? Z.yellow : Colors.white38),
                        const SizedBox(width: 10),
                        Text(p[1] as String, style: Z.h(16, color: Colors.white)),
                        if ((p[4] as String).isNotEmpty) ...[const SizedBox(width: 8), Tag(p[4] as String, color: Z.ink, bg: Z.yellow)],
                        const Spacer(),
                        Column(crossAxisAlignment: CrossAxisAlignment.end, children: [Text(p[2] as String, style: Z.h(18, color: Colors.white)), Text(p[3] as String, style: Z.t(11, color: Colors.white54))]),
                      ]),
                    ),
                  ),
              ]),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 6, 22, 14),
              child: Btn(
                label: joined ? 'You are PRO' : 'Start 30-day free trial',
                color: Z.yellowDeep,
                onTap: joined
                    ? null
                    : () {
                        Store.i.pro = true;
                        Store.i.ping();
                        setState(() => joined = true);
                      },
              ),
            ),
          ]),
        ),
      ]),
    );
  }
}

// ───────────────────────── notifications ─────────────────────────
class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Store.i,
      builder: (_, __) {
        final s = Store.i;
        return Page2(
          title: 'Notifications',
          sub: '${s.notifs.where((n) => !n.read).length} unread',
          actions: [
            TextButton(
              onPressed: () {
                for (final n in s.notifs) {
                  n.read = true;
                }
                s.ping();
              },
              child: Text('Mark all read', style: Z.h(13, color: Z.greenDeep)),
            ),
          ],
          children: [
            if (s.notifs.isEmpty) const EmptyState(image: Img.adBell, title: 'All caught up', sub: 'New offers and order updates will show up here.'),
            for (var i = 0; i < s.notifs.length; i++)
              Reveal(
                key: ObjectKey(s.notifs[i]),
                delay: 60 * i,
                child: Dismissible(
                  key: ObjectKey(s.notifs[i]),
                  direction: DismissDirection.endToStart,
                  onDismissed: (_) {
                    s.notifs.removeAt(i);
                    s.ping();
                  },
                  background: Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.only(right: 22),
                    decoration: BoxDecoration(color: Z.red, borderRadius: BorderRadius.circular(22)),
                    child: const Icon(Icons.delete_rounded, color: Colors.white),
                  ),
                  child: Tap(
                    scale: .98,
                    onTap: () {
                      s.notifs[i].read = true;
                      s.ping();
                    },
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(color: s.notifs[i].read ? Colors.white : Z.greenSoft, borderRadius: BorderRadius.circular(22)),
                      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        IconTile(s.notifs[i].icon, color: s.notifs[i].color, size: 44),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Row(children: [
                              Expanded(child: Text(s.notifs[i].title, style: Z.h(14.5))),
                              if (!s.notifs[i].read) Container(width: 9, height: 9, decoration: const BoxDecoration(color: Z.green, shape: BoxShape.circle)),
                            ]),
                            const SizedBox(height: 3),
                            Text(s.notifs[i].body, style: Z.t(13)),
                            const SizedBox(height: 6),
                            Text(s.notifs[i].time, style: Z.t(11.5, color: Z.hint)),
                          ]),
                        ),
                      ]),
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

// ───────────────────────── settings ─────────────────────────
void pickLanguage(BuildContext context) {
  const langs = [['🇬🇧', 'English'], ['🇸🇦', 'العربية'], ['🇪🇸', 'Español'], ['🇫🇷', 'Français'], ['🇵🇰', 'اردو'], ['🇮🇳', 'हिन्दी'], ['🇹🇷', 'Türkçe']];
  sheet(
    context,
    ListView(shrinkWrap: true, padding: const EdgeInsets.fromLTRB(20, 14, 20, 20), children: [
      Text('Language', style: Z.h(22)),
      const SizedBox(height: 12),
      for (final l in langs)
        Tap(
          onTap: () {
            Navigator.pop(context);
            toast(context, 'Language set to ${l[1]}');
          },
          child: Container(
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(color: l[1] == 'English' ? Z.greenSoft : Colors.white, borderRadius: BorderRadius.circular(16)),
            child: Row(children: [
              Text(l[0], style: const TextStyle(fontSize: 22)),
              const SizedBox(width: 12),
              Expanded(child: Text(l[1], style: Z.h(15, w: FontWeight.w700))),
              if (l[1] == 'English') const Icon(Icons.check_circle_rounded, color: Z.green),
            ]),
          ),
        ),
    ]),
  );
}

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});
  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final Map<String, bool> v = {'Order updates': true, 'Offers & promos': true, 'Rider messages': true, 'Email receipts': false, 'Dark mode': false, 'Location access': true, 'Share usage data': false, 'Biometric login': true};

  Widget sw(String k, IconData i, Color c, {bool last = false}) => RowItem(icon: i, title: k, color: c, last: last, trailing: ZSwitch(v[k]!, (x) {
        setState(() => v[k] = x);
        if (k == 'Dark mode') toast(context, 'Dark theme will be available soon', icon: Icons.dark_mode_rounded, color: Z.yellow);
      }));

  @override
  Widget build(BuildContext context) {
    return Page2(
      title: 'Settings',
      children: [
        Text('Notifications', style: Z.h(15, color: Z.sub, w: FontWeight.w700)),
        const SizedBox(height: 8),
        Box(padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2), child: Column(children: [
          sw('Order updates', Icons.receipt_long_rounded, Z.green),
          sw('Offers & promos', Icons.local_offer_rounded, Z.orange),
          sw('Rider messages', Icons.chat_bubble_rounded, Z.blue),
          sw('Email receipts', Icons.mail_rounded, Z.sub, last: true),
        ])),
        const SizedBox(height: 18),
        Text('App', style: Z.h(15, color: Z.sub, w: FontWeight.w700)),
        const SizedBox(height: 8),
        Box(padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2), child: Column(children: [
          sw('Dark mode', Icons.dark_mode_rounded, Z.ink),
          RowItem(icon: Icons.language_rounded, title: 'Language', sub: 'English', color: Z.blue, onTap: () => pickLanguage(context)),
          RowItem(icon: Icons.attach_money_rounded, title: 'Currency', sub: 'USD (\$)', color: Z.greenDeep, onTap: () => toast(context, 'Currency follows your country')),
          sw('Location access', Icons.location_on_rounded, Z.red, last: true),
        ])),
        const SizedBox(height: 18),
        Text('Privacy & security', style: Z.h(15, color: Z.sub, w: FontWeight.w700)),
        const SizedBox(height: 8),
        Box(padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2), child: Column(children: [
          sw('Biometric login', Icons.fingerprint_rounded, Z.green),
          sw('Share usage data', Icons.insights_rounded, Z.sub),
          RowItem(icon: Icons.privacy_tip_rounded, title: 'Privacy policy', color: Z.blue, onTap: () => go(context, const _Doc('Privacy policy'))),
          RowItem(icon: Icons.description_rounded, title: 'Terms of service', color: Z.sub, onTap: () => go(context, const _Doc('Terms of service'))),
          RowItem(icon: Icons.cleaning_services_rounded, title: 'Clear cache', sub: '24.6 MB', color: Z.orange, last: true, onTap: () => toast(context, 'Cache cleared')),
        ])),
      ],
    );
  }
}

class _Doc extends StatelessWidget {
  final String title;
  const _Doc(this.title);
  @override
  Widget build(BuildContext context) {
    return Page2(title: title, sub: 'Last updated 1 Dec 2026', children: [
      for (final s in const [
        ['1. Information we collect', 'We collect the details you give us (name, phone, email, delivery addresses) and order history to deliver your food and improve our service.'],
        ['2. How we use it', 'Your data is used to process orders, send updates, prevent fraud and personalise offers. We never sell your personal information.'],
        ['3. Payments', 'Card payments are handled by certified payment partners. Zingo never stores your full card number.'],
        ['4. Your choices', 'You can edit your profile, turn off promotional messages or delete your account anytime from Settings.'],
        ['5. Contact', 'Questions? Chat with us in the app or email support@zingo.app.'],
      ])
        Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(s[0], style: Z.h(16)), const SizedBox(height: 6), Text(s[1], style: Z.t(14, height: 1.55))]),
        ),
    ]);
  }
}

// ───────────────────────── help ─────────────────────────
class HelpScreen extends StatelessWidget {
  const HelpScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return Page2(
      title: 'Help center',
      children: [
        Box(
          gradient: Z.gradMint,
          shadow: const [],
          child: Row(children: [
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('Hi ${Store.i.name.split(' ').first}, how can we help?', style: Z.h(18)), const SizedBox(height: 4), Text('Average reply time: 2 minutes', style: Z.t(12.5))])),
            Image.asset(Img.adBell, width: 70),
          ]),
        ),
        const SizedBox(height: 14),
        const ZField(hint: 'Search help articles', icon: Icons.search_rounded),
        const SizedBox(height: 16),
        GridView.count(padding: EdgeInsets.zero, 
          crossAxisCount: 3,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 10,
          crossAxisSpacing: 10,
          children: [
            for (final t in [
              [Icons.receipt_long_rounded, 'My orders', Z.green],
              [Icons.payments_rounded, 'Payments', Z.blue],
              [Icons.replay_rounded, 'Refunds', Z.orange],
              [Icons.person_rounded, 'Account', Z.sub],
              [Icons.workspace_premium_rounded, 'Zingo Pro', Z.yellowDeep],
              [Icons.shield_rounded, 'Safety', Z.red],
            ])
              Box(
                padding: const EdgeInsets.all(10),
                onTap: () => go(context, const ChatScreen(support: true)),
                child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [IconTile(t[0] as IconData, color: t[2] as Color), const SizedBox(height: 8), Text(t[1] as String, style: Z.h(12.5, w: FontWeight.w700))]),
              ),
          ],
        ),
        const SectionHead('Popular questions'),
        for (final q in const [
          ['Where is my order?', 'Open Orders > Active to see live tracking. You can also chat with your rider.'],
          ['How do I get a refund?', 'Refunds for missing or wrong items go to your Zingo Wallet instantly, or to your card in 3-5 days.'],
          ['Can I change my address after ordering?', 'Yes, before the rider picks up your order. Contact support from the tracking screen.'],
          ['How does Zingo Pro work?', 'Pro gives free delivery on orders over \$12, exclusive deals and double points. Cancel anytime.'],
        ])
          Container(
            margin: const EdgeInsets.only(bottom: 10),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18)),
            child: Theme(
              data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
              child: ExpansionTile(
                shape: const RoundedRectangleBorder(),
                iconColor: Z.green,
                title: Text(q[0], style: Z.h(14.5, w: FontWeight.w700)),
                childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
                children: [Text(q[1], style: Z.t(13.5, height: 1.5))],
              ),
            ),
          ),
        const SizedBox(height: 10),
        Btn(label: 'Chat with support', icon: Icons.support_agent_rounded, onTap: () => go(context, const ChatScreen(support: true))),
        const SizedBox(height: 10),
        GhostBtn(label: 'Call us · +1 800 946 4600', icon: Icons.call_rounded, onTap: () => toast(context, 'Calling Zingo support')),
      ],
    );
  }
}

class ReportScreen extends StatefulWidget {
  const ReportScreen({super.key});
  @override
  State<ReportScreen> createState() => _ReportScreenState();
}

class _ReportScreenState extends State<ReportScreen> {
  String type = 'App bug';
  bool shot = false;
  bool sent = false;
  @override
  Widget build(BuildContext context) {
    if (sent) {
      return Scaffold(body: SafeArea(child: EmptyState(image: Img.stSuccess, title: 'Report sent', sub: 'Thanks! Ticket #T-20931 was created.\nWe will reply within 24 hours.', action: 'Done', onAction: () => Navigator.pop(context))));
    }
    return Page2(
      title: 'Report a problem',
      bottom: Btn(label: 'Send report', icon: Icons.send_rounded, onTap: () => setState(() => sent = true)),
      children: [
        Text('What went wrong?', style: Z.h(16)),
        const SizedBox(height: 10),
        Wrap(spacing: 8, runSpacing: 8, children: [
          for (final t in const ['App bug', 'Payment issue', 'Missing item', 'Late delivery', 'Rider behaviour', 'Other'])
            ZChip(t, on: type == t, color: Z.green, onTap: () => setState(() => type = t)),
        ]),
        const SizedBox(height: 18),
        const ZField(label: 'Describe the problem', hint: 'Tell us what happened...', lines: 5),
        const SizedBox(height: 14),
        Tap(
          onTap: () => setState(() => shot = !shot),
          child: Container(
            height: 110,
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), border: Border.all(color: shot ? Z.green : Z.line, width: 1.6)),
            child: Center(
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                Icon(shot ? Icons.check_circle_rounded : Icons.add_photo_alternate_rounded, color: shot ? Z.green : Z.hint, size: 34),
                const SizedBox(height: 6),
                Text(shot ? 'screenshot_0412.png attached' : 'Attach a screenshot', style: Z.h(13.5, color: shot ? Z.greenDeep : Z.sub, w: FontWeight.w700)),
              ]),
            ),
          ),
        ),
      ],
    );
  }
}

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return Page2(
      title: 'About Zingo',
      children: [
        const SizedBox(height: 10),
        Reveal(scale: .5, child: Center(child: Floaty(child: Image.asset(Img.iconCustomer, width: 120)))),
        const SizedBox(height: 12),
        Center(child: Text('Zingo', style: Z.h(30, color: Z.greenDeep, w: FontWeight.w900))),
        Center(child: Text('Version 1.0.0 (build 1)', style: Z.t(13))),
        const SizedBox(height: 22),
        Box(
          child: Column(children: [
            Text('Food you love, delivered in a zing. Zingo connects you with the best restaurants in your city and gets your meal to your door fast, fresh and safe.', textAlign: TextAlign.center, style: Z.t(14, height: 1.5)),
            const SizedBox(height: 16),
            const Dashed(),
            const SizedBox(height: 16),
            Text('Designed & Developed by', style: Z.t(12.5)),
            const SizedBox(height: 4),
            ShaderMask(shaderCallback: (r) => Z.grad.createShader(r), child: Text('Israr', style: Z.h(30, color: Colors.white, w: FontWeight.w900))),
          ]),
        ),
        const SizedBox(height: 14),
        Box(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
          child: Column(children: [
            RowItem(icon: Icons.star_rounded, title: 'Rate us on the store', color: Z.yellowDeep, onTap: () => toast(context, 'Thanks for your support!')),
            RowItem(icon: Icons.public_rounded, title: 'Website', sub: 'www.zingo.app', color: Z.blue, onTap: () {}),
            RowItem(icon: Icons.gavel_rounded, title: 'Licenses', color: Z.sub, last: true, onTap: () => showLicensePage(context: context, applicationName: 'Zingo', applicationVersion: '1.0.0')),
          ]),
        ),
        const SizedBox(height: 18),
        Center(child: Text('© 2026 Zingo. All rights reserved.', style: Z.t(12, color: Z.hint))),
      ],
    );
  }
}
