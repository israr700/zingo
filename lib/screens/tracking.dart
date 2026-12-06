import 'dart:async';
import 'package:flutter/material.dart';
import '../kit/kit.dart';
import '../kit/zmap.dart';
import '../data.dart';
import 'shell.dart';

class OrderPlacedScreen extends StatelessWidget {
  final double total;
  const OrderPlacedScreen({super.key, required this.total});
  @override
  Widget build(BuildContext context) {
    final id = Store.i.activeOrder ?? 'ZG-48217';
    return Scaffold(
      body: Stack(children: [
        Positioned.fill(child: Container(decoration: const BoxDecoration(gradient: Z.gradMint))),
        const Positioned.fill(child: Confetti()),
        SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 10, 24, 20),
            child: Column(children: [
              const Spacer(),
              Reveal(scale: .3, child: Pulse(color: Z.green, size: 270, ms: 2200, child: Floaty(child: Image.asset(Img.stSuccess, width: 190)))),
              const SizedBox(height: 10),
              Reveal(delay: 250, child: Text('Order placed!', style: Z.h(34, w: FontWeight.w900))),
              const SizedBox(height: 8),
              Reveal(delay: 320, child: Text('Your food is being prepared with love.\nWe will notify you at every step.', textAlign: TextAlign.center, style: Z.t(15))),
              const SizedBox(height: 22),
              Reveal(
                delay: 400,
                child: Box(
                  child: Row(children: [
                    Expanded(child: _kv('Order ID', '#$id')),
                    Container(width: 1, height: 36, color: Z.line),
                    Expanded(child: _kv('Paid', Z.money(total))),
                    Container(width: 1, height: 36, color: Z.line),
                    Expanded(child: _kv('Arriving', '25 min')),
                  ]),
                ),
              ),
              const Spacer(),
              Reveal(delay: 480, child: Btn(label: 'Track my order', icon: Icons.near_me_rounded, onTap: () => goReplace(context, const TrackingScreen()))),
              const SizedBox(height: 10),
              Reveal(delay: 520, child: GhostBtn(label: 'Back to home', small: false, onTap: () => goRoot(context, const Shell()))),
            ]),
          ),
        ),
      ]),
    );
  }

  Widget _kv(String a, String b) => Column(children: [Text(a, style: Z.t(12)), const SizedBox(height: 3), Text(b, style: Z.h(14.5))]);
}

class TrackingScreen extends StatefulWidget {
  const TrackingScreen({super.key});
  @override
  State<TrackingScreen> createState() => _TrackingScreenState();
}

class _TrackingScreenState extends State<TrackingScreen> {
  double t = 0; // 0..1 overall
  Timer? timer;
  bool shown = false;

  static const steps = ['Confirmed', 'Preparing', 'Picked up', 'On the way', 'Delivered'];
  static const icons = [Icons.receipt_long_rounded, Icons.soup_kitchen_rounded, Icons.shopping_bag_rounded, Icons.delivery_dining_rounded, Icons.home_rounded];

  int get stage => t < .08 ? 0 : (t < .3 ? 1 : (t < .36 ? 2 : (t < 1 ? 3 : 4)));
  double get ride => ((t - .3) / .7).clamp(0.0, 1.0).toDouble();
  int get eta => ((1 - t) * 26).ceil();

