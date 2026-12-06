import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'kit/kit.dart';

/// Unique "liquid blob" bottom bar: a green drop flows between tabs,
/// the bar bends around it and a small droplet trails behind.
class LiquidNav extends StatefulWidget {
  final int index;
  final ValueChanged<int> onTap;
  final List<IconData> icons;
  final List<IconData> activeIcons;
  final List<String> labels;
  final List<int> badges;
  const LiquidNav({super.key, required this.index, required this.onTap, required this.icons, required this.activeIcons, required this.labels, this.badges = const []});
  @override
  State<LiquidNav> createState() => _LiquidNavState();
}

class _LiquidNavState extends State<LiquidNav> with SingleTickerProviderStateMixin {
  late final AnimationController c = AnimationController(vsync: this, duration: const Duration(milliseconds: 720), value: 1);
  late double from = widget.index.toDouble();
  late double to = widget.index.toDouble();

  @override
  void didUpdateWidget(covariant LiquidNav old) {
    super.didUpdateWidget(old);
    if (old.index != widget.index) {
      from = _pos;
      to = widget.index.toDouble();
      c.forward(from: 0);
    }
  }

  double get _pos => from + (to - from) * Curves.easeOutBack.transform(c.value.clamp(0.0, 1.0).toDouble());

  @override
  void dispose() {
    c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.of(context).padding.bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(14, 0, 14, 10 + bottom),
      child: SizedBox(
        height: 96,
        child: LayoutBuilder(builder: (_, box) {
          final w = box.maxWidth;
          const pad = 14.0;
          final n = widget.icons.length;
          final slot = (w - pad * 2) / n;
          return AnimatedBuilder(
            animation: c,
            builder: (_, __) {
              final pos = _pos;
              final x = pad + slot * (pos + .5);
              final lag = from + (to - from) * Curves.easeOutCubic.transform(((c.value - .12) / .88).clamp(0.0, 1.0).toDouble());
              final lx = pad + slot * (lag + .5);
              final stretch = math.sin(c.value * math.pi) * .28;
              const blob = 58.0;
              return Stack(clipBehavior: Clip.none, children: [
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  height: 74,
                  child: CustomPaint(painter: _BarPainter(x)),
                ),
                // trailing droplet
                Positioned(
                  left: lx - 9,
                  bottom: 74 - 16,
                  child: Opacity(
                    opacity: (stretch * 3).clamp(0.0, 1.0).toDouble(),
                    child: Container(width: 18, height: 18, decoration: const BoxDecoration(shape: BoxShape.circle, color: Z.green)),
                  ),
                ),
                // the blob
                Positioned(
                  left: x - blob * (1 + stretch) / 2,
                  bottom: 74 - 30,
                  child: Container(
                    width: blob * (1 + stretch),
                    height: blob * (1 - stretch * .35),
                    decoration: BoxDecoration(
                      gradient: Z.grad,
                      borderRadius: BorderRadius.circular(40),
                      border: Border.all(color: Colors.white, width: 4),
                      boxShadow: Z.glow(Z.green, .45),
                    ),
                    child: Center(
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 260),
                        transitionBuilder: (ch, a) => ScaleTransition(scale: a, child: RotationTransition(turns: Tween(begin: -.15, end: 0.0).animate(a), child: ch)),
                        child: Icon(widget.activeIcons[widget.index], key: ValueKey(widget.index), color: Colors.white, size: 26),
                      ),
                    ),
                  ),
                ),
                Positioned(
                  left: pad,
                  right: pad,
                  bottom: 0,
                  height: 74,
                  child: Row(children: [
                    for (var i = 0; i < n; i++)
                      Expanded(
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () {
                            HapticFeedback.lightImpact();
                            widget.onTap(i);
                          },
                          child: Column(mainAxisAlignment: MainAxisAlignment.end, children: [
                            AnimatedOpacity(
                              duration: const Duration(milliseconds: 200),
                              opacity: i == widget.index ? 0.0 : 1.0,
                              child: Stack(clipBehavior: Clip.none, children: [
                                Icon(widget.icons[i], color: Z.hint, size: 25),
                                if (i < widget.badges.length && widget.badges[i] > 0)
                                  Positioned(
                                    right: -8,
                                    top: -5,
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                                      decoration: BoxDecoration(color: Z.red, borderRadius: BorderRadius.circular(9), border: Border.all(color: Colors.white, width: 1.6)),
                                      child: Text('${widget.badges[i]}', style: const TextStyle(color: Colors.white, fontSize: 9.5, fontWeight: FontWeight.w900)),
                                    ),
                                  ),
                              ]),
                            ),
                            const SizedBox(height: 5),
                            AnimatedDefaultTextStyle(
                              duration: const Duration(milliseconds: 250),
                              style: TextStyle(fontSize: 11.5, fontWeight: i == widget.index ? FontWeight.w900 : FontWeight.w600, color: i == widget.index ? Z.greenDeep : Z.hint),
                              child: Text(widget.labels[i]),
                            ),
                            const SizedBox(height: 13),
                          ]),
                        ),
                      ),
                  ]),
                ),
              ]);
            },
          );
        }),
      ),
    );
  }
}

class _BarPainter extends CustomPainter {
  final double x;
  _BarPainter(this.x);
  @override
  void paint(Canvas canvas, Size s) {
    const r = 26.0, d = 30.0, half = 44.0;
    final a = math.max(r, x - half - 12);
    final b = math.min(s.width - r, x + half + 12);
    final p = Path()
      ..moveTo(r, 0)
      ..lineTo(a, 0)
      ..cubicTo(x - half + 6, 0, x - half + 4, d, x, d)
      ..cubicTo(x + half - 4, d, x + half - 6, 0, b, 0)
      ..lineTo(s.width - r, 0)
      ..arcToPoint(Offset(s.width, r), radius: const Radius.circular(r))
      ..lineTo(s.width, s.height - r)
      ..arcToPoint(Offset(s.width - r, s.height), radius: const Radius.circular(r))
      ..lineTo(r, s.height)
      ..arcToPoint(Offset(0, s.height - r), radius: const Radius.circular(r))
      ..lineTo(0, r)
      ..arcToPoint(const Offset(r, 0), radius: const Radius.circular(r))
      ..close();
    canvas.drawShadow(p, Z.ink.withValues(alpha: .35), 14, false);
    canvas.drawPath(p, Paint()..color = Colors.white);
  }

  @override
  bool shouldRepaint(covariant _BarPainter o) => o.x != x;
}
