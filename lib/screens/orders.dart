import 'package:flutter/material.dart';
import '../kit/kit.dart';
import '../data.dart';
import 'tracking.dart';
import 'restaurant.dart';

class OrdersTab extends StatefulWidget {
  final ValueChanged<int> onTab;
  const OrdersTab({super.key, required this.onTab});
  @override
  State<OrdersTab> createState() => _OrdersTabState();
}

class _OrdersTabState extends State<OrdersTab> {
  int seg = 0;

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.of(context).padding.top;
    return AnimatedBuilder(
      animation: Store.i,
      builder: (_, __) {
        final s = Store.i;
        return ListView(physics: const BouncingScrollPhysics(), padding: EdgeInsets.fromLTRB(20, top + 14, 20, 140), children: [
          Text('My orders', style: Z.h(30, w: FontWeight.w900)),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(5),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
            child: LayoutBuilder(builder: (_, b) {
              final w = (b.maxWidth) / 2;
              return Stack(children: [
                AnimatedPositioned(
                  duration: const Duration(milliseconds: 380),
                  curve: Curves.easeOutBack,
                  left: seg * w,
                  top: 0,
                  bottom: 0,
                  width: w,
                  child: Container(decoration: BoxDecoration(color: Z.ink, borderRadius: BorderRadius.circular(16))),
                ),
                Row(children: [
                  for (var i = 0; i < 2; i++)
                    Expanded(
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () => setState(() => seg = i),
                        child: SizedBox(
                          height: 46,
                          child: Center(
                            child: AnimatedDefaultTextStyle(
                              duration: const Duration(milliseconds: 250),
                              style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w800, color: seg == i ? Colors.white : Z.sub),
                              child: Text(i == 0 ? 'Active${s.activeOrder != null ? ' (1)' : ''}' : 'History'),
                            ),
                          ),
                        ),
                      ),
                    ),
                ]),
              ]);
            }),
          ),
          const SizedBox(height: 18),
          if (seg == 0) ...[
            if (s.activeOrder == null)
              EmptyState(image: Img.stEmpty, title: 'No active orders', sub: 'When you place an order, you can track it live from here.', action: 'Order food', onAction: () => widget.onTab(0))
            else
              Reveal(
                child: Box(
                  onTap: () => go(context, const TrackingScreen()),
                  gradient: Z.gradDark,
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Row(children: [
                      Container(width: 64, height: 64, decoration: BoxDecoration(color: Colors.white.withValues(alpha: .1), borderRadius: BorderRadius.circular(18)), child: Image.asset(Img.dBurger)),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text('Burger Lab', style: Z.h(17, color: Colors.white)),
                          Text('#${s.activeOrder}', style: Z.t(12.5, color: Colors.white60)),
                        ]),
                      ),
                      Pulse(color: Z.green, size: 40, child: Container(width: 12, height: 12, decoration: const BoxDecoration(color: Z.green, shape: BoxShape.circle))),
                    ]),
                    const SizedBox(height: 16),
                    Text('On the way · arriving in ~20 min', style: Z.h(15, color: Z.yellow)),
                    const SizedBox(height: 10),
                    ClipRRect(borderRadius: BorderRadius.circular(8), child: const LinearProgressIndicator(value: .55, minHeight: 8, backgroundColor: Colors.white12, color: Z.green)),
                    const SizedBox(height: 16),
                    Row(children: [
                      Expanded(child: Btn(label: 'Track live', small: true, icon: Icons.near_me_rounded, onTap: () => go(context, const TrackingScreen()))),
                      const SizedBox(width: 10),
                      CircleBtn(icon: Icons.chat_bubble_rounded, bg: Colors.white12, fg: Colors.white, size: 48, onTap: () => go(context, const ChatScreen())),
                    ]),
                  ]),
                ),
              ),
          ] else ...[
            for (var i = 0; i < s.orders.length; i++) Reveal(delay: 70 * i, child: _OrderCard(s.orders[i])),
          ],
        ]);
      },
    );
  }
}