  @override
  void initState() {
    super.initState();
    timer = Timer.periodic(const Duration(milliseconds: 100), (_) {
      if (!mounted) return;
      setState(() => t = (t + .0024).clamp(0.0, 1.0).toDouble());
      if (t >= 1 && !shown) {
        shown = true;
        timer?.cancel();
        Store.i.activeOrder = null;
        Store.i.ping();
        Future.delayed(const Duration(milliseconds: 600), () {
          if (mounted) _delivered();
        });
      }
    });
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  void _delivered() => sheet(
        context,
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 10, 24, 24),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Stack(alignment: Alignment.center, children: [
              const SizedBox(height: 200, width: double.infinity, child: Confetti(count: 50)),
              Floaty(child: Image.asset(Img.riderThumb, height: 180)),
            ]),
            Text('Delivered! Enjoy your meal', style: Z.h(24)),
            const SizedBox(height: 6),
            Text('Daniel delivered your order in 24 minutes.', style: Z.t(14)),
            const SizedBox(height: 20),
            Btn(label: 'Rate your order', icon: Icons.star_rounded, onTap: () {
              Navigator.pop(context);
              goReplace(context, const RateScreen());
            }),
            const SizedBox(height: 10),
            GhostBtn(label: 'Maybe later', onTap: () {
              Navigator.pop(context);
              goRoot(context, const Shell());
            }),
          ]),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.of(context).padding.top;
    final h = MediaQuery.of(context).size.height;
    return Scaffold(
      body: Stack(children: [
        Positioned(
          left: 0,
          right: 0,
          top: 0,
          height: h * .62,
          child: LiveMap(progress: ride, riding: stage >= 2),
        ),
        Positioned(
          left: 16,
          right: 16,
          top: top + 8,
          child: Row(children: [
            CircleBtn(
              icon: Icons.arrow_back_rounded,
              onTap: () {
                if (Navigator.canPop(context)) {
                  Navigator.pop(context);
                } else {
                  goRoot(context, const Shell(start: 2));
                }
              },
            ),
            const Spacer(),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(30), boxShadow: Z.shadow(.08, 14, 5)),
              child: Row(children: [
                Container(width: 8, height: 8, decoration: const BoxDecoration(color: Z.green, shape: BoxShape.circle)),
                const SizedBox(width: 8),
                Text('Live · #${Store.i.activeOrder ?? 'ZG-48217'}', style: Z.h(12.5, w: FontWeight.w700)),
              ]),
            ),
            const Spacer(),
            CircleBtn(icon: Icons.support_agent_rounded, onTap: () => go(context, const ChatScreen(support: true))),
          ]),
        ),
        DraggableScrollableSheet(
          initialChildSize: .46,
          minChildSize: .4,
          maxChildSize: .88,
          builder: (_, sc) => Container(
            decoration: BoxDecoration(color: Z.bg, borderRadius: const BorderRadius.vertical(top: Radius.circular(32)), boxShadow: Z.shadow(.14, 30, -6)),
            child: ListView(controller: sc, padding: const EdgeInsets.fromLTRB(20, 10, 20, 30), physics: const ClampingScrollPhysics(), children: [
              Center(child: Container(width: 44, height: 5, decoration: BoxDecoration(color: Z.line, borderRadius: BorderRadius.circular(9)))),
              const SizedBox(height: 14),
              Row(children: [
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 300),
                      child: Text(steps[stage], key: ValueKey(stage), style: Z.h(14, color: Z.greenDeep)),
                    ),
                    const SizedBox(height: 2),
                    Text(stage == 4 ? 'Delivered' : 'Arriving in $eta min', style: Z.h(26, w: FontWeight.w900)),
                    Text(stage < 2 ? 'Burger Lab is preparing your food' : 'Daniel is heading to you', style: Z.t(13)),
                  ]),
                ),
                Ring(progress: t, size: 66, stroke: 7, child: Text('${(t * 100).round()}%', style: Z.h(13))),
              ]),
              const SizedBox(height: 18),
              Row(children: [
                for (var i = 0; i < steps.length; i++) ...[
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 400),
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: i <= stage ? Z.green : Colors.white,
                      shape: BoxShape.circle,
                      boxShadow: i == stage ? Z.glow(Z.green, .4) : null,
                    ),
                    child: Icon(icons[i], size: 18, color: i <= stage ? Colors.white : Z.hint),
                  ),
                  if (i < steps.length - 1)
                    Expanded(
                      child: Container(
                        height: 4,
                        margin: const EdgeInsets.symmetric(horizontal: 3),
                        decoration: BoxDecoration(color: Z.line, borderRadius: BorderRadius.circular(4)),
                        child: FractionallySizedBox(
                          alignment: Alignment.centerLeft,
                          widthFactor: i < stage ? 1.0 : 0.0,
                          child: Container(decoration: BoxDecoration(color: Z.green, borderRadius: BorderRadius.circular(4))),
                        ),
                      ),
                    ),
                ],
              ]),
              const SizedBox(height: 6),
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [for (final s in steps) Text(s, style: Z.t(9.5, w: FontWeight.w700))]),
              const SizedBox(height: 18),
              Box(
                child: Row(children: [
                  Avatar('Daniel R', size: 54, image: Img.riderWave, color: Z.green),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text('Daniel Rivera', style: Z.h(16)),
                      Row(children: [const Icon(Icons.star_rounded, color: Z.yellowDeep, size: 15), Flexible(child: Text(' 4.9 · 2,140 trips', maxLines: 1, overflow: TextOverflow.ellipsis, style: Z.t(12)))]),
                      Text('Scooter · ZG 482', maxLines: 1, overflow: TextOverflow.ellipsis, style: Z.t(12)),
                    ]),
                  ),
                  CircleBtn(icon: Icons.chat_bubble_rounded, bg: Z.greenSoft, fg: Z.greenDeep, onTap: () => go(context, const ChatScreen())),
                  const SizedBox(width: 8),
                  CircleBtn(icon: Icons.call_rounded, bg: Z.green, fg: Colors.white, onTap: () => _call(context)),
                ]),
              ),
              const SizedBox(height: 12),
              Box(
                color: Z.yellowSoft,
                shadow: const [],
                child: Row(children: [
                  const Icon(Icons.pin_rounded, color: Z.ink),
                  const SizedBox(width: 10),
                  Expanded(child: Text('Share this code with your rider at the door', style: Z.t(13, color: Z.ink2, w: FontWeight.w600))),
                  Text('4 8 2 1', style: Z.h(20, w: FontWeight.w900)),
                ]),
              ),
              const SizedBox(height: 12),
              Box(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('Delivery details', style: Z.h(16)),
                  const SizedBox(height: 10),
                  _row(Icons.storefront_rounded, 'From', 'Burger Lab · 12 Main Blvd'),
                  _row(Icons.home_rounded, 'To', Store.i.addresses[Store.i.addr].line),
                  _row(Icons.payments_rounded, 'Payment', 'Paid by card'),
                ]),
              ),
              const SizedBox(height: 14),
              if (stage < 2)
                GhostBtn(
                  label: 'Cancel order',
                  icon: Icons.close_rounded,
                  color: Z.red,
                  onTap: () async {
                    if (await confirm(context, title: 'Cancel this order?', body: 'The restaurant has started preparing. You will get a full refund to your wallet.', yes: 'Cancel order', image: Img.stEmpty)) {
                      timer?.cancel();
                      Store.i.activeOrder = null;
                      Store.i.ping();
                      if (!context.mounted) return;
                      toast(context, 'Order cancelled. Refund sent to wallet');
                      goRoot(context, const Shell());
                    }
                  },
                )
              else
                GhostBtn(label: 'Get help with this order', icon: Icons.help_rounded, onTap: () => go(context, const ChatScreen(support: true))),
            ]),
          ),
        ),
      ]),
    );
  }

  Widget _row(IconData i, String a, String b) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(children: [Icon(i, size: 18, color: Z.greenDeep), const SizedBox(width: 10), Text('$a  ', style: Z.t(13)), Expanded(child: Text(b, textAlign: TextAlign.end, style: Z.h(13, w: FontWeight.w700)))]),
      );
}

