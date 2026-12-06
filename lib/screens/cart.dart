import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../kit/kit.dart';
import '../data.dart';
import '../widgets.dart';
import 'checkout.dart';
import 'restaurant.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});
  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  final code = TextEditingController();
  bool cutlery = false;
  bool codeErr = false;
  final note = TextEditingController();

  @override
  void initState() {
    super.initState();
    code.text = Store.i.promo;
  }

  @override
  void dispose() {
    code.dispose();
    note.dispose();
    super.dispose();
  }

  void apply() {
    final c = code.text.trim().toUpperCase();
    FocusScope.of(context).unfocus();
    if (c == 'ZINGO50' || c == 'FREEDEL') {
      Store.i.promo = c;
      Store.i.ping();
      setState(() => codeErr = false);
      toast(context, 'Promo applied! You save ${Z.money(Store.i.discount)}', icon: Icons.celebration_rounded, color: Z.yellow);
    } else {
      HapticFeedback.heavyImpact();
      setState(() => codeErr = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Store.i,
      builder: (_, __) {
        final s = Store.i;
        if (s.cart.isEmpty) {
          return Scaffold(
            body: SafeArea(
              child: Column(children: [
                const TopBar('Your bag'),
                Expanded(child: EmptyState(image: Img.stEmpty, title: 'Your bag is empty', sub: 'Looks like you haven\'t added anything yet. Hungry?', action: 'Browse restaurants', onAction: () => Navigator.pop(context))),
              ]),
            ),
          );
        }
        final r = s.cartRest!;
        final freeAt = 30.0;
        final left = (freeAt - s.subtotal).clamp(0.0, freeAt).toDouble();
        return Page2(
          title: 'Your bag',
          sub: r.name,
          actions: [
            CircleBtn(
              icon: Icons.delete_outline_rounded,
              fg: Z.red,
              onTap: () async {
                if (await confirm(context, title: 'Clear your bag?', body: 'All items from ${r.name} will be removed.', yes: 'Clear', image: Img.stEmpty)) s.clear();
              },
            ),
          ],
          bottom: Row(children: [
            Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
              Text('Total', style: Z.t(12.5)),
              Text(Z.money(s.total), style: Z.h(22)),
            ]),
            const SizedBox(width: 16),
            Expanded(child: Btn(label: 'Checkout', icon: Icons.arrow_forward_rounded, onTap: () => go(context, const CheckoutScreen()))),
          ]),
          children: [
            // free delivery meter
            Reveal(
              child: Box(
                gradient: Z.gradMint,
                shadow: const [],
                padding: const EdgeInsets.all(14),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(children: [
                    const Icon(Icons.delivery_dining_rounded, color: Z.greenDeep),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        s.pro ? 'Free delivery with Zingo Pro' : (left <= 0 ? 'Yay! You unlocked free delivery' : 'Add ${Z.money(left)} more for free delivery'),
                        style: Z.h(13.5, w: FontWeight.w700),
                      ),
                    ),
                  ]),
                  const SizedBox(height: 10),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: TweenAnimationBuilder<double>(
                      tween: Tween(end: s.pro ? 1.0 : (s.subtotal / freeAt).clamp(0.0, 1.0).toDouble()),
                      duration: const Duration(milliseconds: 600),
                      builder: (_, v, __) => LinearProgressIndicator(value: v, minHeight: 9, backgroundColor: Colors.white, color: Z.green),
                    ),
                  ),
                ]),
              ),
            ),
            const SizedBox(height: 16),
            for (var i = 0; i < s.cart.length; i++)
              Reveal(
                delay: 60 * i,
                child: Dismissible(
                  key: ObjectKey(s.cart[i]),
                  direction: DismissDirection.endToStart,
                  background: Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.only(right: 24),
                    alignment: Alignment.centerRight,
                    decoration: BoxDecoration(color: Z.red, borderRadius: BorderRadius.circular(22)),
                    child: const Icon(Icons.delete_rounded, color: Colors.white, size: 28),
                  ),
                  onDismissed: (_) {
                    final l = s.cart[i];
                    s.setQty(l, 0);
                    ScaffoldMessenger.of(context).hideCurrentSnackBar();
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                      backgroundColor: Z.ink,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                      content: Text('${l.dish.name} removed', style: const TextStyle(fontWeight: FontWeight.w600)),
                      action: SnackBarAction(label: 'UNDO', textColor: Z.yellow, onPressed: () => s.add(l.dish, qty: l.qty, size: l.size, extras: l.extras, unit: l.unit)),
                    ));
                  },
                  child: _Line(s.cart[i]),
                ),
              ),
            Tap(
              onTap: () => goReplace(context, RestaurantScreen(r)),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(children: [
                  const Icon(Icons.add_circle_rounded, color: Z.greenDeep),
                  const SizedBox(width: 8),
                  Text('Add more items', style: Z.h(14.5, color: Z.greenDeep)),
                ]),
              ),
            ),
            const SizedBox(height: 14),
            Text('Goes well with', style: Z.h(17)),
            const SizedBox(height: 10),
            SizedBox(
              height: 168,
              child: ListView(
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                children: [
                  for (final d in [rests[0].menu[3], rests[7].menu[1], rests[0].menu[4], rests[7].menu[4]])
                    Container(
                      width: 132,
                      margin: const EdgeInsets.only(right: 10),
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Expanded(child: Center(child: Image.asset(d.img))),
                        Text(d.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: Z.h(12.5)),
                        const SizedBox(height: 4),
                        Row(children: [
                          Expanded(child: Text(Z.money(d.price), style: Z.h(13, color: Z.greenDeep))),
                          Tap(
                            onTap: () {
                              if (restOf(d).id != r.id) {
                                toast(context, '${d.name} is from ${restOf(d).name}', icon: Icons.info_rounded, color: Z.yellow);
                                return;
                              }
                              s.add(d);
                            },
                            child: Container(width: 28, height: 28, decoration: BoxDecoration(color: Z.green, borderRadius: BorderRadius.circular(10)), child: const Icon(Icons.add_rounded, color: Colors.white, size: 18)),
                          ),
                        ]),
                      ]),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            Box(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
              child: Column(children: [
                RowItem(icon: Icons.restaurant_rounded, title: 'Cutlery & napkins', sub: 'Help us reduce plastic', trailing: ZSwitch(cutlery, (v) => setState(() => cutlery = v))),
                RowItem(
                  icon: Icons.edit_note_rounded,
                  title: 'Note for restaurant',
                  sub: note.text.isEmpty ? 'Allergies, special requests' : note.text,
                  last: true,
                  onTap: () async {
                    await sheet(
                      context,
                      Padding(
                        padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
                        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text('Note for ${r.name}', style: Z.h(20)),
                          const SizedBox(height: 12),
                          ZField(hint: 'e.g. I am allergic to nuts', controller: note, lines: 3, autofocus: true),
                          const SizedBox(height: 14),
                          Btn(label: 'Save note', small: true, onTap: () => Navigator.pop(context)),
                        ]),
                      ),
                    );
                    setState(() {});
                  },
                ),
              ]),
            ),
            const SizedBox(height: 16),
            Text('Promo code', style: Z.h(17)),
            const SizedBox(height: 10),
            AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              padding: const EdgeInsets.only(left: 14, right: 6),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18), border: Border.all(color: codeErr ? Z.red : (s.promo.isNotEmpty ? Z.green : Z.line), width: 1.5)),
              child: Row(children: [
                Icon(Icons.confirmation_number_rounded, color: s.promo.isNotEmpty ? Z.green : Z.hint),
                const SizedBox(width: 10),
                Expanded(
                  child: TextField(
                    controller: code,
                    textCapitalization: TextCapitalization.characters,
                    style: Z.h(15, w: FontWeight.w700),
                    decoration: const InputDecoration(border: InputBorder.none, hintText: 'Try ZINGO50 or FREEDEL', hintStyle: TextStyle(color: Z.hint, fontWeight: FontWeight.w500)),
                  ),
                ),
                if (s.promo.isNotEmpty)
                  TextButton(
                    onPressed: () {
                      s.promo = '';
                      code.clear();
                      s.ping();
                    },
                    child: Text('Remove', style: Z.h(13, color: Z.red)),
                  )
                else
                  Padding(padding: const EdgeInsets.symmetric(vertical: 6), child: SizedBox(width: 88, child: Btn(label: 'Apply', small: true, onTap: apply))),
              ]),
            ),
            if (codeErr) Padding(padding: const EdgeInsets.only(top: 6, left: 6), child: Text('This code is not valid', style: Z.t(12.5, color: Z.red, w: FontWeight.w700))),
            const SizedBox(height: 18),
            Text('Tip your rider', style: Z.h(17)),
            const SizedBox(height: 4),
            Text('100% of the tip goes to your rider', style: Z.t(12.5)),
            const SizedBox(height: 10),
            Row(children: [
              for (final t in const [0.0, 1.0, 2.0, 3.0, 5.0])
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: Tap(
                      onTap: () {
                        s.tip = t;
                        s.ping();
                      },
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 220),
                        height: 48,
                        decoration: BoxDecoration(color: s.tip == t ? Z.green : Colors.white, borderRadius: BorderRadius.circular(15)),
                        child: Center(child: Text(t == 0 ? 'None' : Z.money(t).replaceAll('.00', ''), style: Z.h(13.5, color: s.tip == t ? Colors.white : Z.ink))),
                      ),
                    ),
                  ),
                ),
            ]),
            const SizedBox(height: 18),
            Box(
              child: Column(children: [
                _bill('Subtotal', Z.money(s.subtotal)),
                _bill('Delivery fee', s.delivery == 0 ? 'FREE' : Z.money(s.delivery), green: s.delivery == 0),
                _bill('Service fee', Z.money(s.service)),
                if (s.tip > 0) _bill('Rider tip', Z.money(s.tip)),
                if (s.discount > 0) _bill('Promo (${s.promo})', '-${Z.money(s.discount)}', green: true),
                const Padding(padding: EdgeInsets.symmetric(vertical: 10), child: Dashed()),
                Row(children: [Text('Total', style: Z.h(18)), const Spacer(), Text(Z.money(s.total), style: Z.h(20))]),
              ]),
            ),
          ],
        );
      },
    );
  }

  Widget _bill(String a, String b, {bool green = false}) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 5),
        child: Row(children: [Text(a, style: Z.t(14)), const Spacer(), Text(b, style: Z.h(14, color: green ? Z.greenDeep : Z.ink, w: FontWeight.w700))]),
      );
}

class _Line extends StatelessWidget {
  final CartLine l;
  const _Line(this.l);
  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(22)),
      child: Row(children: [
        Container(width: 74, height: 74, decoration: BoxDecoration(color: l.rest.tint, borderRadius: BorderRadius.circular(18)), child: Padding(padding: const EdgeInsets.all(5), child: Image.asset(l.dish.img))),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(l.dish.name, style: Z.h(14.5)),
            const SizedBox(height: 2),
            Text([l.size, ...l.extras].join(' · '), maxLines: 2, overflow: TextOverflow.ellipsis, style: Z.t(11.5)),
            const SizedBox(height: 6),
            Text(Z.money(l.total), style: Z.h(15, color: Z.greenDeep)),
          ]),
        ),
        Stepper2(l.qty, (v) => Store.i.setQty(l, v), dense: true),
      ]),
    );
  }
}
