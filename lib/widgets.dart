import 'package:flutter/material.dart';
import 'kit/kit.dart';
import 'data.dart';
import 'screens/restaurant.dart';
import 'screens/dish.dart';

/// Heart that pops when toggled
class FavHeart extends StatelessWidget {
  final bool on;
  final VoidCallback onTap;
  final double size;
  const FavHeart({super.key, required this.on, required this.onTap, this.size = 36});
  @override
  Widget build(BuildContext context) {
    return Tap(
      onTap: onTap,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(color: Colors.white.withValues(alpha: .92), shape: BoxShape.circle, boxShadow: Z.shadow(.08, 10, 4)),
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 300),
          transitionBuilder: (c, a) => ScaleTransition(scale: CurvedAnimation(parent: a, curve: Curves.elasticOut), child: c),
          child: Icon(on ? Icons.favorite_rounded : Icons.favorite_border_rounded, key: ValueKey(on), color: on ? Z.red : Z.ink, size: size * .5),
        ),
      ),
    );
  }
}

/// Wide card used in horizontal lists
class RestCard extends StatelessWidget {
  final Rest r;
  final double width;
  const RestCard(this.r, {super.key, this.width = 268});
  @override
  Widget build(BuildContext context) {
    return Tap(
      scale: .97,
      onTap: () => go(context, RestaurantScreen(r)),
      child: Container(
        width: width,
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(26), boxShadow: Z.shadow(.06, 20, 8)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          SizedBox(
            height: 150,
            child: Stack(clipBehavior: Clip.none, children: [
              Positioned.fill(
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(26)),
                    gradient: LinearGradient(colors: [r.tint, Color.lerp(r.tint, Colors.white, .55)!], begin: Alignment.topLeft, end: Alignment.bottomRight),
                  ),
                ),
              ),
              Positioned(right: -14, top: -6, child: Container(width: 120, height: 120, decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.white.withValues(alpha: .35)))),
              Positioned(right: 6, bottom: 4, top: 8, child: Image.asset(r.img, width: 168, fit: BoxFit.contain)),
              if (r.offer.isNotEmpty)
                Positioned(
                  left: 12,
                  top: 12,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                    decoration: BoxDecoration(color: Z.ink, borderRadius: BorderRadius.circular(10)),
                    child: Row(mainAxisSize: MainAxisSize.min, children: [
                      const Icon(Icons.local_offer_rounded, color: Z.yellow, size: 13),
                      const SizedBox(width: 4),
                      Text(r.offer, style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w800)),
                    ]),
                  ),
                ),
              if (r.pro) const Positioned(left: 12, bottom: 12, child: Tag('PRO · Free delivery', icon: Icons.workspace_premium_rounded, color: Z.ink, bg: Z.yellow)),
              Positioned(
                right: 10,
                top: 10,
                child: AnimatedBuilder(
                  animation: Store.i,
                  builder: (_, __) => FavHeart(on: Store.i.favRests.contains(r.id), onTap: () => Store.i.toggleFavRest(r.id), size: 34),
                ),
              ),
            ]),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Expanded(child: Text(r.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: Z.h(16.5))),
                const Icon(Icons.star_rounded, color: Z.yellowDeep, size: 18),
                Text(' ${r.rating}', style: Z.h(13.5, w: FontWeight.w800)),
                Text(' (${Z.compact(r.reviews)})', style: Z.t(12)),
              ]),
              const SizedBox(height: 4),
              Text(r.cuisine, style: Z.t(12.5)),
              const SizedBox(height: 10),
              Row(children: [
                const Icon(Icons.schedule_rounded, size: 15, color: Z.greenDeep),
                Text(' ${r.time}', style: Z.h(12.5, w: FontWeight.w700)),
                const SizedBox(width: 12),
                const Icon(Icons.delivery_dining_rounded, size: 16, color: Z.greenDeep),
                Text(r.fee == 0 ? ' Free' : ' ${Z.money(r.fee)}', style: Z.h(12.5, w: FontWeight.w700, color: r.fee == 0 ? Z.greenDeep : Z.ink)),
                const SizedBox(width: 12),
                const Icon(Icons.near_me_rounded, size: 14, color: Z.hint),
                Text(' ${r.km} km', style: Z.t(12.5)),
              ]),
            ]),
          ),
        ]),
      ),
    );
  }
}

/// Grid card for a dish
class DishCard extends StatelessWidget {
  final Dish d;
  const DishCard(this.d, {super.key});
  @override
  Widget build(BuildContext context) {
    final r = restOf(d);
    return Tap(
      scale: .96,
      onTap: () => go(context, DishScreen(d)),
      child: Container(
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(26), boxShadow: Z.shadow(.06, 20, 8)),
        padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(
            child: Stack(children: [
              Positioned.fill(
                child: Container(decoration: BoxDecoration(color: r.tint.withValues(alpha: .55), borderRadius: BorderRadius.circular(20))),
              ),
              Positioned.fill(child: Padding(padding: const EdgeInsets.all(6), child: Image.asset(d.img, fit: BoxFit.contain))),
              if (d.popular) const Positioned(left: 6, top: 6, child: Tag('Bestseller', color: Z.ink, bg: Z.yellow, icon: Icons.local_fire_department_rounded)),
            ]),
          ),
          const SizedBox(height: 10),
          Text(d.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: Z.h(14.5)),
          const SizedBox(height: 2),
          Text(r.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: Z.t(11.5)),
          const SizedBox(height: 8),
          Row(children: [
            Expanded(child: FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: Text(Z.money(d.price), maxLines: 1, style: Z.h(16, color: Z.greenDeep)))),
            const SizedBox(width: 4),
            AddBtn(d),
          ]),
        ]),
      ),
    );
  }
}