class _OrderCard extends StatelessWidget {
  final Order o;
  const _OrderCard(this.o);
  @override
  Widget build(BuildContext context) {
    final ok = o.status == 'Delivered';
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(24), boxShadow: Z.shadow(.04, 16, 6)),
      child: Column(children: [
        Row(children: [
          Container(width: 62, height: 62, decoration: BoxDecoration(color: Z.yellowSoft, borderRadius: BorderRadius.circular(16)), child: Padding(padding: const EdgeInsets.all(4), child: Image.asset(o.img))),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(o.restName, style: Z.h(15.5)),
              const SizedBox(height: 2),
              Text(o.date, style: Z.t(12)),
              const SizedBox(height: 6),
              Tag(o.status, icon: ok ? Icons.check_circle_rounded : Icons.cancel_rounded, color: ok ? Z.greenDeep : Z.red, bg: ok ? Z.greenSoft : Z.redSoft),
            ]),
          ),
          Text(Z.money(o.total), style: Z.h(16)),
        ]),
        const Padding(padding: EdgeInsets.symmetric(vertical: 12), child: Dashed()),
        for (final it in o.items) Align(alignment: Alignment.centerLeft, child: Padding(padding: const EdgeInsets.only(bottom: 3), child: Text(it, style: Z.t(13, color: Z.ink2)))),
        const SizedBox(height: 10),
        Row(children: [
          if (o.rating > 0) ...[Stars(o.rating, size: 15), const Spacer()] else if (ok) ...[Tap(onTap: () => go(context, const RateScreen()), child: Text('Rate order', style: Z.h(13, color: Z.orange))), const Spacer()] else const Spacer(),
          Tap(
            onTap: () => go(context, ReceiptScreen(o)),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(color: Z.bg, borderRadius: BorderRadius.circular(12)),
              child: Text('Receipt', style: Z.h(12.5, w: FontWeight.w700)),
            ),
          ),
          const SizedBox(width: 8),
          Tap(
            onTap: () {
              final r = rests.firstWhere((r) => r.name == o.restName);
              Store.i.add(r.menu.first);
              toast(context, 'Added to your bag', icon: Icons.replay_rounded);
              go(context, RestaurantScreen(r));
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(gradient: Z.grad, borderRadius: BorderRadius.circular(12)),
              child: Row(children: [const Icon(Icons.replay_rounded, color: Colors.white, size: 15), const SizedBox(width: 4), Text('Reorder', style: Z.h(12.5, color: Colors.white, w: FontWeight.w700))]),
            ),
          ),
        ]),
      ]),
    );
  }
}

class ReceiptScreen extends StatelessWidget {
  final Order o;
  const ReceiptScreen(this.o, {super.key});
  @override
  Widget build(BuildContext context) {
    final sub = o.total - 3.49;
    return Page2(
      title: 'Receipt',
      sub: '#${o.id}',
      actions: [CircleBtn(icon: Icons.ios_share_rounded, onTap: () => toast(context, 'Receipt shared'))],
      bottom: Row(children: [
        Expanded(child: GhostBtn(label: 'Get help', icon: Icons.help_outline_rounded, onTap: () => go(context, const ChatScreen(support: true)))),
        const SizedBox(width: 10),
        Expanded(child: Btn(label: 'Download PDF', small: true, icon: Icons.download_rounded, onTap: () => toast(context, 'Receipt saved to Downloads'))),
      ]),
      children: [
        Reveal(
          child: ClipPath(
            clipper: _Zig(),
            child: Container(
              color: Colors.white,
              padding: const EdgeInsets.fromLTRB(20, 26, 20, 34),
              child: Column(children: [
                Image.asset(Img.iconCustomer, width: 56),
                const SizedBox(height: 8),
                Text('Zingo', style: Z.h(22, color: Z.greenDeep, w: FontWeight.w900)),
                Text(o.date, style: Z.t(12.5)),
                const SizedBox(height: 16),
                Tag(o.status, color: o.status == 'Delivered' ? Z.greenDeep : Z.red, bg: o.status == 'Delivered' ? Z.greenSoft : Z.redSoft),
                const SizedBox(height: 18),
                Row(children: [Text(o.restName, style: Z.h(15)), const Spacer(), Text('#${o.id}', style: Z.t(12.5))]),
                const Padding(padding: EdgeInsets.symmetric(vertical: 12), child: Dashed()),
                for (final it in o.items) Padding(padding: const EdgeInsets.symmetric(vertical: 4), child: Row(children: [Expanded(child: Text(it, style: Z.t(13.5, color: Z.ink))), Text(Z.money(sub / o.items.length), style: Z.h(13.5, w: FontWeight.w700))])),
                const Padding(padding: EdgeInsets.symmetric(vertical: 12), child: Dashed()),
                _r('Subtotal', Z.money(sub)),
                _r('Delivery fee', Z.money(1.99)),
                _r('Service fee', Z.money(.99)),
                _r('Rider tip', Z.money(.51)),
                const Padding(padding: EdgeInsets.symmetric(vertical: 12), child: Dashed()),
                Row(children: [Text('Total paid', style: Z.h(17)), const Spacer(), Text(Z.money(o.total), style: Z.h(19))]),
                const SizedBox(height: 14),
                Row(children: [const Icon(Icons.credit_card_rounded, color: Z.sub, size: 18), const SizedBox(width: 6), Text('VISA •••• 4242', style: Z.t(13))]),
                const SizedBox(height: 18),
                Text('Thank you for ordering with Zingo!', style: Z.t(12.5)),
              ]),
            ),
          ),
        ),
      ],
    );
  }

  Widget _r(String a, String b) => Padding(padding: const EdgeInsets.symmetric(vertical: 4), child: Row(children: [Text(a, style: Z.t(13.5)), const Spacer(), Text(b, style: Z.h(13.5, w: FontWeight.w700))]));
}

class _Zig extends CustomClipper<Path> {
  @override
  Path getClip(Size s) {
    final p = Path()..moveTo(0, 0);
    const z = 12.0;
    for (double x = 0; x < s.width; x += z) {
      p.lineTo(x + z / 2, 8);
      p.lineTo(x + z, 0);
    }
    p.lineTo(s.width, s.height);
    for (double x = s.width; x > 0; x -= z) {
      p.lineTo(x - z / 2, s.height - 8);
      p.lineTo(x - z, s.height);
    }
    p.close();
    return p;
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> o) => false;
}