void _call(BuildContext context) => showDialog(
      context: context,
      builder: (c) => Dialog(
        backgroundColor: Z.ink,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
        child: Padding(
          padding: const EdgeInsets.all(26),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Pulse(color: Z.green, size: 120, child: Avatar('Daniel R', size: 70, image: Img.riderWave)),
            const SizedBox(height: 12),
            Text('Calling Daniel...', style: Z.h(20, color: Colors.white)),
            const SizedBox(height: 4),
            Text('Your number is hidden for privacy', style: Z.t(12.5, color: Colors.white60)),
            const SizedBox(height: 20),
            Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              CircleBtn(icon: Icons.mic_off_rounded, bg: Z.ink3, fg: Colors.white, size: 54, onTap: () {}),
              const SizedBox(width: 18),
              CircleBtn(icon: Icons.call_end_rounded, bg: Z.red, fg: Colors.white, size: 62, onTap: () => Navigator.pop(c)),
              const SizedBox(width: 18),
              CircleBtn(icon: Icons.volume_up_rounded, bg: Z.ink3, fg: Colors.white, size: 54, onTap: () {}),
            ]),
          ]),
        ),
      ),
    );

class _Msg {
  final String text;
  final bool me;
  final String time;
  _Msg(this.text, this.me, this.time);
}

