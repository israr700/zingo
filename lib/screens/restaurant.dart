import 'package:flutter/material.dart';
import '../kit/kit.dart';
import '../data.dart';
import '../widgets.dart';
import 'dish.dart';
import 'cart.dart';

class RestaurantScreen extends StatefulWidget {
  final Rest r;
  const RestaurantScreen(this.r, {super.key});
  @override
  State<RestaurantScreen> createState() => _RestaurantScreenState();
}

class _RestaurantScreenState extends State<RestaurantScreen> with SingleTickerProviderStateMixin {
  final sc = ScrollController();
  late final AnimationController spin = AnimationController(vsync: this, duration: const Duration(seconds: 30))..repeat();
  bool delivery = true;
  int catIndex = 0;
  double off = 0;
  late final List<String> catsOf = widget.r.menu.map((d) => d.cat).toSet().toList();
  final keys = <String, GlobalKey>{};

  @override
  void initState() {
    super.initState();
    for (final c in catsOf) {
      keys[c] = GlobalKey();
    }
    sc.addListener(() => setState(() => off = sc.offset));
  }

  @override
  void dispose() {
    sc.dispose();
    spin.dispose();
    super.dispose();
  }

  void jump(int i) {
    setState(() => catIndex = i);
    final ctx = keys[catsOf[i]]?.currentContext;
    if (ctx != null) Scrollable.ensureVisible(ctx, duration: const Duration(milliseconds: 500), curve: Curves.easeOutCubic, alignment: .05);
  }

