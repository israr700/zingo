import 'package:flutter/material.dart';
import 'kit/kit.dart';

/// Demo data + app state (no server) — Developed by Israr
class Dish {
  final String id, name, desc, img, cat;
  final double price, rating;
  final int cal, mins;
  final bool popular, veg, spicy;
  const Dish(this.id, this.name, this.desc, this.img, this.price, {this.cat = 'Mains', this.rating = 4.7, this.cal = 640, this.mins = 15, this.popular = false, this.veg = false, this.spicy = false});
}

class Rest {
  final String id, name, cuisine, img, offer, address;
  final double rating, fee, km;
  final int reviews, mins;
  final bool pro, open;
  final Color tint;
  final List<String> tags;
  final List<Dish> menu;
  const Rest(this.id, this.name, this.cuisine, this.img, {required this.rating, required this.reviews, required this.mins, required this.fee, required this.km, this.offer = '', this.pro = false, this.open = true, required this.tint, this.tags = const [], required this.menu, this.address = ''});
  String get time => '$mins-${mins + 10} min';
}

class Cat {
  final String name, img;
  const Cat(this.name, this.img);
}

class CartLine {
  final Dish dish;
  final Rest rest;
  int qty;
  final String size;
  final List<String> extras;
  final double unit;
  final String note;
  CartLine(this.dish, this.rest, this.qty, {this.size = 'Regular', this.extras = const [], required this.unit, this.note = ''});
  double get total => unit * qty;
}

class Order {
  final String id, restName, img, date, status;
  final List<String> items;
  final double total;
  final double rating;
  const Order(this.id, this.restName, this.img, this.items, this.total, this.date, this.status, {this.rating = 0});
}

class Addr {
  final String label, line, note;
  final IconData icon;
  const Addr(this.label, this.line, this.icon, {this.note = ''});
}

class PayCard {
  final String brand, last4, exp, holder;
  final Color color;
  const PayCard(this.brand, this.last4, this.exp, this.holder, this.color);
}

class Notif {
  final String title, body, time;
  final IconData icon;
  final Color color;
  bool read;
  Notif(this.title, this.body, this.time, this.icon, this.color, {this.read = false});
}

const cats = [
  Cat('Burgers', Img.catBurger), Cat('Pizza', Img.catPizza), Cat('Biryani', Img.catBiryani), Cat('Sushi', Img.catSushi), Cat('Ramen', Img.catRamen),
  Cat('Chicken', Img.catChicken), Cat('Healthy', Img.catSalad), Cat('Donuts', Img.catDonut), Cat('Shakes', Img.catShake), Cat('Ice cream', Img.catIcecream),
];