class ChatScreen extends StatefulWidget {
  final bool support;
  const ChatScreen({super.key, this.support = false});
  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final input = TextEditingController();
  final sc = ScrollController();
  bool typing = false;
  late final List<_Msg> msgs = widget.support
      ? [_Msg('Hi Ali 👋 I\'m Sara from Zingo support. How can I help you today?', false, '7:42 PM')]
      : [_Msg('Hi! I picked up your order from Burger Lab 🍔', false, '7:40 PM'), _Msg('On my way now, around 15 minutes.', false, '7:40 PM')];

  List<String> get quick => widget.support ? ['Where is my order?', 'Missing item', 'Change address', 'Refund status'] : ['Leave it at the door', 'Call me when outside', 'Please hurry 😊', 'Thank you!'];

  @override
  void dispose() {
    input.dispose();
    sc.dispose();
    super.dispose();
  }

  void send(String t) {
    if (t.trim().isEmpty) return;
    setState(() {
      msgs.add(_Msg(t.trim(), true, 'now'));
      input.clear();
      typing = true;
    });
    _down();
    Future.delayed(const Duration(milliseconds: 1600), () {
      if (!mounted) return;
      setState(() {
        typing = false;
        msgs.add(_Msg(widget.support ? 'Thanks! I\'ve checked your order, it\'s on the way and will arrive in about 12 minutes. Anything else?' : 'Got it 👍 See you soon!', false, 'now'));
      });
      _down();
    });
  }

