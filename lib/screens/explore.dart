import 'package:flutter/material.dart';
import '../kit/kit.dart';
import '../data.dart';
import '../widgets.dart';
import 'restaurant.dart';
import 'search.dart';

class ExploreTab extends StatefulWidget {
  const ExploreTab({super.key});
  @override
  State<ExploreTab> createState() => _ExploreTabState();
}

class _ExploreTabState extends State<ExploreTab> {
  final Set<String> f = {};
  String cuisine = 'All';
  String sort = 'Recommended';
  RangeValues price = const RangeValues(0, 4);

  List<Rest> get list {
    var l = rests.where((r) {
      if (cuisine != 'All' && !r.tags.contains(cuisine)) return false;
      if (f.contains('4.5+') && r.rating < 4.7) return false;
      if (f.contains('Fast') && r.mins > 22) return false;
      if (f.contains('Free delivery') && r.fee > 0) return false;
      if (f.contains('Offers') && r.offer.isEmpty) return false;
      if (f.contains('Pro') && !r.pro) return false;
      return true;
    }).toList();
    if (sort == 'Rating') l.sort((a, b) => b.rating.compareTo(a.rating));
    if (sort == 'Delivery time') l.sort((a, b) => a.mins.compareTo(b.mins));
    if (sort == 'Distance') l.sort((a, b) => a.km.compareTo(b.km));
    if (sort == 'Delivery fee') l.sort((a, b) => a.fee.compareTo(b.fee));
    return l;
  }