/// + button that turns into a stepper when the dish is in the bag
class AddBtn extends StatelessWidget {
  final Dish d;
  const AddBtn(this.d, {super.key});
  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Store.i,
      builder: (_, __) {
        final q = Store.i.qtyOf(d);
        return AnimatedSwitcher(
          duration: const Duration(milliseconds: 280),
          transitionBuilder: (c, a) => ScaleTransition(scale: a, child: c),
          child: q == 0
              ? Tap(
                  key: const ValueKey('add'),
                  onTap: () {
                    final other = Store.i.cartRest;
                    if (other != null && other.id != restOf(d).id) {
                      toast(context, 'New bag started for ${restOf(d).name}', icon: Icons.shopping_bag_rounded);
                    }
                    Store.i.add(d);
                  },
                  child: Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(gradient: Z.grad, borderRadius: BorderRadius.circular(13), boxShadow: Z.glow(Z.green, .3)),
                    child: const Icon(Icons.add_rounded, color: Colors.white, size: 22),
                  ),
                )
              : Container(
                  key: const ValueKey('step'),
                  padding: const EdgeInsets.all(3),
                  decoration: BoxDecoration(color: Z.greenSoft, borderRadius: BorderRadius.circular(14)),
                  child: Stepper2(q, (v) => v > q ? Store.i.add(d) : Store.i.dec(d), dense: true),
                ),
        );
      },
    );
  }
}

/// Small restaurant row (lists)
class RestRow extends StatelessWidget {
  final Rest r;
  const RestRow(this.r, {super.key});
  @override
  Widget build(BuildContext context) {
    return Tap(
      scale: .98,
      onTap: () => go(context, RestaurantScreen(r)),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(22), boxShadow: Z.shadow(.04, 16, 6)),
        child: Row(children: [
          Container(
            width: 86,
            height: 86,
            decoration: BoxDecoration(color: r.tint, borderRadius: BorderRadius.circular(18)),
            child: Padding(padding: const EdgeInsets.all(6), child: Image.asset(r.img, fit: BoxFit.contain)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Expanded(child: Text(r.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: Z.h(15.5))),
                if (r.pro) const Icon(Icons.workspace_premium_rounded, color: Z.yellowDeep, size: 18),
              ]),
              const SizedBox(height: 3),
              Text(r.cuisine, style: Z.t(12.5)),
              const SizedBox(height: 8),
              Row(children: [
                const Icon(Icons.star_rounded, color: Z.yellowDeep, size: 16),
                Text(' ${r.rating}', style: Z.h(12.5, w: FontWeight.w800)),
                const SizedBox(width: 10),
                const Icon(Icons.schedule_rounded, color: Z.hint, size: 14),
                Text(' ${r.time}', style: Z.t(12.5)),
                const SizedBox(width: 10),
                Text(r.fee == 0 ? 'Free delivery' : Z.money(r.fee), style: Z.h(12, color: r.fee == 0 ? Z.greenDeep : Z.sub, w: FontWeight.w700)),
              ]),
              if (r.offer.isNotEmpty) ...[const SizedBox(height: 8), Tag(r.offer, icon: Icons.local_offer_rounded, color: Z.orange, bg: Z.orangeSoft)],
            ]),
          ),
        ]),
      ),
    );
  }
}

/// Address picker sheet
Future<void> pickAddress(BuildContext context) => sheet(
      context,
      StatefulBuilder(builder: (ctx, ss) {
        final s = Store.i;
        return ListView(shrinkWrap: true, padding: const EdgeInsets.fromLTRB(20, 16, 20, 20), children: [
          Text('Deliver to', style: Z.h(22)),
          const SizedBox(height: 4),
          Text('Choose a saved address or add a new one', style: Z.t(13.5)),
          const SizedBox(height: 16),
          for (var i = 0; i < s.addresses.length; i++)
            Tap(
              onTap: () {
                s.addr = i;
                s.ping();
                ss(() {});
                Navigator.pop(ctx);
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: s.addr == i ? Z.green : Colors.transparent, width: 2),
                ),
                child: Row(children: [
                  IconTile(s.addresses[i].icon, color: s.addr == i ? Z.greenDeep : Z.sub),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(s.addresses[i].label, style: Z.h(15)),
                      Text(s.addresses[i].line, style: Z.t(12.5)),
                    ]),
                  ),
                  Icon(s.addr == i ? Icons.radio_button_checked_rounded : Icons.radio_button_off_rounded, color: s.addr == i ? Z.green : Z.hint),
                ]),
              ),
            ),
          const SizedBox(height: 6),
          GhostBtn(label: 'Use current location', icon: Icons.my_location_rounded, color: Z.greenDeep, onTap: () {
            Navigator.pop(ctx);
            toast(context, 'Location updated');
          }),
        ]);
      }),
    );