  void _down() => Future.delayed(const Duration(milliseconds: 80), () {
        if (sc.hasClients) sc.animateTo(sc.position.maxScrollExtent + 80, duration: const Duration(milliseconds: 300), curve: Curves.easeOut);
      });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(children: [
          Container(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            decoration: BoxDecoration(color: Colors.white, boxShadow: Z.shadow(.04, 10, 4)),
            child: Row(children: [
              CircleBtn(icon: Icons.arrow_back_rounded, bg: Z.bg, onTap: () => Navigator.pop(context)),
              const SizedBox(width: 12),
              Stack(children: [
                Avatar(widget.support ? 'Sara Z' : 'Daniel R', size: 46, image: widget.support ? null : Img.riderWave, color: widget.support ? Z.blue : Z.green),
                Positioned(right: 0, bottom: 0, child: Container(width: 13, height: 13, decoration: BoxDecoration(color: Z.green, shape: BoxShape.circle, border: Border.all(color: Colors.white, width: 2)))),
              ]),
              const SizedBox(width: 10),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(widget.support ? 'Zingo Support' : 'Daniel · Your rider', style: Z.h(16)),
                  Text(typing ? 'typing...' : 'Online', style: Z.t(12, color: Z.greenDeep, w: FontWeight.w700)),
                ]),
              ),
              if (!widget.support) CircleBtn(icon: Icons.call_rounded, bg: Z.greenSoft, fg: Z.greenDeep, onTap: () => _call(context)),
            ]),
          ),
          Expanded(
            child: ListView.builder(
              controller: sc,
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 10),
              itemCount: msgs.length + (typing ? 1 : 0),
              itemBuilder: (_, i) {
                if (i == msgs.length) return const _Typing();
                final m = msgs[i];
                return Reveal(
                  key: ValueKey(i),
                  dy: 14,
                  child: Align(
                    alignment: m.me ? Alignment.centerRight : Alignment.centerLeft,
                    child: Container(
                      constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * .74),
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.fromLTRB(14, 10, 14, 8),
                      decoration: BoxDecoration(
                        gradient: m.me ? Z.grad : null,
                        color: m.me ? null : Colors.white,
                        borderRadius: BorderRadius.only(
                          topLeft: const Radius.circular(20),
                          topRight: const Radius.circular(20),
                          bottomLeft: Radius.circular(m.me ? 20 : 6),
                          bottomRight: Radius.circular(m.me ? 6 : 20),
                        ),
                      ),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                        Text(m.text, style: TextStyle(fontSize: 14.5, height: 1.35, fontWeight: FontWeight.w500, color: m.me ? Colors.white : Z.ink)),
                        const SizedBox(height: 3),
                        Row(mainAxisSize: MainAxisSize.min, children: [
                          Text(m.time, style: TextStyle(fontSize: 10.5, color: m.me ? Colors.white70 : Z.hint)),
                          if (m.me) const Padding(padding: EdgeInsets.only(left: 4), child: Icon(Icons.done_all_rounded, size: 14, color: Colors.white)),
                        ]),
                      ]),
                    ),
                  ),
                );
              },
            ),
          ),
          SizedBox(
            height: 46,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [for (final q in quick) Padding(padding: const EdgeInsets.only(right: 8, bottom: 6), child: ZChip(q, onTap: () => send(q)))],
            ),
          ),
          Container(
            padding: EdgeInsets.fromLTRB(12, 8, 12, 10 + MediaQuery.of(context).viewInsets.bottom * 0),
            color: Colors.white,
            child: Row(children: [
              CircleBtn(icon: Icons.add_photo_alternate_rounded, bg: Z.bg, fg: Z.sub, onTap: () => toast(context, 'Photo sharing opens here')),
              const SizedBox(width: 8),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  decoration: BoxDecoration(color: Z.bg, borderRadius: BorderRadius.circular(22)),
                  child: TextField(
                    controller: input,
                    onSubmitted: send,
                    style: Z.h(14.5, w: FontWeight.w500),
                    decoration: const InputDecoration(border: InputBorder.none, hintText: 'Type a message...', hintStyle: TextStyle(color: Z.hint)),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              CircleBtn(icon: Icons.send_rounded, bg: Z.green, fg: Colors.white, onTap: () => send(input.text)),
            ]),
          ),
        ]),
      ),
    );
  }
}

class _Typing extends StatefulWidget {
  const _Typing();
  @override
  State<_Typing> createState() => _TypingState();
}

double _hop(double v, int i) {
  final p = (v * 3 - i) % 3;
  if (p >= 1) return 0.0;
  return -4.0 * (1 - (p - .5).abs() * 2);
}

class _TypingState extends State<_Typing> with SingleTickerProviderStateMixin {
  late final AnimationController c = AnimationController(vsync: this, duration: const Duration(milliseconds: 900))..repeat();
  @override
  void dispose() {
    c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
        child: AnimatedBuilder(
          animation: c,
          builder: (_, __) => Row(mainAxisSize: MainAxisSize.min, children: [
            for (var i = 0; i < 3; i++)
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 2),
                width: 8,
                height: 8,
                transform: Matrix4.translationValues(0, _hop(c.value, i), 0),
                decoration: const BoxDecoration(color: Z.hint, shape: BoxShape.circle),
              ),
          ]),
        ),
      ),
    );
  }
}

class RateScreen extends StatefulWidget {
  const RateScreen({super.key});
  @override
  State<RateScreen> createState() => _RateScreenState();
}

class _RateScreenState extends State<RateScreen> {
  int food = 0;
  int rider = 0;
  final Set<String> tags = {};
  double tip = 0;
  bool done = false;
  static const labels = ['', 'Terrible', 'Bad', 'Okay', 'Good', 'Amazing!'];