  void sortSheet() async {
    const opts = ['Recommended', 'Rating', 'Delivery time', 'Distance', 'Delivery fee'];
    final r = await sheet<String>(
      context,
      ListView(shrinkWrap: true, padding: const EdgeInsets.fromLTRB(20, 14, 20, 20), children: [
        Text('Sort by', style: Z.h(22)),
        const SizedBox(height: 12),
        for (final o in opts)
          Tap(
            onTap: () => Navigator.pop(context, o),
            child: Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18), border: Border.all(color: o == sort ? Z.green : Colors.transparent, width: 2)),
              child: Row(children: [
                Expanded(child: Text(o, style: Z.h(15, w: FontWeight.w700))),
                Icon(o == sort ? Icons.radio_button_checked_rounded : Icons.radio_button_off_rounded, color: o == sort ? Z.green : Z.hint),
              ]),
            ),
          ),
      ]),
    );
    if (r != null) setState(() => sort = r);
  }

  void filterSheet() async {
    final local = {...f};
    var pr = price;
    final ok = await sheet<bool>(
      context,
      StatefulBuilder(
        builder: (ctx, ss) => ListView(shrinkWrap: true, padding: const EdgeInsets.fromLTRB(20, 14, 20, 20), children: [
          Row(children: [
            Expanded(child: Text('Filters', style: Z.h(22))),
            TextButton(onPressed: () => ss(() => local.clear()), child: Text('Reset', style: Z.h(14, color: Z.red))),
          ]),
          const SizedBox(height: 8),
          Text('Price range', style: Z.h(15, w: FontWeight.w700)),
          RangeSlider(
            values: pr,
            min: 0,
            max: 4,
            divisions: 4,
            activeColor: Z.green,
            labels: RangeLabels(r'$' * (pr.start.round() + 1), r'$' * (pr.end.round() + 1)),
            onChanged: (v) => ss(() => pr = v),
          ),
          const SizedBox(height: 6),
          Text('Quick filters', style: Z.h(15, w: FontWeight.w700)),
          const SizedBox(height: 10),
          Wrap(spacing: 8, runSpacing: 8, children: [
            for (final o in const ['4.5+', 'Fast', 'Free delivery', 'Offers', 'Pro'])
              ZChip(o, on: local.contains(o), color: Z.green, onTap: () => ss(() => local.contains(o) ? local.remove(o) : local.add(o))),
          ]),
          const SizedBox(height: 16),
          Text('Dietary', style: Z.h(15, w: FontWeight.w700)),
          const SizedBox(height: 10),
          Wrap(spacing: 8, runSpacing: 8, children: [
            for (final o in const ['Vegetarian', 'Vegan', 'Halal', 'Gluten free', 'Keto'])
              ZChip(o, on: local.contains(o), icon: Icons.eco_rounded, color: Z.greenDeep, onTap: () => ss(() => local.contains(o) ? local.remove(o) : local.add(o))),
          ]),
          const SizedBox(height: 22),
          Btn(label: 'Show results', onTap: () => Navigator.pop(ctx, true)),
        ]),
      ),
    );
    if (ok == true) {
      setState(() {
        f
          ..clear()
          ..addAll(local);
        price = pr;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.of(context).padding.top;
    final l = list;
    return CustomScrollView(physics: const BouncingScrollPhysics(), slivers: [
      SliverToBoxAdapter(
        child: Padding(
          padding: EdgeInsets.fromLTRB(20, top + 14, 20, 0),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Expanded(child: Text('Explore', style: Z.h(30, w: FontWeight.w900))),
              CircleBtn(icon: Icons.map_outlined, onTap: () => go(context, const _MapExplore())),
            ]),
            const SizedBox(height: 4),
            Text('${rests.length} restaurants delivering to you', style: Z.t(14)),
            const SizedBox(height: 16),
            Row(children: [
              Expanded(
                child: Tap(
                  scale: .98,
                  onTap: () => go(context, const SearchScreen()),
                  child: Container(
                    height: 54,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18)),
                    child: Row(children: [const Icon(Icons.search_rounded, color: Z.hint), const SizedBox(width: 10), Text('Search Zingo', style: Z.t(14.5, color: Z.hint))]),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Tap(
                onTap: filterSheet,
                child: Container(
                  width: 54,
                  height: 54,
                  decoration: BoxDecoration(color: Z.ink, borderRadius: BorderRadius.circular(18)),
                  child: Stack(alignment: Alignment.center, children: [
                    const Icon(Icons.tune_rounded, color: Colors.white),
                    if (f.isNotEmpty) Positioned(right: 12, top: 12, child: Container(width: 9, height: 9, decoration: const BoxDecoration(color: Z.yellow, shape: BoxShape.circle))),
                  ]),
                ),
              ),
            ]),
          ]),
        ),
      ),
      SliverToBoxAdapter(
        child: SizedBox(
          height: 64,
          child: ListView(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
            children: [
              ZChip(sort, icon: Icons.swap_vert_rounded, on: sort != 'Recommended', onTap: sortSheet),
              const SizedBox(width: 8),
              for (final o in const ['4.5+', 'Fast', 'Free delivery', 'Offers', 'Pro']) ...[
                ZChip(o, on: f.contains(o), color: Z.green, onTap: () => setState(() => f.contains(o) ? f.remove(o) : f.add(o))),
                const SizedBox(width: 8),
              ],
            ],
          ),
        ),
      ),
      SliverToBoxAdapter(
        child: SizedBox(
          height: 104,
          child: ListView(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
            children: [
              for (final c in [const Cat('All', Img.iconCustomer), ...cats])
                Tap(
                  onTap: () => setState(() => cuisine = c.name),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    width: 74,
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    decoration: BoxDecoration(color: cuisine == c.name ? Z.greenSoft : Colors.transparent, borderRadius: BorderRadius.circular(20), border: Border.all(color: cuisine == c.name ? Z.green : Colors.transparent, width: 1.5)),
                    child: Column(children: [
                      Image.asset(c.img, width: 44, height: 44),
                      const SizedBox(height: 4),
                      Text(c.name, maxLines: 1, style: Z.h(11.5, w: FontWeight.w700)),
                    ]),
                  ),
                ),
            ],
          ),
        ),
      ),
      SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 10),
          child: Row(children: [
            Text('${l.length} results', style: Z.h(17)),
            const Spacer(),
            if (f.isNotEmpty || cuisine != 'All')
              Tap(
                onTap: () => setState(() {
                  f.clear();
                  cuisine = 'All';
                }),
                child: Text('Clear all', style: Z.h(13, color: Z.red, w: FontWeight.w700)),
              ),
          ]),
        ),
      ),
      if (l.isEmpty)
        SliverToBoxAdapter(child: EmptyState(image: Img.stSearch, title: 'Nothing matches', sub: 'Try removing a filter or choosing another cuisine.', action: 'Clear filters', onAction: () => setState(() {
          f.clear();
          cuisine = 'All';
        })))
      else
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          sliver: SliverList(
            delegate: SliverChildBuilderDelegate(
              (_, i) => Reveal(key: ValueKey('${l[i].id}$cuisine${f.length}$sort'), delay: 50 * (i % 6), child: Padding(padding: const EdgeInsets.only(bottom: 16), child: RestCard(l[i], width: double.infinity))),
              childCount: l.length,
            ),
          ),
        ),
      const SliverToBoxAdapter(child: SizedBox(height: 130)),
    ]);
  }
}

