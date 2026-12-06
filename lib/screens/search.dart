import 'package:flutter/material.dart';
import '../kit/kit.dart';
import '../data.dart';
import '../widgets.dart';
import 'dish.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});
  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final q = TextEditingController();
  final recent = ['Biryani', 'Smash burger', 'Sushi platter', 'Iced coffee'];
  bool listening = false;

  @override
  void dispose() {
    q.dispose();
    super.dispose();
  }

  void fill(String v) {
    q.text = v;
    q.selection = TextSelection.collapsed(offset: v.length);
    setState(() {});
  }

  void voice() async {
    setState(() => listening = true);
    await Future.delayed(const Duration(milliseconds: 1800));
    if (!mounted) return;
    setState(() => listening = false);
    fill('Pizza');
  }

  @override
  Widget build(BuildContext context) {
    final t = q.text.trim().toLowerCase();
    final rs = t.isEmpty ? <Rest>[] : rests.where((r) => r.name.toLowerCase().contains(t) || r.cuisine.toLowerCase().contains(t)).toList();
    final ds = t.isEmpty ? <Dish>[] : allDishes.where((d) => d.name.toLowerCase().contains(t) || d.desc.toLowerCase().contains(t) || d.cat.toLowerCase().contains(t)).toList();
    return Scaffold(
      body: SafeArea(
        child: Column(children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: Row(children: [
              CircleBtn(icon: Icons.arrow_back_rounded, onTap: () => Navigator.pop(context)),
              const SizedBox(width: 10),
              Expanded(
                child: Container(
                  height: 52,
                  padding: const EdgeInsets.only(left: 14, right: 4),
                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18), border: Border.all(color: Z.green, width: 1.6)),
                  child: Row(children: [
                    const Icon(Icons.search_rounded, color: Z.greenDeep),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: q,
                        autofocus: true,
                        onChanged: (_) => setState(() {}),
                        style: Z.h(15, w: FontWeight.w600),
                        decoration: const InputDecoration(border: InputBorder.none, hintText: 'Dishes, restaurants, cuisines', hintStyle: TextStyle(color: Z.hint, fontWeight: FontWeight.w500)),
                      ),
                    ),
                    if (q.text.isNotEmpty) IconButton(onPressed: () => fill(''), icon: const Icon(Icons.close_rounded, color: Z.hint)),
                    IconButton(onPressed: voice, icon: Icon(listening ? Icons.graphic_eq_rounded : Icons.mic_rounded, color: listening ? Z.red : Z.greenDeep)),
                  ]),
                ),
              ),
            ]),
          ),
          if (listening)
            Padding(
              padding: const EdgeInsets.all(14),
              child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                Pulse(color: Z.red, size: 40, child: const Icon(Icons.mic_rounded, color: Z.red, size: 20)),
                const SizedBox(width: 8),
                Text('Listening...', style: Z.h(14, color: Z.red)),
              ]),
            ),
          Expanded(
            child: t.isEmpty
                ? ListView(physics: const BouncingScrollPhysics(), padding: const EdgeInsets.fromLTRB(20, 10, 20, 30), children: [
                    Row(children: [
                      Text('Recent searches', style: Z.h(17)),
                      const Spacer(),
                      if (recent.isNotEmpty) Tap(onTap: () => setState(recent.clear), child: Text('Clear', style: Z.h(13, color: Z.red, w: FontWeight.w700))),
                    ]),
                    const SizedBox(height: 12),
                    Wrap(spacing: 8, runSpacing: 8, children: [
                      for (final r in recent)
                        Tap(
                          onTap: () => fill(r),
                          child: Container(
                            padding: const EdgeInsets.fromLTRB(12, 8, 8, 8),
                            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(30)),
                            child: Row(mainAxisSize: MainAxisSize.min, children: [
                              const Icon(Icons.history_rounded, size: 16, color: Z.hint),
                              const SizedBox(width: 6),
                              Text(r, style: Z.h(13, w: FontWeight.w700)),
                              const SizedBox(width: 4),
                              Tap(onTap: () => setState(() => recent.remove(r)), child: const Icon(Icons.close_rounded, size: 16, color: Z.hint)),
                            ]),
                          ),
                        ),
                    ]),
                    const SizedBox(height: 26),
                    Text('Popular right now', style: Z.h(17)),
                    const SizedBox(height: 12),
                    for (var i = 0; i < 6; i++)
                      Reveal(
                        delay: 60 * i,
                        child: Tap(
                          onTap: () => fill(allDishes.where((d) => d.popular).toList()[i].name),
                          child: Container(
                            margin: const EdgeInsets.only(bottom: 10),
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18)),
                            child: Row(children: [
                              Container(
                                width: 30,
                                height: 30,
                                decoration: BoxDecoration(color: i < 3 ? Z.yellow : Z.bg, shape: BoxShape.circle),
                                child: Center(child: Text('${i + 1}', style: Z.h(14))),
                              ),
                              const SizedBox(width: 10),
                              Image.asset(allDishes.where((d) => d.popular).toList()[i].img, width: 44, height: 44),
                              const SizedBox(width: 10),
                              Expanded(child: Text(allDishes.where((d) => d.popular).toList()[i].name, style: Z.h(14.5, w: FontWeight.w700))),
                              const Icon(Icons.trending_up_rounded, color: Z.green),
                            ]),
                          ),
                        ),
                      ),
                    const SizedBox(height: 18),
                    Text('Browse cuisines', style: Z.h(17)),
                    const SizedBox(height: 12),
                    GridView.count(padding: EdgeInsets.zero, 
                      crossAxisCount: 4,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      mainAxisSpacing: 10,
                      crossAxisSpacing: 10,
                      children: [
                        for (final c in cats)
                          Tap(
                            onTap: () => fill(c.name),
                            child: Container(
                              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
                              child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [Image.asset(c.img, width: 40, height: 40), const SizedBox(height: 4), Text(c.name, style: Z.h(11, w: FontWeight.w700))]),
                            ),
                          ),
                      ],
                    ),
                  ])
                : (rs.isEmpty && ds.isEmpty
                    ? EmptyState(image: Img.stSearch, title: 'No results for "${q.text}"', sub: 'Check the spelling or try something like "burger" or "sushi".')
                    : ListView(physics: const BouncingScrollPhysics(), padding: const EdgeInsets.fromLTRB(20, 6, 20, 30), children: [
                        if (rs.isNotEmpty) ...[
                          Text('Restaurants (${rs.length})', style: Z.h(16)),
                          const SizedBox(height: 10),
                          for (final r in rs) RestRow(r),
                        ],
                        if (ds.isNotEmpty) ...[
                          const SizedBox(height: 8),
                          Text('Dishes (${ds.length})', style: Z.h(16)),
                          const SizedBox(height: 10),
                          for (final d in ds)
                            Tap(
                              onTap: () => go(context, DishScreen(d)),
                              child: Container(
                                margin: const EdgeInsets.only(bottom: 10),
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
                                child: Row(children: [
                                  Container(width: 64, height: 64, decoration: BoxDecoration(color: restOf(d).tint, borderRadius: BorderRadius.circular(16)), child: Image.asset(d.img)),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                      Text(d.name, style: Z.h(14.5)),
                                      Text(restOf(d).name, style: Z.t(12)),
                                      const SizedBox(height: 4),
                                      Text(Z.money(d.price), style: Z.h(14, color: Z.greenDeep)),
                                    ]),
                                  ),
                                  AddBtn(d),
                                ]),
                              ),
                            ),
                        ],
                      ])),
          ),
        ]),
      ),
    );
  }
}