  @override
  Widget build(BuildContext context) {
    if (done) {
      return Scaffold(
        body: Stack(children: [
          const Positioned.fill(child: Confetti()),
          SafeArea(
            child: EmptyState(image: Img.rwCoins, title: 'Thanks for your feedback!', sub: 'You earned +120 Zingo points.\nSee you next meal 💚', action: 'Back to home', onAction: () => goRoot(context, const Shell())),
          ),
        ]),
      );
    }
    return Page2(
      title: 'Rate your order',
      sub: 'Burger Lab · #ZG-48217',
      bottom: Btn(
        label: 'Submit feedback',
        onTap: food == 0
            ? null
            : () {
                Store.i.points += 120;
                setState(() => done = true);
              },
      ),
      children: [
        Reveal(child: Center(child: Floaty(child: Image.asset(Img.dBurger, height: 140)))),
        const SizedBox(height: 10),
        Center(child: Text('How was the food?', style: Z.h(22))),
        const SizedBox(height: 12),
        Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          for (var i = 1; i <= 5; i++)
            Tap(
              onTap: () => setState(() => food = i),
              child: AnimatedScale(
                scale: i <= food ? 1.15 : 1,
                duration: const Duration(milliseconds: 300),
                curve: Curves.elasticOut,
                child: Padding(padding: const EdgeInsets.all(4), child: Icon(i <= food ? Icons.star_rounded : Icons.star_outline_rounded, size: 46, color: i <= food ? Z.yellowDeep : Z.line)),
              ),
            ),
        ]),
        Center(
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 250),
            child: Text(labels[food], key: ValueKey(food), style: Z.h(15, color: Z.greenDeep)),
          ),
        ),
        const SizedBox(height: 14),
        Wrap(alignment: WrapAlignment.center, spacing: 8, runSpacing: 8, children: [
          for (final t in const ['Tasty', 'Hot & fresh', 'Good portion', 'Well packed', 'Great value', 'Fast'])
            ZChip(t, on: tags.contains(t), color: Z.green, icon: Icons.thumb_up_alt_rounded, onTap: () => setState(() => tags.contains(t) ? tags.remove(t) : tags.add(t))),
        ]),
        const SizedBox(height: 22),
        Box(
          child: Column(children: [
            Row(children: [
              Avatar('Daniel R', size: 48, image: Img.riderThumb),
              const SizedBox(width: 12),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('Rate Daniel', maxLines: 1, overflow: TextOverflow.ellipsis, style: Z.h(16)), Text('Your rider', style: Z.t(12.5))])),
              for (final v in const [1, 2])
                Padding(
                  padding: const EdgeInsets.only(left: 8),
                  child: Tap(
                    onTap: () => setState(() => rider = v),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 250),
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(color: rider == v ? (v == 2 ? Z.green : Z.red) : Z.bg, shape: BoxShape.circle),
                      child: Icon(v == 2 ? Icons.thumb_up_rounded : Icons.thumb_down_rounded, color: rider == v ? Colors.white : Z.sub),
                    ),
                  ),
                ),
            ]),
            if (rider == 2) ...[
              const SizedBox(height: 14),
              Align(alignment: Alignment.centerLeft, child: Text('Add a thank-you tip', style: Z.h(14, w: FontWeight.w700))),
              const SizedBox(height: 8),
              Row(children: [
                for (final v in const [1.0, 2.0, 3.0, 5.0])
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(right: 6),
                      child: ZChip(Z.money(v).replaceAll('.00', ''), on: tip == v, color: Z.green, onTap: () => setState(() => tip = v)),
                    ),
                  ),
              ]),
            ],
          ]),
        ),
        const SizedBox(height: 14),
        const ZField(hint: 'Tell us more (optional)', lines: 3, icon: Icons.rate_review_rounded),
        const SizedBox(height: 12),
        GhostBtn(label: 'Add photos', icon: Icons.photo_camera_rounded, onTap: () => toast(context, 'Camera opens here')),
      ],
    );
  }
}