const rests = [
  Rest('r1', 'Burger Lab', 'Burgers · American', Img.dBurger, rating: 4.8, reviews: 2140, mins: 20, fee: 0, km: 1.2, offer: '30% OFF up to \$6', pro: true, tint: Color(0xFFFFE3C2), tags: ['Burgers', 'Shakes', 'Chicken'], address: '12 Main Blvd', menu: [
    Dish('d1', 'Classic Smash Burger', 'Double smashed beef, cheddar, pickles, house sauce, brioche bun. Served with crispy fries.', Img.dBurger, 11.90, cat: 'Burgers', rating: 4.9, cal: 860, popular: true),
    Dish('d2', 'Cheese Lover Burger', 'Juicy beef patty, triple cheese, lettuce, tomato and caramelised onion.', Img.catBurger, 9.50, cat: 'Burgers', rating: 4.7, cal: 720),
    Dish('d3', 'Crispy Chicken Bites', 'Golden fried chicken with honey-chilli dip.', Img.catChicken, 7.20, cat: 'Sides', rating: 4.6, cal: 540, spicy: true),
    Dish('d4', 'Chocolate Shake', 'Thick chocolate milkshake, whipped cream and fudge drizzle.', Img.catShake, 4.90, cat: 'Drinks', rating: 4.8, cal: 480, veg: true, popular: true),
    Dish('d5', 'Molten Lava Cake', 'Warm chocolate cake with a gooey centre and fresh strawberry.', Img.dLava, 5.50, cat: 'Desserts', rating: 4.9, cal: 410, veg: true),
  ]),
  Rest('r2', 'Napoli Fire', 'Pizza · Italian', Img.dPizza, rating: 4.7, reviews: 1820, mins: 25, fee: 1.49, km: 2.4, offer: 'Buy 1 Get 1', tint: Color(0xFFFFD9CF), tags: ['Pizza'], address: '48 Green Avenue', menu: [
    Dish('d6', 'Wood-fired Pepperoni', 'Tomato, fior di latte, spicy pepperoni, basil. 12 inch.', Img.dPizza, 13.50, cat: 'Pizza', rating: 4.8, cal: 980, popular: true, spicy: true),
    Dish('d7', 'Pepperoni Slice', 'A big New-York style slice, extra cheesy.', Img.catPizza, 4.20, cat: 'Pizza', rating: 4.6, cal: 380),
    Dish('d8', 'Pasta Alfredo', 'Creamy parmesan sauce, grilled chicken, fresh parsley.', Img.dPasta, 12.40, cat: 'Pasta', rating: 4.7, cal: 820),
    Dish('d9', 'Iced Caramel Latte', 'Double espresso, milk and caramel over ice.', Img.dCoffee, 4.60, cat: 'Drinks', rating: 4.8, cal: 220, veg: true),
  ]),
  Rest('r3', 'Royal Biryani House', 'Biryani · Desi', Img.dBiryani, rating: 4.9, reviews: 3560, mins: 30, fee: 0.99, km: 3.1, offer: 'Free raita & drink', pro: true, tint: Color(0xFFFFEBC2), tags: ['Biryani', 'Chicken'], address: '7 Park Street', menu: [
    Dish('d10', 'Chicken Dum Biryani', 'Aged basmati, slow-cooked chicken, saffron and fried onions in a copper handi.', Img.dBiryani, 10.90, cat: 'Biryani', rating: 4.9, cal: 910, popular: true, spicy: true),
    Dish('d11', 'Bowl Biryani', 'Single serving biryani with tender chicken leg.', Img.catBiryani, 7.90, cat: 'Biryani', rating: 4.7, cal: 680, spicy: true),
    Dish('d12', 'Fried Chicken Bucket', '8 crispy pieces, perfect for sharing.', Img.dChicken, 14.90, cat: 'Sides', rating: 4.6, cal: 1400),
  ]),
  Rest('r4', 'Sakura Sushi', 'Sushi · Japanese', Img.dSushi, rating: 4.8, reviews: 960, mins: 35, fee: 2.49, km: 4.0, offer: '20% OFF', tint: Color(0xFFFFE0DA), tags: ['Sushi', 'Ramen'], address: '3 Riverside', menu: [
    Dish('d13', 'Salmon Sushi Platter', '12 pieces of fresh salmon nigiri and uramaki with ginger and wasabi.', Img.dSushi, 18.90, cat: 'Sushi', rating: 4.9, cal: 620, popular: true),
    Dish('d14', 'Salmon Rolls', '4 sesame salmon avocado rolls.', Img.catSushi, 8.40, cat: 'Sushi', rating: 4.7, cal: 320),
    Dish('d15', 'Spicy Ramen', 'Rich pork broth, chashu, soft egg, nori, spring onion.', Img.dRamen, 12.90, cat: 'Ramen', rating: 4.8, cal: 760, spicy: true),
  ]),
  Rest('r5', 'Ramen Street', 'Ramen · Asian', Img.dRamen, rating: 4.6, reviews: 740, mins: 22, fee: 0.99, km: 1.8, tint: Color(0xFFEFE3D6), tags: ['Ramen'], address: '22 Main Blvd', menu: [
    Dish('d16', 'Tonkotsu Ramen', 'Creamy bone broth, egg, chashu and bamboo shoots.', Img.catRamen, 11.20, cat: 'Ramen', rating: 4.7, cal: 740, popular: true),
    Dish('d17', 'Fire Ramen', 'Extra spicy miso broth with chilli oil.', Img.dRamen, 12.50, cat: 'Ramen', rating: 4.6, cal: 790, spicy: true),
  ]),
  Rest('r6', 'Crispy Cluck', 'Fried chicken · Fast food', Img.dChicken, rating: 4.5, reviews: 2890, mins: 18, fee: 0, km: 0.9, offer: 'Free delivery', tint: Color(0xFFFFE5CC), tags: ['Chicken', 'Burgers'], address: '90 Green Avenue', menu: [
    Dish('d18', 'Family Bucket', '12 pieces, 2 large fries, 4 dips.', Img.dChicken, 19.90, cat: 'Buckets', rating: 4.6, cal: 2200, popular: true),
    Dish('d19', 'Hot Wings x6', 'Crispy, saucy and spicy.', Img.catChicken, 6.90, cat: 'Wings', rating: 4.5, cal: 520, spicy: true),
  ]),
  Rest('r7', 'Green Bowl', 'Healthy · Salads', Img.dSalad, rating: 4.7, reviews: 610, mins: 15, fee: 1.29, km: 1.5, offer: '15% OFF', tint: Color(0xFFDDF5D8), tags: ['Healthy'], address: '14 Park Street', menu: [
    Dish('d20', 'Grilled Chicken Caesar', 'Romaine, parmesan, croutons, grilled chicken, light caesar.', Img.dSalad, 9.90, cat: 'Salads', rating: 4.8, cal: 430, popular: true),
    Dish('d21', 'Greek Salad Bowl', 'Feta, olives, tomato, cucumber, red onion.', Img.catSalad, 8.20, cat: 'Salads', rating: 4.6, cal: 320, veg: true),
  ]),
  Rest('r8', 'Sweet Tooth', 'Desserts · Coffee', Img.dPancakes, rating: 4.9, reviews: 1290, mins: 20, fee: 0.99, km: 2.0, offer: 'Free cookie', pro: true, tint: Color(0xFFFFE3EC), tags: ['Donuts', 'Ice cream', 'Shakes'], address: '5 Riverside', menu: [
    Dish('d22', 'Berry Pancake Stack', 'Fluffy pancakes, maple syrup, butter and fresh berries.', Img.dPancakes, 8.90, cat: 'Breakfast', rating: 4.9, cal: 690, veg: true, popular: true),
    Dish('d23', 'Chocolate Donut', 'Glazed with dark chocolate and sprinkles.', Img.catDonut, 2.90, cat: 'Sweets', rating: 4.7, cal: 300, veg: true),
    Dish('d24', 'Triple Scoop Cone', 'Strawberry, vanilla and chocolate with a cherry.', Img.catIcecream, 4.50, cat: 'Sweets', rating: 4.8, cal: 420, veg: true),
    Dish('d25', 'Lava Cake', 'Gooey chocolate centre.', Img.dLava, 5.90, cat: 'Sweets', rating: 4.9, cal: 410, veg: true),
    Dish('d26', 'Iced Caramel Coffee', 'Smooth cold brew, caramel and cream.', Img.dCoffee, 4.40, cat: 'Coffee', rating: 4.8, cal: 210, veg: true),
  ]),
  Rest('r9', 'Taco Loco', 'Tacos · Mexican', Img.dTacos, rating: 4.6, reviews: 530, mins: 25, fee: 1.49, km: 2.7, offer: '3 for 2', tint: Color(0xFFFFF0C2), tags: ['Healthy'], address: '61 Main Blvd', menu: [
    Dish('d27', 'Beef Tacos x3', 'Crunchy shells, spiced beef, salsa, cheese and sour cream.', Img.dTacos, 9.40, cat: 'Tacos', rating: 4.7, cal: 650, popular: true, spicy: true),
  ]),
  Rest('r10', 'Pasta Amore', 'Pasta · Italian', Img.dPasta, rating: 4.7, reviews: 880, mins: 28, fee: 0.99, km: 3.3, tint: Color(0xFFF7EBD8), tags: ['Pizza'], address: '18 Green Avenue', menu: [
    Dish('d28', 'Chicken Alfredo', 'Fettuccine in creamy parmesan sauce.', Img.dPasta, 12.90, cat: 'Pasta', rating: 4.8, cal: 840, popular: true),
    Dish('d29', 'Margherita Slice', 'Tomato, mozzarella, basil.', Img.catPizza, 3.90, cat: 'Pizza', rating: 4.5, cal: 340, veg: true),
  ]),
];