  void reviews() => sheet(
        context,
        ListView(shrinkWrap: true, padding: const EdgeInsets.fromLTRB(20, 14, 20, 24), children: [
          Text('Ratings & reviews', style: Z.h(22)),
          const SizedBox(height: 14),
          Row(children: [
            Column(children: [
              Text('${widget.r.rating}', style: Z.h(46, w: FontWeight.w900)),
              Stars(widget.r.rating, size: 17),
              const SizedBox(height: 4),
              Text('${Z.compact(widget.r.reviews)} ratings', style: Z.t(12)),
            ]),
            const SizedBox(width: 20),
            Expanded(
              child: Column(children: [
                for (final e in const [[5, .78], [4, .14], [3, .05], [2, .02], [1, .01]])
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 3),
                    child: Row(children: [
                      Text('${e[0]}', style: Z.h(12)),
                      const SizedBox(width: 8),
                      Expanded(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(6),
                          child: TweenAnimationBuilder<double>(
                            tween: Tween(begin: 0, end: e[1].toDouble()),
                            duration: const Duration(milliseconds: 900),
                            builder: (_, v, __) => LinearProgressIndicator(value: v, minHeight: 8, backgroundColor: Z.line, color: Z.yellowDeep),
                          ),
                        ),
                      ),
                    ]),
                  ),
              ]),
            ),
          ]),
          const SizedBox(height: 18),
          for (final rv in const [
            ['Sarah K.', 'Best burger in town! Arrived hot and the packaging was perfect.', '5', '2 days ago'],
            ['Omar F.', 'Great taste, rider was super friendly. Fries could be crispier.', '4', '1 week ago'],
            ['Lena P.', 'My weekly treat. Never disappoints.', '5', '2 weeks ago'],
          ])
            Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  Avatar(rv[0], size: 36, color: Z.blue),
                  const SizedBox(width: 10),
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(rv[0], style: Z.h(14)), Text(rv[3], style: Z.t(11.5))])),
                  Stars(double.parse(rv[2]), size: 14),
                ]),
                const SizedBox(height: 8),
                Text(rv[1], style: Z.t(13.5, color: Z.ink2)),
              ]),
            ),
        ]),
      );

  @override
  Widget build(BuildContext context) {
    final r = widget.r;
    final top = MediaQuery.of(context).padding.top;
    final collapsed = off > 230;
    return Scaffold(
      body: Stack(children: [
        CustomScrollView(controller: sc, physics: const BouncingScrollPhysics(), slivers: [
          SliverToBoxAdapter(
            child: SizedBox(
              height: 330 + top,
              child: Stack(clipBehavior: Clip.none, children: [
                Positioned.fill(
                  child: Container(
                    decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [r.tint, Color.lerp(r.tint, Z.bg, .6)!])),
                  ),
                ),
                Positioned(
                  right: -60,
                  top: top + 10,
                  child: AnimatedBuilder(
                    animation: spin,
                    builder: (_, child) => Transform.rotate(angle: spin.value * 6.283, child: child),
                    child: Container(
                      width: 300,
                      height: 300,
                      decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: Colors.white.withValues(alpha: .6), width: 2)),
                      child: Align(alignment: Alignment.topCenter, child: Container(width: 14, height: 14, decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle))),
                    ),
                  ),
                ),
                Positioned(
                  left: 0,
                  right: 0,
                  top: top + 50 - off * .3,
                  child: Reveal(scale: .7, child: Center(child: Floaty(amp: 7, child: Image.asset(r.img, height: 230)))),
                ),
              ]),
            ),
          ),
          SliverToBoxAdapter(
            child: Transform.translate(
              offset: const Offset(0, -40),
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 16),
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(28), boxShadow: Z.shadow(.08, 26, 10)),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(children: [
                    Expanded(child: Text(r.name, style: Z.h(24, w: FontWeight.w900))),
                    if (r.pro) const Tag('PRO', icon: Icons.workspace_premium_rounded, color: Z.ink, bg: Z.yellow),
                  ]),
                  const SizedBox(height: 4),
                  Text('${r.cuisine}  ·  ${r.address}', style: Z.t(13)),
                  const SizedBox(height: 14),
                  Row(children: [
                    Tap(
                      onTap: reviews,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(color: Z.yellowSoft, borderRadius: BorderRadius.circular(12)),
                        child: Row(children: [
                          const Icon(Icons.star_rounded, color: Z.yellowDeep, size: 18),
                          Text(' ${r.rating}', style: Z.h(14)),
                          Text('  ${Z.compact(r.reviews)} reviews', style: Z.t(12, w: FontWeight.w600)),
                          const Icon(Icons.chevron_right_rounded, size: 16, color: Z.sub),
                        ]),
                      ),
                    ),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(color: Z.bg, borderRadius: BorderRadius.circular(14)),
                      child: Row(children: [
                        for (final m in const ['Delivery', 'Pickup'])
                          Tap(
                            onTap: () => setState(() => delivery = m == 'Delivery'),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 250),
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                              decoration: BoxDecoration(color: (m == 'Delivery') == delivery ? Z.ink : Colors.transparent, borderRadius: BorderRadius.circular(11)),
                              child: Text(m, style: Z.h(12.5, color: (m == 'Delivery') == delivery ? Colors.white : Z.sub, w: FontWeight.w700)),
                            ),
                          ),
                      ]),
                    ),
                  ]),
                  const SizedBox(height: 16),
                  Row(children: [
                    _stat(Icons.schedule_rounded, delivery ? r.time : '10-15 min', delivery ? 'Delivery' : 'Pickup'),
                    _stat(Icons.delivery_dining_rounded, r.fee == 0 || !delivery ? 'Free' : Z.money(r.fee), 'Fee'),
                    _stat(Icons.near_me_rounded, '${r.km} km', 'Distance'),
                    _stat(Icons.payments_rounded, '\$\$', 'Price'),
                  ]),
                ]),
              ),
            ),
          ),
          if (r.offer.isNotEmpty)
            SliverToBoxAdapter(
              child: SizedBox(
                height: 86,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  physics: const BouncingScrollPhysics(),
                  children: [
                    for (final o in [r.offer, 'Free delivery over \$30', '10% OFF with Zingo Pro'])
                      Container(
                        margin: const EdgeInsets.only(right: 10),
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        decoration: BoxDecoration(color: Z.orangeSoft, borderRadius: BorderRadius.circular(18), border: Border.all(color: Z.orange.withValues(alpha: .3))),
                        child: Row(children: [
                          const Icon(Icons.local_offer_rounded, color: Z.orange),
                          const SizedBox(width: 8),
                          Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.start, children: [Text(o, style: Z.h(13.5)), Text('Auto applied at checkout', style: Z.t(11))]),
                        ]),
                      ),
                  ],
                ),
              ),
            ),
          SliverPersistentHeader(pinned: true, delegate: _Tabs(catsOf, catIndex, jump, top + 60, r.menu.length)),
          for (final c in catsOf) ...[
            SliverToBoxAdapter(
              child: Padding(
                key: keys[c],
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 8),
                child: Text(c, style: Z.h(19)),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  for (final d in r.menu.where((d) => d.cat == c)) _DishRow(d),
                ]),
              ),
            ),
          ],
          const SliverToBoxAdapter(child: SizedBox(height: 140)),
        ]),
        // floating header
        Positioned(
          left: 0,
          right: 0,
          top: 0,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            padding: EdgeInsets.fromLTRB(14, top + 6, 14, 8),
            decoration: BoxDecoration(color: collapsed ? Colors.white : Colors.transparent, boxShadow: collapsed ? Z.shadow(.06, 12, 4) : null),
            child: Row(children: [
              CircleBtn(icon: Icons.arrow_back_rounded, onTap: () => Navigator.pop(context)),
              const SizedBox(width: 10),
              Expanded(
                child: AnimatedOpacity(
                  duration: const Duration(milliseconds: 250),
                  opacity: collapsed ? 1.0 : 0.0,
                  child: Text(r.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: Z.h(17)),
                ),
              ),
              CircleBtn(icon: Icons.search_rounded, onTap: () => toast(context, 'Search in ${r.name}')),
              const SizedBox(width: 8),
              CircleBtn(icon: Icons.ios_share_rounded, onTap: () => toast(context, 'Link copied to share')),
              const SizedBox(width: 8),
              AnimatedBuilder(
                animation: Store.i,
                builder: (_, __) => FavHeart(on: Store.i.favRests.contains(r.id), size: 46, onTap: () {
                  Store.i.toggleFavRest(r.id);
                  toast(context, Store.i.favRests.contains(r.id) ? 'Saved to favourites' : 'Removed from favourites', icon: Icons.favorite_rounded, color: Z.red);
                }),
              ),
            ]),
          ),
        ),
        // bag bar
        Positioned(
          left: 16,
          right: 16,
          bottom: 16 + MediaQuery.of(context).padding.bottom,
          child: AnimatedBuilder(
            animation: Store.i,
            builder: (_, __) {
              final s = Store.i;
              final show = s.count > 0 && s.cartRest?.id == r.id;
              return AnimatedSlide(
                duration: const Duration(milliseconds: 400),
                curve: Curves.easeOutBack,
                offset: show ? Offset.zero : const Offset(0, 2),
                child: Btn(
                  label: 'View bag  ·  ${s.count} item${s.count == 1 ? '' : 's'}',
                  icon: Icons.shopping_bag_rounded,
                  trailing: Text(Z.money(s.subtotal), style: Z.h(16, color: Z.yellow)),
                  onTap: show ? () => go(context, const CartScreen()) : null,
                ),
              );
            },
          ),
        ),
      ]),
    );
  }

  Widget _stat(IconData i, String a, String b) => Expanded(
        child: Column(children: [
          Icon(i, color: Z.greenDeep, size: 20),
          const SizedBox(height: 4),
          Text(a, style: Z.h(13.5)),
          Text(b, style: Z.t(11)),
        ]),
      );
}

