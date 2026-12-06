import 'dart:async';
import 'package:flutter/material.dart';
import '../kit/kit.dart';
import '../data.dart';
import '../widgets.dart';
import 'search.dart';
import 'explore.dart';
import 'restaurant.dart';
import 'account.dart';

class HomeTab extends StatefulWidget {
  final ValueChanged<int> onTab;
  const HomeTab({super.key, required this.onTab});
  @override
  State<HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends State<HomeTab> {
  final pc = PageController(viewportFraction: .9);
  int promo = 0;
  Timer? auto;

  static const promos = [
    ['50% OFF', 'your first order', 'ZINGO50', Img.dBurger],
    ['Free delivery', 'all weekend long', 'FREEDEL', Img.dPizza],
    ['Biryani Fest', 'up to 30% off', 'ROYAL30', Img.dBiryani],
  ];
  static const grads = [Z.grad, Z.gradDark, Z.gradSun];

  @override
  void initState() {
    super.initState();
    auto = Timer.periodic(const Duration(milliseconds: 3800), (_) {
      if (!mounted || !pc.hasClients) return;
      pc.animateToPage((promo + 1) % promos.length, duration: const Duration(milliseconds: 700), curve: Curves.easeOutCubic);
    });
  }

  @override
  void dispose() {
    auto?.cancel();
    pc.dispose();
    super.dispose();
  }

  String get greet {
    final h = DateTime.now().hour;
    if (h < 12) return 'Good morning';
    if (h < 17) return 'Good afternoon';
    return 'Good evening';
  }

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.of(context).padding.top;
    final s = Store.i;
    final trending = allDishes.where((d) => d.popular).toList();
    return RefreshIndicator(
      color: Z.green,
      onRefresh: () => Future.delayed(const Duration(milliseconds: 900)),
      child: CustomScrollView(physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()), slivers: [
        SliverToBoxAdapter(
          child: Container(
            padding: EdgeInsets.fromLTRB(20, top + 10, 20, 0),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Expanded(
                  child: Tap(
                    onTap: () => pickAddress(context).then((_) => setState(() {})),
                    child: Row(children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(color: Z.greenSoft, borderRadius: BorderRadius.circular(15)),
                        child: const Icon(Icons.location_on_rounded, color: Z.greenDeep),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Row(children: [
                            Text('Deliver to ${s.addresses[s.addr].label}', style: Z.t(12, w: FontWeight.w700)),
                            const Icon(Icons.keyboard_arrow_down_rounded, size: 18, color: Z.sub),
                          ]),
                          Text(s.addresses[s.addr].line, maxLines: 1, overflow: TextOverflow.ellipsis, style: Z.h(14.5)),
                        ]),
                      ),
                    ]),
                  ),
                ),
                CircleBtn(icon: Icons.notifications_none_rounded, badge: s.notifs.where((n) => !n.read).length, onTap: () => go(context, const NotificationsScreen()).then((_) => setState(() {}))),
              ]),
              const SizedBox(height: 22),
              Reveal(
                child: Text.rich(TextSpan(text: '$greet, ${s.name.split(' ').first}\n', style: Z.t(15, w: FontWeight.w600), children: [
                  TextSpan(text: 'What are you craving\ntoday?', style: Z.h(30, w: FontWeight.w900)),
                ])),
              ),
              const SizedBox(height: 18),
              Reveal(
                delay: 80,
                child: Tap(
                  scale: .98,
                  onTap: () => go(context, const SearchScreen()),
                  child: Container(
                    height: 58,
                    padding: const EdgeInsets.only(left: 18, right: 6),
                    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), boxShadow: Z.shadow(.06, 20, 8)),
                    child: Row(children: [
                      const Icon(Icons.search_rounded, color: Z.hint),
                      const SizedBox(width: 10),
                      Expanded(child: Text('Search dishes, restaurants...', style: Z.t(14.5, color: Z.hint))),
                      Container(
                        width: 46,
                        height: 46,
                        decoration: BoxDecoration(gradient: Z.grad, borderRadius: BorderRadius.circular(15)),
                        child: const Icon(Icons.tune_rounded, color: Colors.white),
                      ),
                    ]),
                  ),
                ),
              ),
            ]),
          ),
        ),
        // promo carousel
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.only(top: 22),
            child: SizedBox(
              height: 178,
              child: PageView.builder(
                controller: pc,
                itemCount: promos.length,
                onPageChanged: (i) => setState(() => promo = i),
                itemBuilder: (_, i) {
                  final p = promos[i];
                  final dark = i == 1;
                  return AnimatedBuilder(
                    animation: pc,
                    builder: (_, child) {
                      double d = 0;
                      if (pc.hasClients && pc.position.haveDimensions) d = (pc.page ?? 0) - i;
                      return Transform.scale(scale: 1 - d.abs() * .06, child: child);
                    },
                    child: Container(
                      margin: const EdgeInsets.symmetric(horizontal: 6),
                      decoration: BoxDecoration(gradient: grads[i], borderRadius: BorderRadius.circular(28), boxShadow: Z.shadow(.12, 22, 10)),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(28),
                        child: Stack(children: [
                          Positioned(right: -30, top: -30, child: Container(width: 170, height: 170, decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.white.withValues(alpha: .12)))),
                          Positioned(right: -22, bottom: -18, child: Floaty(amp: 6, rotate: .1, child: Image.asset(p[3], width: 172))),
                          Padding(
                            padding: const EdgeInsets.all(20),
                            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                              SizedBox(width: 175, child: FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: Text(p[0], maxLines: 1, style: Z.h(30, color: dark ? Z.yellow : (i == 2 ? Z.ink : Colors.white), w: FontWeight.w800)))),
                              Text(p[1], style: Z.t(14, color: dark || i == 0 ? Colors.white.withValues(alpha: .85) : Z.ink2, w: FontWeight.w600)),
                              const Spacer(),
                              Tap(
                                onTap: () {
                                  Store.i.promo = p[2];
                                  Store.i.ping();
                                  toast(context, 'Code ${p[2]} saved for checkout', icon: Icons.local_offer_rounded, color: Z.yellow);
                                },
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                  decoration: BoxDecoration(color: dark ? Z.green : Z.ink, borderRadius: BorderRadius.circular(14)),
                                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                                    Text('Use code ', style: Z.t(12, color: Colors.white70, w: FontWeight.w600)),
                                    Text(p[2], style: Z.h(13, color: Colors.white)),
                                  ]),
                                ),
                              ),
                            ]),
                          ),
                        ]),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              for (var i = 0; i < promos.length; i++)
                AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  margin: const EdgeInsets.symmetric(horizontal: 3),
                  width: i == promo ? 22 : 7,
                  height: 7,
                  decoration: BoxDecoration(color: i == promo ? Z.green : Z.line, borderRadius: BorderRadius.circular(8)),
                ),
            ]),
          ),
        ),
        // categories
        SliverToBoxAdapter(child: SectionHead('Categories', action: 'See all', onAction: () => widget.onTab(1))),
        SliverToBoxAdapter(
          child: SizedBox(
            height: 108,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 14),
              itemCount: cats.length,
              itemBuilder: (_, i) => Reveal(
                delay: 60 * i,
                dx: 30,
                dy: 0,
                child: Tap(
                  onTap: () => go(context, CategoryScreen(cats[i])),
                  child: Container(
                    width: 80,
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    child: Column(children: [
                      Container(
                        width: 72,
                        height: 72,
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(24), boxShadow: Z.shadow(.05, 14, 6)),
                        child: Image.asset(cats[i].img),
                      ),
                      const SizedBox(height: 7),
                      Text(cats[i].name, style: Z.h(12.5, w: FontWeight.w700)),
                    ]),
                  ),
                ),
              ),
            ),
          ),
        ),
        // pro banner
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
            child: Tap(
              scale: .98,
              onTap: () => go(context, const ProScreen()),
              child: Container(
                height: 104,
                decoration: BoxDecoration(gradient: Z.gradDark, borderRadius: BorderRadius.circular(26)),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(26),
                  child: Shine(
                    opacity: .12,
                    child: Row(children: [
                      const SizedBox(width: 10),
                      Floaty(amp: 5, child: Image.asset(Img.rwMedal, width: 84)),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center, children: [
                          Row(children: [
                            Text('Zingo ', style: Z.h(18, color: Colors.white)),
                            Text('PRO', style: Z.h(18, color: Z.yellow, w: FontWeight.w900)),
                          ]),
                          const SizedBox(height: 3),
                          Text('Free delivery + extra deals on every order', style: Z.t(12.5, color: Colors.white70)),
                        ]),
                      ),
                      Container(
                        margin: const EdgeInsets.only(right: 14),
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                        decoration: BoxDecoration(color: Z.yellow, borderRadius: BorderRadius.circular(14)),
                        child: Text('Try free', style: Z.h(12.5)),
                      ),
                    ]),
                  ),
                ),
              ),
            ),
          ),
        ),
        SliverToBoxAdapter(child: SectionHead('Popular near you', sub: 'Top rated within 3 km', action: 'View all', onAction: () => widget.onTab(1))),
        SliverToBoxAdapter(
          child: SizedBox(
            height: 262,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 14),
              itemCount: 6,
              separatorBuilder: (_, __) => const SizedBox(width: 14),
              itemBuilder: (_, i) => Reveal(delay: 90 * i, dx: 40, dy: 0, child: RestCard(rests[i])),
            ),
          ),
        ),
        SliverToBoxAdapter(child: SectionHead('Trending dishes', sub: 'Most ordered this week', action: 'See all', onAction: () => go(context, const SearchScreen()))),
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          sliver: SliverGrid(
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, mainAxisSpacing: 14, crossAxisSpacing: 14, childAspectRatio: .72),
            delegate: SliverChildBuilderDelegate((_, i) => Reveal(delay: 70 * (i % 4), child: DishCard(trending[i])), childCount: trending.length > 8 ? 8 : trending.length),
          ),
        ),
        SliverToBoxAdapter(child: SectionHead('Fastest delivery', sub: 'At your door in under 25 minutes')),
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          sliver: SliverList(
            delegate: SliverChildListDelegate([
              for (final r in [...rests]..sort((a, b) => a.mins.compareTo(b.mins)))
                if (r.mins <= 22) RestRow(r),
            ]),
          ),
        ),
        SliverToBoxAdapter(child: SectionHead('Order again', action: 'History', onAction: () => widget.onTab(2))),
        SliverToBoxAdapter(
          child: SizedBox(
            height: 92,
            child: ListView(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 20),
              children: [
                for (final o in s.orders.where((o) => o.status == 'Delivered'))
                  Tap(
                    onTap: () => go(context, RestaurantScreen(rests.firstWhere((r) => r.name == o.restName))),
                    child: Container(
                      width: 230,
                      margin: const EdgeInsets.only(right: 12),
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(22)),
                      child: Row(children: [
                        Container(width: 66, height: 66, decoration: BoxDecoration(color: Z.yellowSoft, borderRadius: BorderRadius.circular(16)), child: Padding(padding: const EdgeInsets.all(4), child: Image.asset(o.img))),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center, children: [
                            Text(o.restName, maxLines: 1, overflow: TextOverflow.ellipsis, style: Z.h(14)),
                            Text(o.items.first, maxLines: 1, overflow: TextOverflow.ellipsis, style: Z.t(11.5)),
                            const SizedBox(height: 4),
                            Row(children: [const Icon(Icons.replay_rounded, size: 14, color: Z.greenDeep), Text(' Reorder', style: Z.h(12, color: Z.greenDeep))]),
                          ]),
                        ),
                      ]),
                    ),
                  ),
              ],
            ),
          ),
        ),
        const SliverToBoxAdapter(child: SizedBox(height: 200)),
      ]),
    );
  }
}