List<Dish> get allDishes => [for (final r in rests) ...r.menu];
Rest restOf(Dish d) => rests.firstWhere((r) => r.menu.contains(d));

/// Global app state
class Store extends ChangeNotifier {
  Store._();
  static final Store i = Store._();

  String name = 'Ali Hassan';
  String phone = '+1 415 555 0132';
  String email = 'ali.hassan@mail.com';
  bool pro = false;
  double wallet = 42.50;
  int points = 2340;

  final List<CartLine> cart = [];
  final Set<String> favRests = {'r1', 'r8'};
  final Set<String> favDishes = {'d1', 'd22'};
  String promo = '';
  double tip = 2;
  int addr = 0;
  int pay = 1;

  final List<Addr> addresses = [
    const Addr('Home', '24 Green Avenue, Apt 5B', Icons.home_rounded, note: 'Ring the bell twice'),
    const Addr('Work', 'Tower 9, Main Blvd, Floor 12', Icons.work_rounded, note: 'Reception desk'),
    const Addr('Gym', 'FitZone, 7 Park Street', Icons.fitness_center_rounded),
  ];
  final List<PayCard> cards = [
    const PayCard('VISA', '4242', '08/28', 'ALI HASSAN', Color(0xFF0E1B14)),
    const PayCard('MASTERCARD', '8890', '11/27', 'ALI HASSAN', Color(0xFF0B9A58)),
  ];
  final List<Notif> notifs = [
    Notif('Your order is on the way', 'Daniel picked up your Classic Smash Burger. Arriving in 18 min.', '2 min ago', Icons.delivery_dining_rounded, Z.green),
    Notif('Weekend deal unlocked', 'Get 40% OFF at Napoli Fire this weekend with code PIZZA40.', '1 h ago', Icons.local_offer_rounded, Z.orange),
    Notif('You earned 120 points', 'Thanks for rating your last order. Points added to your wallet.', '3 h ago', Icons.stars_rounded, Z.yellowDeep),
    Notif('Try Zingo Pro free', 'Free delivery on every order for 30 days.', 'Yesterday', Icons.workspace_premium_rounded, Z.ink, read: true),
    Notif('Order delivered', 'Hope you loved Royal Biryani House. Tap to rate.', 'Yesterday', Icons.check_circle_rounded, Z.green, read: true),
  ];
  final List<Order> orders = const [
    Order('ZG-48102', 'Royal Biryani House', Img.dBiryani, ['1x Chicken Dum Biryani', '1x Fried Chicken Bucket'], 27.40, 'Yesterday, 8:42 PM', 'Delivered', rating: 5),
    Order('ZG-47755', 'Sweet Tooth', Img.dPancakes, ['2x Berry Pancake Stack', '1x Iced Caramel Coffee'], 23.10, 'Mon, 10:15 AM', 'Delivered', rating: 4),
    Order('ZG-47120', 'Napoli Fire', Img.dPizza, ['1x Wood-fired Pepperoni', '1x Pasta Alfredo'], 29.80, '28 Nov, 9:05 PM', 'Cancelled'),
    Order('ZG-46610', 'Sakura Sushi', Img.dSushi, ['1x Salmon Sushi Platter'], 22.30, '21 Nov, 7:30 PM', 'Delivered', rating: 5),
  ];
  String? activeOrder;

