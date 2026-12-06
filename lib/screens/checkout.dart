import 'package:flutter/material.dart';
import '../kit/kit.dart';
import '../kit/zmap.dart';
import '../data.dart';
import '../widgets.dart';
import 'tracking.dart';
import 'account.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});
  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  int speed = 0;
  String slot = 'Today, 7:30 PM';
  bool door = true;
  bool showItems = false;

  List<List<Object>> get methods {
    final s = Store.i;
    return [
      ['Zingo Wallet', 'Balance ${Z.money(s.wallet)}', Icons.account_balance_wallet_rounded, Z.green],
      for (final c in s.cards) ['${c.brand} •••• ${c.last4}', 'Expires ${c.exp}', Icons.credit_card_rounded, c.color],
      ['Google Pay', 'Fast & secure', Icons.g_mobiledata_rounded, Z.blue],
      ['Cash on delivery', 'Pay the rider', Icons.payments_rounded, Z.orange],
    ];
  }

  void pickSlot() async {
    const slots = ['Today, 7:30 PM', 'Today, 8:00 PM', 'Today, 8:30 PM', 'Today, 9:00 PM', 'Tomorrow, 12:30 PM', 'Tomorrow, 1:00 PM'];
    final r = await sheet<String>(
      context,
      ListView(shrinkWrap: true, padding: const EdgeInsets.fromLTRB(20, 14, 20, 20), children: [
        Text('Schedule delivery', style: Z.h(22)),
        const SizedBox(height: 12),
        Wrap(spacing: 8, runSpacing: 8, children: [for (final s in slots) ZChip(s, on: s == slot, color: Z.green, icon: Icons.schedule_rounded, onTap: () => Navigator.pop(context, s))]),
      ]),
    );
    if (r != null) setState(() => slot = r);
  }

  void pay() async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: 1),
              duration: const Duration(milliseconds: 1700),
              builder: (_, v, __) => Ring(progress: v, size: 90, stroke: 8, child: Icon(v >= 1 ? Icons.check_rounded : Icons.lock_rounded, color: Z.green, size: 34)),
            ),
            const SizedBox(height: 16),
            Text('Processing payment', style: Z.h(18)),
            const SizedBox(height: 4),
            Text('Secured with 256-bit encryption', style: Z.t(12.5)),
          ]),
        ),
      ),
    );
    await Future.delayed(const Duration(milliseconds: 1900));
    if (!mounted) return;
    Navigator.pop(context);
    final s = Store.i;
    final total = s.total;
    s.activeOrder = 'ZG-${48200 + s.count * 7}';
    if (s.pay == 0) s.wallet -= total;
    s.points += (total * 10).round();
    s.clear();
    goRoot(context, OrderPlacedScreen(total: total));
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Store.i,
      builder: (_, __) {
        final s = Store.i;
        final a = s.addresses[s.addr];
        final extra = speed == 1 ? 1.99 : 0.0;
        return Page2(
          title: 'Checkout',
          sub: s.cartRest?.name,
          bottom: SlideToAct(label: 'Slide to pay ${Z.money(s.total + extra)}', onDone: pay, icon: Icons.lock_rounded),
          children: [
            Reveal(
              child: Box(
                padding: EdgeInsets.zero,
                child: Column(children: [
                  ClipRRect(borderRadius: const BorderRadius.vertical(top: Radius.circular(24)), child: const SizedBox(height: 130, width: double.infinity, child: MiniMap())),
                  Padding(
                    padding: const EdgeInsets.all(14),
                    child: Row(children: [
                      IconTile(a.icon),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text(a.label, style: Z.h(15)),
                          Text(a.line, style: Z.t(12.5)),
                          if (a.note.isNotEmpty) Text('“${a.note}”', style: Z.t(12, color: Z.greenDeep, w: FontWeight.w600)),
                        ]),
                      ),
                      TextButton(onPressed: () => pickAddress(context), child: Text('Change', style: Z.h(13.5, color: Z.greenDeep))),
                    ]),
                  ),
                ]),
              ),
            ),
            const SizedBox(height: 18),
            Text('Delivery time', style: Z.h(17)),
            const SizedBox(height: 10),
            for (final o in [
              [0, 'Standard', '${s.cartRest?.time ?? '25-35 min'}', 'Included', Icons.delivery_dining_rounded],
              [1, 'Priority', 'Delivered first · 15-20 min', '+\$1.99', Icons.bolt_rounded],
              [2, 'Schedule', slot, 'Pick time', Icons.event_rounded],
            ])
              Reveal(
                delay: 60 * (o[0] as int),
                child: Tap(
                  onTap: () {
                    setState(() => speed = o[0] as int);
                    if (o[0] == 2) pickSlot();
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), border: Border.all(color: speed == o[0] ? Z.green : Colors.transparent, width: 2)),
                    child: Row(children: [
                      IconTile(o[4] as IconData, color: speed == o[0] ? Z.greenDeep : Z.sub),
                      const SizedBox(width: 12),
                      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(o[1] as String, style: Z.h(15)), Text(o[2] as String, style: Z.t(12.5))])),
                      Text(o[3] as String, style: Z.h(13, color: o[0] == 1 ? Z.orange : Z.sub, w: FontWeight.w700)),
                    ]),
                  ),
                ),
              ),
            const SizedBox(height: 4),
            Box(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
              child: RowItem(icon: Icons.door_front_door_rounded, title: 'Leave at my door', sub: 'Contactless delivery', last: true, trailing: ZSwitch(door, (v) => setState(() => door = v))),
            ),
            const SizedBox(height: 18),
            Row(children: [
              Text('Payment method', style: Z.h(17)),
              const Spacer(),
              Tap(onTap: () => go(context, const AddCardScreen()), child: Text('+ Add card', style: Z.h(13.5, color: Z.greenDeep))),
            ]),
            const SizedBox(height: 10),
            for (var i = 0; i < methods.length; i++)
              Tap(
                onTap: () {
                  s.pay = i;
                  s.ping();
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(color: s.pay == i ? Z.greenSoft : Colors.white, borderRadius: BorderRadius.circular(20), border: Border.all(color: s.pay == i ? Z.green : Colors.transparent, width: 1.6)),
                  child: Row(children: [
                    Container(width: 46, height: 34, decoration: BoxDecoration(color: methods[i][3] as Color, borderRadius: BorderRadius.circular(9)), child: Icon(methods[i][2] as IconData, color: Colors.white, size: 20)),
                    const SizedBox(width: 12),
                    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(methods[i][0] as String, style: Z.h(14.5)), Text(methods[i][1] as String, style: Z.t(12))])),
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 200),
                      child: Icon(s.pay == i ? Icons.check_circle_rounded : Icons.circle_outlined, key: ValueKey(s.pay == i), color: s.pay == i ? Z.green : Z.line),
                    ),
                  ]),
                ),
              ),
            const SizedBox(height: 12),
            Box(
              onTap: () => setState(() => showItems = !showItems),
              child: Column(children: [
                Row(children: [
                  Text('Order summary', style: Z.h(16)),
                  const Spacer(),
                  Text('${s.count} items', style: Z.t(13)),
                  AnimatedRotation(turns: showItems ? .5 : 0, duration: const Duration(milliseconds: 250), child: const Icon(Icons.keyboard_arrow_down_rounded)),
                ]),
                AnimatedSize(
                  duration: const Duration(milliseconds: 300),
                  curve: Curves.easeOutCubic,
                  child: showItems
                      ? Padding(
                          padding: const EdgeInsets.only(top: 10),
                          child: Column(children: [
                            for (final l in s.cart)
                              Padding(
                                padding: const EdgeInsets.symmetric(vertical: 4),
                                child: Row(children: [Text('${l.qty}×  ', style: Z.h(13.5, color: Z.greenDeep)), Expanded(child: Text(l.dish.name, style: Z.t(13.5, color: Z.ink))), Text(Z.money(l.total), style: Z.h(13.5, w: FontWeight.w700))]),
                              ),
                          ]),
                        )
                      : const SizedBox(width: double.infinity),
                ),
                const Padding(padding: EdgeInsets.symmetric(vertical: 10), child: Dashed()),
                Row(children: [Text('Subtotal', style: Z.t(13.5)), const Spacer(), Text(Z.money(s.subtotal), style: Z.h(13.5, w: FontWeight.w700))]),
                const SizedBox(height: 6),
                Row(children: [Text('Fees & tip', style: Z.t(13.5)), const Spacer(), Text(Z.money(s.delivery + s.service + s.tip + extra), style: Z.h(13.5, w: FontWeight.w700))]),
                if (s.discount > 0) ...[
                  const SizedBox(height: 6),
                  Row(children: [Text('Discount', style: Z.t(13.5)), const Spacer(), Text('-${Z.money(s.discount)}', style: Z.h(13.5, color: Z.greenDeep, w: FontWeight.w700))]),
                ],
                const SizedBox(height: 10),
                Row(children: [Text('Total', style: Z.h(18)), const Spacer(), Text(Z.money(s.total + extra), style: Z.h(20))]),
              ]),
            ),
            const SizedBox(height: 10),
            Center(child: Text('You will earn ${((s.total + extra) * 10).round()} Zingo points', style: Z.t(12.5, color: Z.greenDeep, w: FontWeight.w700))),
          ],
        );
      },
    );
  }
}