class _Tabs extends SliverPersistentHeaderDelegate {
  final List<String> cats;
  final int index;
  final ValueChanged<int> onTap;
  final double band;
  final int items;
  _Tabs(this.cats, this.index, this.onTap, this.band, this.items);
  @override
  double get minExtent => band + 58;
  @override
  double get maxExtent => band + 58;
  @override
  Widget build(BuildContext context, double shrink, bool overlaps) {
    return Container(
      color: Z.bg,
      child: Column(children: [
        SizedBox(
          height: band,
          child: Align(
            alignment: Alignment.bottomLeft,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 4),
              child: Row(children: [
                Text('Menu', style: Z.h(24, w: FontWeight.w900)),
                const Spacer(),
                Tag('$items items', icon: Icons.restaurant_menu_rounded),
              ]),
            ),
          ),
        ),
        SizedBox(
          height: 58,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            children: [
              for (var i = 0; i < cats.length; i++) Padding(padding: const EdgeInsets.only(right: 8), child: ZChip(cats[i], on: i == index, onTap: () => onTap(i))),
            ],
          ),
        ),
      ]),
    );
  }

  @override
  bool shouldRebuild(covariant _Tabs o) => o.index != index || o.band != band;
}

class _DishRow extends StatelessWidget {
  final Dish d;
  const _DishRow(this.d);
  @override
  Widget build(BuildContext context) {
    return Tap(
      scale: .98,
      onTap: () => go(context, DishScreen(d)),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(24)),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Wrap(spacing: 6, runSpacing: 4, children: [
                if (d.popular) const Tag('Bestseller', icon: Icons.local_fire_department_rounded, color: Z.orange, bg: Z.orangeSoft),
                if (d.veg) const Tag('Veg', icon: Icons.eco_rounded),
                if (d.spicy) const Tag('Spicy', icon: Icons.whatshot_rounded, color: Z.red, bg: Z.redSoft),
              ]),
              if (d.popular || d.veg || d.spicy) const SizedBox(height: 8),
              Text(d.name, style: Z.h(16)),
              const SizedBox(height: 4),
              Text(d.desc, maxLines: 2, overflow: TextOverflow.ellipsis, style: Z.t(12.5)),
              const SizedBox(height: 10),
              Row(children: [
                Text(Z.money(d.price), style: Z.h(16, color: Z.greenDeep)),
                const SizedBox(width: 10),
                const Icon(Icons.star_rounded, color: Z.yellowDeep, size: 15),
                Text(' ${d.rating}', style: Z.h(12)),
                const SizedBox(width: 8),
                Text('${d.cal} kcal', style: Z.t(12)),
              ]),
            ]),
          ),
          const SizedBox(width: 12),
          SizedBox(
            width: 118,
            height: 118,
            child: Stack(clipBehavior: Clip.none, children: [
              Container(decoration: BoxDecoration(color: restOf(d).tint.withValues(alpha: .6), borderRadius: BorderRadius.circular(22))),
              Positioned.fill(child: Padding(padding: const EdgeInsets.all(6), child: Image.asset(d.img, fit: BoxFit.contain))),
              Positioned(right: -4, bottom: -8, child: AddBtn(d)),
            ]),
          ),
        ]),
      ),
    );
  }
}
