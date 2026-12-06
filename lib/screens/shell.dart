import 'package:flutter/material.dart';
import '../kit/kit.dart';
import '../data.dart';
import '../nav.dart';
import 'home.dart';
import 'explore.dart';
import 'orders.dart';
import 'profile.dart';
import 'cart.dart';

class Shell extends StatefulWidget {
  final int start;
  const Shell({super.key, this.start = 0});
  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> {
  late int tab = widget.start;
  void setTab(int i) => setState(() => tab = i);

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: tab == 0,
      onPopInvokedWithResult: (did, _) {
        if (!did) setState(() => tab = 0);
      },
      child: Scaffold(
        extendBody: true,
        body: Stack(children: [
          IndexedStack(index: tab, children: [
            HomeTab(onTab: setTab),
            const ExploreTab(),
            OrdersTab(onTab: setTab),
            const ProfileTab(),
          ]),
          Positioned(
            left: 16,
            right: 16,
            bottom: 112 + MediaQuery.of(context).padding.bottom,
            child: AnimatedBuilder(
              animation: Store.i,
              builder: (_, __) {
                final s = Store.i;
                final show = s.count > 0 && tab < 2;
                return AnimatedSlide(
                  duration: const Duration(milliseconds: 420),
                  curve: Curves.easeOutBack,
                  offset: show ? Offset.zero : const Offset(0, 2.2),
                  child: AnimatedOpacity(
                    duration: const Duration(milliseconds: 250),
                    opacity: show ? 1.0 : 0.0,
                    child: Tap(
                      onTap: show ? () => go(context, const CartScreen()) : null,
                      child: Container(
                        height: 62,
                        padding: const EdgeInsets.fromLTRB(10, 8, 16, 8),
                        decoration: BoxDecoration(color: Z.ink, borderRadius: BorderRadius.circular(22), boxShadow: Z.shadow(.25, 24, 10)),
                        child: Row(children: [
                          Container(
                            width: 46,
                            height: 46,
                            decoration: BoxDecoration(color: Z.green, borderRadius: BorderRadius.circular(15)),
                            child: Center(
                              child: AnimatedSwitcher(
                                duration: const Duration(milliseconds: 250),
                                transitionBuilder: (c, a) => ScaleTransition(scale: a, child: c),
                                child: Text('${s.count}', key: ValueKey(s.count), style: Z.h(18, color: Colors.white)),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center, children: [
                              Text('View your bag', style: Z.h(15, color: Colors.white)),
                              Text(s.cartRest?.name ?? '', maxLines: 1, overflow: TextOverflow.ellipsis, style: Z.t(12, color: Colors.white60)),
                            ]),
                          ),
                          Text(Z.money(s.subtotal), style: Z.h(16, color: Z.yellow)),
                          const SizedBox(width: 6),
                          const Icon(Icons.arrow_forward_ios_rounded, color: Colors.white, size: 15),
                        ]),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ]),
        bottomNavigationBar: AnimatedBuilder(
          animation: Store.i,
          builder: (_, __) => LiquidNav(
            index: tab,
            onTap: setTab,
            icons: const [Icons.home_outlined, Icons.explore_outlined, Icons.receipt_long_outlined, Icons.person_outline_rounded],
            activeIcons: const [Icons.home_rounded, Icons.explore_rounded, Icons.receipt_long_rounded, Icons.person_rounded],
            labels: const ['Home', 'Explore', 'Orders', 'Profile'],
            badges: [0, 0, Store.i.activeOrder != null ? 1 : 0, 0],
          ),
        ),
      ),
    );
  }
}