  int get count => cart.fold(0, (a, b) => a + b.qty);
  double get subtotal => cart.fold(0.0, (a, b) => a + b.total);
  Rest? get cartRest => cart.isEmpty ? null : cart.first.rest;
  double get delivery => cart.isEmpty || pro || subtotal >= 30 ? 0.0 : (cartRest?.fee ?? 0.0) + 1.0;
  double get service => cart.isEmpty ? 0.0 : 0.99;
  double get discount => promo == 'ZINGO50' ? (subtotal * .5).clamp(0, 10).toDouble() : (promo == 'FREEDEL' ? delivery : 0.0);
  double get total => subtotal + delivery + service + tip - discount;

  void add(Dish d, {int qty = 1, String size = 'Regular', List<String> extras = const [], double? unit, String note = ''}) {
    final r = restOf(d);
    if (cart.isNotEmpty && cart.first.rest.id != r.id) cart.clear();
    final u = unit ?? d.price;
    final ex = cart.where((l) => l.dish.id == d.id && l.size == size && l.extras.join() == extras.join()).toList();
    if (ex.isNotEmpty) {
      ex.first.qty += qty;
    } else {
      cart.add(CartLine(d, r, qty, size: size, extras: extras, unit: u, note: note));
    }
    notifyListeners();
  }

  int qtyOf(Dish d) => cart.where((l) => l.dish.id == d.id).fold(0, (a, b) => a + b.qty);

  void setQty(CartLine l, int q) {
    if (q <= 0) {
      cart.remove(l);
    } else {
      l.qty = q;
    }
    notifyListeners();
  }

  void dec(Dish d) {
    final ls = cart.where((l) => l.dish.id == d.id).toList();
    if (ls.isEmpty) return;
    setQty(ls.last, ls.last.qty - 1);
  }

  void clear() {
    cart.clear();
    promo = '';
    notifyListeners();
  }

  void toggleFavRest(String id) {
    favRests.contains(id) ? favRests.remove(id) : favRests.add(id);
    notifyListeners();
  }

  void toggleFavDish(String id) {
    favDishes.contains(id) ? favDishes.remove(id) : favDishes.add(id);
    notifyListeners();
  }

  void ping() => notifyListeners();
}
