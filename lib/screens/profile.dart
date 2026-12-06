import 'package:flutter/material.dart';
import '../kit/kit.dart';
import '../data.dart';
import 'account.dart';
import 'auth.dart';
import 'tracking.dart';

class ProfileTab extends StatelessWidget {
  const ProfileTab({super.key});

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.of(context).padding.top;
    return AnimatedBuilder(
      animation: Store.i,
      builder: (_, __) {
        final s = Store.i;
        return ListView(physics: const BouncingScrollPhysics(), padding: EdgeInsets.fromLTRB(20, top + 14, 20, 140), children: [
          Row(children: [
            Expanded(child: Text('Profile', style: Z.h(30, w: FontWeight.w900))),
            CircleBtn(icon: Icons.settings_rounded, onTap: () => go(context, const SettingsScreen())),
          ]),
          const SizedBox(height: 16),
          Reveal(
            child: Box(
              onTap: () => go(context, const EditProfileScreen()),
              gradient: Z.grad,
              padding: const EdgeInsets.all(18),
              child: Row(children: [
                Container(
                  width: 70,
                  height: 70,
                  decoration: BoxDecoration(color: Colors.white, shape: BoxShape.circle, border: Border.all(color: Colors.white54, width: 3)),
                  child: Center(child: Text(Store.i.name.trim().split(' ').where((w) => w.isNotEmpty).take(2).map((w) => w[0].toUpperCase()).join(), style: Z.h(24, color: Z.greenDeep, w: FontWeight.w800))),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Row(children: [
                      Flexible(child: Text(s.name, overflow: TextOverflow.ellipsis, style: Z.h(20, color: Colors.white))),
                      if (s.pro) ...[const SizedBox(width: 6), const Tag('PRO', color: Z.ink, bg: Z.yellow)],
                    ]),
                    const SizedBox(height: 3),
                    Text(s.phone, style: Z.t(13, color: Colors.white.withValues(alpha: .85))),
                    Text(s.email, style: Z.t(13, color: Colors.white.withValues(alpha: .85))),
                  ]),
                ),
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(color: Colors.white.withValues(alpha: .2), shape: BoxShape.circle),
                  child: const Icon(Icons.edit_rounded, color: Colors.white, size: 19),
                ),
              ]),
            ),
          ),
          const SizedBox(height: 14),
          Reveal(
            delay: 60,
            child: Row(children: [
              _stat(context, '${s.orders.length + 44}', 'Orders', Icons.receipt_long_rounded, Z.green, null),
              const SizedBox(width: 10),
              _stat(context, Z.compact(s.points), 'Points', Icons.stars_rounded, Z.yellowDeep, () => go(context, const WalletScreen())),
              const SizedBox(width: 10),
              _stat(context, Z.money(s.wallet).replaceAll('.00', ''), 'Wallet', Icons.account_balance_wallet_rounded, Z.blue, () => go(context, const WalletScreen())),
            ]),
          ),
          const SizedBox(height: 14),
          Reveal(
            delay: 100,
            child: Tap(
              scale: .98,
              onTap: () => go(context, const ProScreen()),
              child: Container(
                height: 96,
                decoration: BoxDecoration(gradient: Z.gradDark, borderRadius: BorderRadius.circular(24)),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(24),
                  child: Shine(
                    opacity: .14,
                    child: Row(children: [
                      const SizedBox(width: 14),
                      Floaty(amp: 5, child: Image.asset(Img.rwTrophy, width: 64)),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center, children: [
                          Text(s.pro ? 'You are Zingo PRO' : 'Upgrade to Zingo PRO', style: Z.h(16, color: Colors.white)),
                          Text(s.pro ? 'Free delivery on every order' : 'Save \$12+ every month', style: Z.t(12.5, color: Colors.white60)),
                        ]),
                      ),
                      const Icon(Icons.arrow_forward_ios_rounded, color: Z.yellow, size: 16),
                      const SizedBox(width: 16),
                    ]),
                  ),
                ),
              ),
            ),
          ),
          _group('My account', [
            RowItem(icon: Icons.person_rounded, title: 'Personal info', sub: 'Name, phone, email', onTap: () => go(context, const EditProfileScreen())),
            RowItem(icon: Icons.location_on_rounded, title: 'Saved addresses', sub: '${s.addresses.length} addresses', color: Z.orange, onTap: () => go(context, const AddressesScreen())),
            RowItem(icon: Icons.credit_card_rounded, title: 'Payment methods', sub: '${s.cards.length} cards · Wallet', color: Z.blue, onTap: () => go(context, const PaymentsScreen())),
            RowItem(icon: Icons.favorite_rounded, title: 'Favourites', sub: '${s.favRests.length + s.favDishes.length} saved', color: Z.red, last: true, onTap: () => go(context, const FavouritesScreen())),
          ]),
          _group('Rewards', [
            RowItem(icon: Icons.account_balance_wallet_rounded, title: 'Zingo Wallet & points', sub: Z.money(s.wallet), onTap: () => go(context, const WalletScreen())),
            RowItem(icon: Icons.confirmation_number_rounded, title: 'Vouchers & promos', sub: '3 available', color: Z.orange, onTap: () => go(context, const VouchersScreen())),
            RowItem(icon: Icons.card_giftcard_rounded, title: 'Refer & earn \$10', sub: 'Invite friends to Zingo', color: Z.red, last: true, onTap: () => go(context, const ReferScreen())),
          ]),
          _group('Preferences', [
            RowItem(icon: Icons.notifications_rounded, title: 'Notifications', sub: '${s.notifs.where((n) => !n.read).length} unread', color: Z.yellowDeep, onTap: () => go(context, const NotificationsScreen())),
            RowItem(icon: Icons.language_rounded, title: 'Language', sub: 'English', color: Z.blue, onTap: () => pickLanguage(context)),
            RowItem(icon: Icons.tune_rounded, title: 'App settings', sub: 'Theme, privacy, data', color: Z.sub, last: true, onTap: () => go(context, const SettingsScreen())),
          ]),
          _group('Support', [
            RowItem(icon: Icons.help_rounded, title: 'Help center', sub: 'FAQs and guides', onTap: () => go(context, const HelpScreen())),
            RowItem(icon: Icons.support_agent_rounded, title: 'Chat with us', sub: 'We reply in ~2 min', color: Z.blue, onTap: () => go(context, const ChatScreen(support: true))),
            RowItem(icon: Icons.report_rounded, title: 'Report a problem', color: Z.red, onTap: () => go(context, const ReportScreen())),
            RowItem(icon: Icons.info_rounded, title: 'About Zingo', sub: 'Version 1.0.0', color: Z.sub, last: true, onTap: () => go(context, const AboutScreen())),
          ]),
          const SizedBox(height: 14),
          GhostBtn(
            label: 'Log out',
            icon: Icons.logout_rounded,
            color: Z.red,
            small: false,
            onTap: () async {
              if (await confirm(context, title: 'Log out?', body: 'You will need to verify your phone number again to log in.', yes: 'Log out')) {
                if (!context.mounted) return;
                goRoot(context, const LoginScreen());
              }
            },
          ),
          const SizedBox(height: 18),
          Center(child: Text.rich(TextSpan(text: 'Zingo v1.0.0  ·  Developed by ', style: Z.t(12), children: [TextSpan(text: 'Israr', style: Z.h(12, w: FontWeight.w800))]))),
        ]);
      },
    );
  }

  Widget _stat(BuildContext c, String v, String l, IconData i, Color col, VoidCallback? f) => Expanded(
        child: Box(
          onTap: f,
          padding: const EdgeInsets.all(14),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            IconTile(i, color: col, size: 36),
            const SizedBox(height: 10),
            FittedBox(fit: BoxFit.scaleDown, child: Text(v, style: Z.h(19))),
            Text(l, style: Z.t(12)),
          ]),
        ),
      );

  Widget _group(String title, List<Widget> items) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Padding(padding: const EdgeInsets.fromLTRB(6, 22, 0, 10), child: Text(title, style: Z.h(15, color: Z.sub, w: FontWeight.w700))),
        Box(padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2), child: Column(children: items)),
      ]);
}
