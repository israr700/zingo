import 'package:flutter/material.dart';
import '../kit/kit.dart';
import '../data.dart';

class DishScreen extends StatefulWidget {
  final Dish d;
  const DishScreen(this.d, {super.key});
  @override
  State<DishScreen> createState() => _DishScreenState();
}

class _DishScreenState extends State<DishScreen> with SingleTickerProviderStateMixin {
  int size = 0;
  int qty = 1;
  int spice = 1;
  final Set<int> extras = {};
  final note = TextEditingController();
  late final AnimationController intro = AnimationController(vsync: this, duration: const Duration(milliseconds: 1100))..forward();

  static const sizes = [['Regular', 0.0], ['Large', 2.5], ['Family', 6.0]];
  static const addOns = [['Extra cheese', 1.0], ['Crispy onions', .8], ['Jalapeños', .6], ['Double sauce', .5], ['Avocado', 1.5]];
  static const spices = ['Mild', 'Medium', 'Hot', 'Fire'];

  double get unit => widget.d.price + (sizes[size][1] as double) + extras.fold<double>(0, (a, i) => a + (addOns[i][1] as double));

  @override
  void dispose() {
    note.dispose();
    intro.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final d = widget.d;
    final r = restOf(d);
    final top = MediaQuery.of(context).padding.top;
    return Scaffold(
      body: CustomScrollView(physics: const BouncingScrollPhysics(), slivers: [
        SliverToBoxAdapter(
          child: SizedBox(
            height: 360 + top,
            child: Stack(clipBehavior: Clip.none, children: [
              Positioned(
                left: -80,
                right: -80,
                top: -220,
                child: Container(height: 520 + top, decoration: BoxDecoration(shape: BoxShape.circle, color: r.tint)),
              ),
              Positioned(
                left: 0,
                right: 0,
                top: top + 46,
                child: AnimatedBuilder(
                  animation: intro,
                  builder: (_, child) {
                    final v = Curves.easeOutBack.transform(intro.value);
                    return Transform.rotate(angle: (1 - v) * -1.2, child: Transform.scale(scale: .4 + .6 * v, child: child));
                  },
                  child: Center(child: Floaty(amp: 6, child: Image.asset(d.img, height: 270))),
                ),
              ),
              Positioned(
                left: 16,
                right: 16,
                top: top + 8,
                child: Row(children: [
                  CircleBtn(icon: Icons.close_rounded, onTap: () => Navigator.pop(context)),
                  const Spacer(),
                  AnimatedBuilder(
                    animation: Store.i,
                    builder: (_, __) => CircleBtn(
                      icon: Store.i.favDishes.contains(d.id) ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                      fg: Store.i.favDishes.contains(d.id) ? Z.red : Z.ink,
                      onTap: () => Store.i.toggleFavDish(d.id),
                    ),
                  ),
                ]),
              ),
            ]),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(22, 0, 22, 30),
          sliver: SliverList(
            delegate: SliverChildListDelegate([
              Reveal(
                child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(d.name, style: Z.h(26, w: FontWeight.w900)),
                      const SizedBox(height: 4),
                      Text(r.name, style: Z.t(14, w: FontWeight.w600)),
                    ]),
                  ),
                  Text(Z.money(d.price), style: Z.h(24, color: Z.greenDeep)),
                ]),
              ),
              const SizedBox(height: 14),
              Reveal(
                delay: 60,
                child: Row(children: [
                  _pill(Icons.star_rounded, '${d.rating}', Z.yellowDeep),
                  _pill(Icons.local_fire_department_rounded, '${d.cal} kcal', Z.orange),
                  _pill(Icons.schedule_rounded, '${d.mins} min', Z.greenDeep),
                ]),
              ),
              const SizedBox(height: 16),
              Reveal(delay: 100, child: Text(d.desc, style: Z.t(14.5, height: 1.5))),
              const SizedBox(height: 22),
              Reveal(delay: 140, child: _head('Choose size', 'Required')),
              const SizedBox(height: 10),
              Reveal(
                delay: 160,
                child: Row(children: [
                  for (var i = 0; i < sizes.length; i++)
                    Expanded(
                      child: Tap(
                        onTap: () => setState(() => size = i),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 260),
                          margin: EdgeInsets.only(right: i < 2 ? 8 : 0),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          decoration: BoxDecoration(
                            color: size == i ? Z.ink : Colors.white,
                            borderRadius: BorderRadius.circular(18),
                            boxShadow: size == i ? Z.shadow(.2, 14, 6) : null,
                          ),
                          child: Column(children: [
                            Icon(Icons.lunch_dining_rounded, size: 18.0 + i * 5, color: size == i ? Z.yellow : Z.hint),
                            const SizedBox(height: 4),
                            Text(sizes[i][0] as String, style: Z.h(13.5, color: size == i ? Colors.white : Z.ink)),
                            Text((sizes[i][1] as double) == 0 ? 'Included' : '+${Z.money(sizes[i][1] as double)}', style: Z.t(11, color: size == i ? Colors.white60 : Z.sub)),
                          ]),
                        ),
                      ),
                    ),
                ]),
              ),
              const SizedBox(height: 22),
              _head('Add extras', 'Optional'),
              const SizedBox(height: 8),
              for (var i = 0; i < addOns.length; i++)
                Tap(
                  scale: .98,
                  onTap: () => setState(() => extras.contains(i) ? extras.remove(i) : extras.add(i)),
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
                    child: Row(children: [
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 220),
                        width: 24,
                        height: 24,
                        decoration: BoxDecoration(color: extras.contains(i) ? Z.green : Colors.white, borderRadius: BorderRadius.circular(8), border: Border.all(color: extras.contains(i) ? Z.green : Z.line, width: 1.6)),
                        child: extras.contains(i) ? const Icon(Icons.check_rounded, color: Colors.white, size: 16) : null,
                      ),
                      const SizedBox(width: 12),
                      Expanded(child: Text(addOns[i][0] as String, style: Z.h(14.5, w: FontWeight.w600))),
                      Text('+${Z.money(addOns[i][1] as double)}', style: Z.h(13.5, color: Z.sub, w: FontWeight.w700)),
                    ]),
                  ),
                ),
              const SizedBox(height: 18),
              _head('Spice level', 'Your choice'),
              const SizedBox(height: 10),
              Row(children: [
                for (var i = 0; i < spices.length; i++)
                  Expanded(
                    child: Tap(
                      onTap: () => setState(() => spice = i),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 250),
                        margin: EdgeInsets.only(right: i < 3 ? 8 : 0),
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        decoration: BoxDecoration(color: spice == i ? Color.lerp(Z.orange, Z.red, i / 3) : Colors.white, borderRadius: BorderRadius.circular(14)),
                        child: Column(children: [
                          Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                            for (var k = 0; k <= i; k++) Icon(Icons.whatshot_rounded, size: 13, color: spice == i ? Colors.white : Z.orange),
                          ]),
                          const SizedBox(height: 3),
                          Text(spices[i], style: Z.h(12, color: spice == i ? Colors.white : Z.ink, w: FontWeight.w700)),
                        ]),
                      ),
                    ),
                  ),
              ]),
              const SizedBox(height: 18),
              _head('Note for the kitchen', 'Optional'),
              const SizedBox(height: 10),
              ZField(hint: 'e.g. no onions, extra napkins', controller: note, icon: Icons.edit_note_rounded),
              const SizedBox(height: 18),
              Box(
                color: Z.greenSoft,
                shadow: const [],
                child: Row(children: [
                  const Icon(Icons.eco_rounded, color: Z.greenDeep),
                  const SizedBox(width: 10),
                  Expanded(child: Text('Packed in recyclable boxes. Allergens: gluten, dairy. Ask the restaurant for details.', style: Z.t(12.5, color: Z.ink2))),
                ]),
              ),
            ]),
          ),
        ),
      ]),
      bottomNavigationBar: Container(
        padding: EdgeInsets.fromLTRB(18, 12, 18, 12 + MediaQuery.of(context).padding.bottom),
        decoration: BoxDecoration(color: Colors.white, boxShadow: Z.shadow(.07, 20, -6)),
        child: Row(children: [
          Container(padding: const EdgeInsets.all(5), decoration: BoxDecoration(color: Z.bg, borderRadius: BorderRadius.circular(18)), child: Stepper2(qty, (v) => setState(() => qty = v.clamp(1, 20).toInt()))),
          const SizedBox(width: 12),
          Expanded(
            child: Btn(
              label: 'Add  ·  ${Z.money(unit * qty)}',
              icon: Icons.shopping_bag_rounded,
              onTap: () {
                final other = Store.i.cartRest;
                Store.i.add(d,
                    qty: qty,
                    size: sizes[size][0] as String,
                    extras: [for (final i in extras) addOns[i][0] as String, if (spice != 1) '${spices[spice]} spice'],
                    unit: unit,
                    note: note.text);
                Navigator.pop(context);
                toast(context, other != null && other.id != r.id ? 'New bag started at ${r.name}' : 'Added $qty × ${d.name}', icon: Icons.shopping_bag_rounded);
              },
            ),
          ),
        ]),
      ),
    );
  }

  Widget _pill(IconData i, String t, Color c) => Container(
        margin: const EdgeInsets.only(right: 8),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14)),
        child: Row(children: [Icon(i, size: 16, color: c), const SizedBox(width: 5), Text(t, style: Z.h(13, w: FontWeight.w700))]),
      );

  Widget _head(String a, String b) => Row(children: [
        Text(a, style: Z.h(17)),
        const Spacer(),
        Tag(b, color: b == 'Required' ? Z.red : Z.sub, bg: b == 'Required' ? Z.redSoft : Z.line),
      ]);
}