/// Restaurants of one category
class CategoryScreen extends StatelessWidget {
  final Cat c;
  const CategoryScreen(this.c, {super.key});
  @override
  Widget build(BuildContext context) {
    final rs = rests.where((r) => r.tags.contains(c.name)).toList();
    final ds = allDishes.where((d) => rests.where((r) => r.tags.contains(c.name)).any((r) => r.menu.contains(d))).toList();
    return Scaffold(
      body: CustomScrollView(physics: const BouncingScrollPhysics(), slivers: [
        SliverAppBar(
          pinned: true,
          expandedHeight: 220,
          backgroundColor: Z.bg,
          surfaceTintColor: Colors.transparent,
          leading: Padding(padding: const EdgeInsets.all(6), child: CircleBtn(icon: Icons.arrow_back_rounded, onTap: () => Navigator.pop(context))),
          flexibleSpace: FlexibleSpaceBar(
            titlePadding: const EdgeInsetsDirectional.only(start: 64, bottom: 16),
            title: Text(c.name, style: Z.h(20)),
            background: Container(
              decoration: const BoxDecoration(gradient: Z.gradMint),
              child: Stack(children: [
                Positioned(right: -20, bottom: -10, child: Floaty(child: Image.asset(c.img, width: 210))),
                Positioned(left: 22, bottom: 60, child: Text('${rs.length} places · ${ds.length} dishes', style: Z.t(13.5, w: FontWeight.w700))),
              ]),
            ),
          ),
        ),
        if (rs.isEmpty) SliverToBoxAdapter(child: EmptyState(image: Img.stSearch, title: 'Coming soon', sub: 'No ${c.name.toLowerCase()} places in your area yet.')),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
          sliver: SliverList(delegate: SliverChildListDelegate([for (var i = 0; i < rs.length; i++) Reveal(delay: 80 * i, child: RestRow(rs[i]))])),
        ),
        if (ds.isNotEmpty) const SliverToBoxAdapter(child: SectionHead('Dishes you will love')),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 40),
          sliver: SliverGrid(
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, mainAxisSpacing: 14, crossAxisSpacing: 14, childAspectRatio: .72),
            delegate: SliverChildBuilderDelegate((_, i) => DishCard(ds[i]), childCount: ds.length),
          ),
        ),
      ]),
    );
  }
}

/// Map view of nearby restaurants
class _MapExplore extends StatelessWidget {
  const _MapExplore();
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(children: [
        Positioned.fill(child: Container(color: const Color(0xFFEFF3E8), child: const _Pins())),
        SafeArea(child: TopBar('Restaurants near you', sub: '${rests.length} open now')),
        Positioned(
          left: 0,
          right: 0,
          bottom: 24,
          height: 120,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: rests.length,
            itemBuilder: (_, i) => Tap(
              onTap: () => go(context, RestaurantScreen(rests[i])),
              child: Container(
                width: 260,
                margin: const EdgeInsets.only(right: 12),
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(22), boxShadow: Z.shadow(.12, 20, 8)),
                child: Row(children: [
                  Container(width: 90, height: 100, decoration: BoxDecoration(color: rests[i].tint, borderRadius: BorderRadius.circular(16)), child: Image.asset(rests[i].img)),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center, children: [
                      Text(rests[i].name, maxLines: 1, overflow: TextOverflow.ellipsis, style: Z.h(14.5)),
                      const SizedBox(height: 4),
                      Row(children: [const Icon(Icons.star_rounded, size: 15, color: Z.yellowDeep), Text(' ${rests[i].rating}  ·  ${rests[i].km} km', style: Z.t(12))]),
                      const SizedBox(height: 4),
                      Text(rests[i].time, style: Z.h(12.5, color: Z.greenDeep)),
                    ]),
                  ),
                ]),
              ),
            ),
          ),
        ),
      ]),
    );
  }
}

class _Pins extends StatelessWidget {
  const _Pins();
  @override
  Widget build(BuildContext context) {
    const spots = [Offset(.18, .28), Offset(.62, .22), Offset(.4, .45), Offset(.78, .5), Offset(.25, .6), Offset(.55, .66), Offset(.85, .32), Offset(.12, .45)];
    return LayoutBuilder(builder: (_, b) {
      return Stack(children: [
        const Positioned.fill(child: _MapBg()),
        for (var i = 0; i < spots.length; i++)
          Positioned(
            left: b.maxWidth * spots[i].dx - 22,
            top: b.maxHeight * spots[i].dy - 52,
            child: Reveal(delay: 120 * i, dy: -30, child: Image.asset(Img.pinRest, width: 44)),
          ),
        Positioned(left: b.maxWidth * .5 - 40, top: b.maxHeight * .55 - 40, child: Pulse(color: Z.yellowDeep, size: 80, child: Image.asset(Img.pinHome, width: 40))),
      ]);
    });
  }
}

class _MapBg extends StatelessWidget {
  const _MapBg();
  @override
  Widget build(BuildContext context) => const FittedBox(fit: BoxFit.cover, child: SizedBox(width: 400, height: 520, child: _MapPaint()));
}

class _MapPaint extends StatelessWidget {
  const _MapPaint();
  @override
  Widget build(BuildContext context) => CustomPaint(painter: _GridPainter());
}

class _GridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size s) {
    canvas.drawRect(Offset.zero & s, Paint()..color = const Color(0xFFEFF3E8));
    final block = Paint()..color = const Color(0xFFE2E9D9);
    for (double y = 10; y < s.height; y += 110) {
      for (double x = 10; x < s.width; x += 100) {
        canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(x, y, 78, 88), const Radius.circular(10)), block);
      }
    }
    canvas.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(110, 230, 178, 88), const Radius.circular(14)), Paint()..color = const Color(0xFFD3EBC6));
  }

  @override
  bool shouldRepaint(covariant CustomPainter o) => false;
}
