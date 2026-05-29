import 'dart:math';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);

  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      systemNavigationBarColor: Colors.black,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarIconBrightness: Brightness.light,
    ),
  );

  runApp(const MidnightCravingsApp());
}

class MidnightCravingsApp extends StatelessWidget {
  const MidnightCravingsApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => CartProvider()),
        ChangeNotifierProvider(create: (_) => FavoritesProvider()),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Midnight Cravings',
        theme: ThemeData(
          brightness: Brightness.dark,
          scaffoldBackgroundColor: Colors.black,
          useMaterial3: true,
          textTheme: GoogleFonts.poppinsTextTheme(),
        ),
        home: const MainNavigationScreen(),
      ),
    );
  }
}

class Palette {
  static const matteBlack = Color(0xFF0D0C0C);
  static const espresso = Color(0xFF1A1412);
  static const charcoal = Color(0xFF24201E);
  static const cream = Color(0xFFF7E7CE);
  static const warmOrange = Color(0xFFE48B43);
  static const goldBeige = Color(0xFFD6B98C);
}

class FoodItem {
  final String id;
  final String title;
  final String subtitle;
  final String category;
  final double price;
  final String image;
  final double rating;
  final int calories;
  final int prepTime;
  final List<String> ingredients;

  FoodItem({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.category,
    required this.price,
    required this.image,
    required this.rating,
    required this.calories,
    required this.prepTime,
    required this.ingredients,
  });
}

final List<FoodItem> allFoods = [
  FoodItem(
    id: '1',
    title: 'Truffle Angus Burger',
    subtitle: 'Double smoked beef',
    category: 'Burger',
    price: 24,
    image:
        'https://images.unsplash.com/photo-1568901346375-23c9450c58cd?q=80&w=1200',
    rating: 4.9,
    calories: 760,
    prepTime: 18,
    ingredients: ['Beef', 'Truffle', 'Cheddar'],
  ),
  FoodItem(
    id: '2',
    title: 'Firewood Pizza',
    subtitle: 'Stone oven mozzarella',
    category: 'Pizza',
    price: 28,
    image:
        'https://images.unsplash.com/photo-1513104890138-7c749659a591?q=80&w=1200',
    rating: 4.8,
    calories: 910,
    prepTime: 22,
    ingredients: ['Mozzarella', 'Basil'],
  ),
  FoodItem(
    id: '3',
    title: 'Luxury Sushi Set',
    subtitle: 'Salmon · Tuna · Caviar',
    category: 'Sushi',
    price: 36,
    image:
        'https://images.unsplash.com/photo-1579871494447-9811cf80d66c?q=80&w=1200',
    rating: 4.9,
    calories: 540,
    prepTime: 15,
    ingredients: ['Salmon', 'Rice', 'Seaweed'],
  ),
  FoodItem(
    id: '4',
    title: 'Creamy Alfredo Pasta',
    subtitle: 'Parmesan cream sauce',
    category: 'Pasta',
    price: 22,
    image:
        'https://images.unsplash.com/photo-1621996346565-e3dbc646d9a9?q=80&w=1200',
    rating: 4.7,
    calories: 680,
    prepTime: 17,
    ingredients: ['Parmesan', 'Cream'],
  ),
  FoodItem(
    id: '5',
    title: 'Midnight Mocktail',
    subtitle: 'Orange cinnamon sparkle',
    category: 'Mocktail',
    price: 12,
    image:
        'https://images.unsplash.com/photo-1544145945-f90425340c7e?q=80&w=1200',
    rating: 4.8,
    calories: 120,
    prepTime: 8,
    ingredients: ['Orange', 'Mint'],
  ),
  FoodItem(
    id: '6',
    title: 'Luxury Chocolate Cake',
    subtitle: 'Dark cocoa layers',
    category: 'Dessert',
    price: 18,
    image:
        'https://images.unsplash.com/photo-1578985545062-69928b1d9587?q=80&w=1200',
    rating: 5.0,
    calories: 580,
    prepTime: 10,
    ingredients: ['Chocolate', 'Cream'],
  ),
];

class CartProvider extends ChangeNotifier {
  final Map<String, int> _items = {};

  Map<String, int> get items => _items;

  void addItem(String id) {
    if (_items.containsKey(id)) {
      _items[id] = _items[id]! + 1;
    } else {
      _items[id] = 1;
    }

    notifyListeners();
  }

  void removeItem(String id) {
    if (!_items.containsKey(id)) return;

    if (_items[id] == 1) {
      _items.remove(id);
    } else {
      _items[id] = _items[id]! - 1;
    }

    notifyListeners();
  }

  int quantity(String id) {
    return _items[id] ?? 0;
  }

  double total() {
    double sum = 0;

    _items.forEach((id, qty) {
      final item = allFoods.firstWhere((e) => e.id == id);
      sum += item.price * qty;
    });

    return sum;
  }
}

class FavoritesProvider extends ChangeNotifier {
  final Set<String> _favorites = {};

  bool isFavorite(String id) => _favorites.contains(id);

  void toggle(String id) {
    if (_favorites.contains(id)) {
      _favorites.remove(id);
    } else {
      _favorites.add(id);
    }

    notifyListeners();
  }
}

class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  int index = 0;

  final pages = const [
    HomeScreen(),
    SearchScreen(),
    FavoritesScreen(),
    CartScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: index, children: pages),
      bottomNavigationBar: Container(
        height: 90,
        margin: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(.05),
          borderRadius: BorderRadius.circular(30),
          border: Border.all(color: Colors.white.withOpacity(.08)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            navItem(Icons.home_rounded, 0),
            navItem(Icons.search_rounded, 1),
            navItem(Icons.favorite_rounded, 2),
            navItem(Icons.shopping_bag_rounded, 3),
          ],
        ),
      ),
    );
  }

  Widget navItem(IconData icon, int i) {
    final active = index == i;

    return GestureDetector(
      onTap: () {
        setState(() {
          index = i;
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 400),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: active
              ? Palette.warmOrange.withOpacity(.2)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Icon(
          icon,
          color: active ? Palette.warmOrange : Palette.cream.withOpacity(.6),
        ),
      ),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String selectedCategory = 'All';

  final categories = [
    'All',
    'Burger',
    'Pizza',
    'Sushi',
    'Pasta',
    'Dessert',
    'Mocktail',
  ];

  @override
  Widget build(BuildContext context) {
    final filtered = selectedCategory == 'All'
        ? allFoods
        : allFoods.where((e) => e.category == selectedCategory).toList();

    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Midnight\nCravings',
                      style: GoogleFonts.cormorantGaramond(
                        fontSize: 60,
                        height: .95,
                        fontWeight: FontWeight.w700,
                        color: Palette.cream,
                      ),
                    ).animate().fade().slideY(begin: .2),
                    const SizedBox(height: 16),
                    Text(
                      'Luxury late-night dining experience',
                      style: TextStyle(color: Palette.cream.withOpacity(.6)),
                    ),
                    const SizedBox(height: 30),
                    SizedBox(
                      height: 50,
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        itemCount: categories.length,
                        itemBuilder: (_, i) {
                          final active = categories[i] == selectedCategory;

                          return GestureDetector(
                            onTap: () {
                              setState(() {
                                selectedCategory = categories[i];
                              });
                            },
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 350),
                              margin: const EdgeInsets.only(right: 12),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 24,
                              ),
                              decoration: BoxDecoration(
                                color: active
                                    ? Palette.warmOrange.withOpacity(.15)
                                    : Colors.white.withOpacity(.04),
                                borderRadius: BorderRadius.circular(24),
                              ),
                              child: Center(
                                child: Text(
                                  categories[i],
                                  style: TextStyle(
                                    color: active
                                        ? Palette.warmOrange
                                        : Palette.cream,
                                  ),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              sliver: SliverGrid(
                delegate: SliverChildBuilderDelegate((context, index) {
                  return FoodCard(food: filtered[index]);
                }, childCount: filtered.length),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 1,
                  mainAxisSpacing: 30,
                  childAspectRatio: .72,
                ),
              ),
            ),
            const SliverToBoxAdapter(child: SizedBox(height: 120)),
          ],
        ),
      ),
    );
  }
}

class FoodCard extends StatelessWidget {
  final FoodItem food;

  const FoodCard({super.key, required this.food});

  @override
  Widget build(BuildContext context) {
    final favorites = Provider.of<FavoritesProvider>(context);

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          PageRouteBuilder(
            transitionDuration: const Duration(milliseconds: 700),
            pageBuilder: (_, animation, __) {
              return FadeTransition(
                opacity: animation,
                child: FoodDetailScreen(food: food),
              );
            },
          ),
        );
      },
      child: Stack(
        children: [
          Positioned.fill(
            top: 110,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(40),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(40),
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.white.withOpacity(.08),
                        Colors.white.withOpacity(.03),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          Hero(
            tag: food.id,
            child: Container(
              height: 340,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(38),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(.5),
                    blurRadius: 40,
                    offset: const Offset(0, 25),
                  ),
                ],
                image: DecorationImage(
                  image: CachedNetworkImageProvider(food.image),
                  fit: BoxFit.cover,
                ),
              ),
            ),
          ),
          Positioned(
            top: 20,
            right: 20,
            child: GestureDetector(
              onTap: () {
                favorites.toggle(food.id);
              },
              child: CircleAvatar(
                backgroundColor: Colors.black.withOpacity(.3),
                child: Icon(
                  favorites.isFavorite(food.id)
                      ? Icons.favorite
                      : Icons.favorite_border,
                  color: Palette.warmOrange,
                ),
              ),
            ),
          ),
          Positioned(
            left: 28,
            right: 28,
            bottom: 42,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  food.title,
                  style: GoogleFonts.cormorantGaramond(
                    fontSize: 34,
                    fontWeight: FontWeight.w700,
                    color: Palette.cream,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  food.subtitle,
                  style: TextStyle(color: Palette.cream.withOpacity(.7)),
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '\$${food.price.toStringAsFixed(0)}',
                      style: GoogleFonts.cormorantGaramond(
                        fontSize: 42,
                        fontWeight: FontWeight.w700,
                        color: Palette.goldBeige,
                      ),
                    ),
                    Row(
                      children: [
                        const Icon(Icons.star_rounded, color: Colors.amber),
                        const SizedBox(width: 6),
                        Text(
                          food.rating.toString(),
                          style: const TextStyle(color: Palette.cream),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ).animate().fade().scale(duration: 700.ms, curve: Curves.easeOutExpo),
    );
  }
}

class FoodDetailScreen extends StatefulWidget {
  final FoodItem food;

  const FoodDetailScreen({super.key, required this.food});

  @override
  State<FoodDetailScreen> createState() => _FoodDetailScreenState();
}

class _FoodDetailScreenState extends State<FoodDetailScreen> {
  int quantity = 1;

  @override
  Widget build(BuildContext context) {
    final cart = Provider.of<CartProvider>(context);

    return Scaffold(
      body: Stack(
        children: [
          Hero(
            tag: widget.food.id,
            child: SizedBox(
              height: 430,
              width: double.infinity,
              child: CachedNetworkImage(
                imageUrl: widget.food.image,
                fit: BoxFit.cover,
              ),
            ),
          ),
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.transparent,
                    Palette.matteBlack.withOpacity(.2),
                    Palette.matteBlack,
                    Palette.matteBlack,
                  ],
                ),
              ),
            ),
          ),
          SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      backButton(context),
                      backButton(context, icon: Icons.favorite_border),
                    ],
                  ),
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.all(28),
                  decoration: BoxDecoration(
                    color: Palette.espresso.withOpacity(.95),
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(40),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.food.title,
                        style: GoogleFonts.cormorantGaramond(
                          fontSize: 42,
                          color: Palette.cream,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        widget.food.subtitle,
                        style: TextStyle(
                          color: Palette.cream.withOpacity(.7),
                          height: 1.6,
                        ),
                      ),
                      const SizedBox(height: 24),
                      Wrap(
                        spacing: 12,
                        runSpacing: 12,
                        children: widget.food.ingredients
                            .map((e) => ingredient(e))
                            .toList(),
                      ),
                      const SizedBox(height: 24),
                      Row(
                        children: [
                          infoCard('${widget.food.calories}', 'Calories'),
                          const SizedBox(width: 12),
                          infoCard('${widget.food.prepTime}', 'Minutes'),
                        ],
                      ),
                      const SizedBox(height: 24),
                      Row(
                        children: [
                          qtyButton(Icons.remove, () {
                            if (quantity > 1) {
                              setState(() => quantity--);
                            }
                          }),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 24),
                            child: Text(
                              quantity.toString(),
                              style: const TextStyle(
                                fontSize: 24,
                                color: Palette.cream,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          qtyButton(Icons.add, () {
                            setState(() => quantity++);
                          }),
                        ],
                      ),
                      const SizedBox(height: 30),
                      GestureDetector(
                        onTap: () {
                          for (int i = 0; i < quantity; i++) {
                            cart.addItem(widget.food.id);
                          }

                          final snackBar = SnackBar(
                            behavior: SnackBarBehavior.floating,
                            backgroundColor: Colors.transparent,
                            elevation: 0,
                            duration: const Duration(seconds: 3),

                            content: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 20,
                                vertical: 18,
                              ),

                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(24),

                                gradient: LinearGradient(
                                  colors: [
                                    Palette.warmOrange.withOpacity(.95),
                                    Palette.goldBeige.withOpacity(.95),
                                  ],
                                ),

                                boxShadow: [
                                  BoxShadow(
                                    color: Palette.warmOrange.withOpacity(.35),
                                    blurRadius: 30,
                                    offset: const Offset(0, 15),
                                  ),
                                ],
                              ),

                              child: Row(
                                children: [
                                  Container(
                                    width: 48,
                                    height: 48,

                                    decoration: BoxDecoration(
                                      color: Colors.black.withOpacity(.12),
                                      borderRadius: BorderRadius.circular(16),
                                    ),

                                    child: const Icon(
                                      Icons.check_rounded,
                                      color: Colors.black,
                                    ),
                                  ),

                                  const SizedBox(width: 16),

                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text(
                                          'Added to Cart',
                                          style: GoogleFonts.poppins(
                                            color: Colors.black,
                                            fontWeight: FontWeight.w700,
                                            fontSize: 16,
                                          ),
                                        ),

                                        const SizedBox(height: 4),

                                        Text(
                                          widget.food.title,
                                          style: GoogleFonts.poppins(
                                            color: Colors.black.withOpacity(
                                              .75,
                                            ),
                                            fontSize: 13,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),

                                  GestureDetector(
                                    onTap: () {
                                      ScaffoldMessenger.of(
                                        context,
                                      ).hideCurrentSnackBar();

                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (_) => const CartScreen(),
                                        ),
                                      );
                                    },

                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 18,
                                        vertical: 12,
                                      ),

                                      decoration: BoxDecoration(
                                        color: Colors.black,
                                        borderRadius: BorderRadius.circular(16),
                                      ),

                                      child: Text(
                                        'View Cart',
                                        style: GoogleFonts.poppins(
                                          color: Colors.white,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );

                          ScaffoldMessenger.of(context)
                            ..hideCurrentSnackBar()
                            ..showSnackBar(snackBar);
                        },
                        child:
                            Container(
                                  height: 74,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(28),
                                    gradient: const LinearGradient(
                                      colors: [
                                        Palette.warmOrange,
                                        Palette.goldBeige,
                                      ],
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Palette.warmOrange.withOpacity(
                                          .4,
                                        ),
                                        blurRadius: 35,
                                        offset: const Offset(0, 18),
                                      ),
                                    ],
                                  ),
                                  child: Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Padding(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 24,
                                        ),
                                        child: Text(
                                          'Add to Cart',
                                          style: GoogleFonts.poppins(
                                            color: Colors.black,
                                            fontWeight: FontWeight.w700,
                                            fontSize: 16,
                                          ),
                                        ),
                                      ),
                                      Padding(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 24,
                                        ),
                                        child: Text(
                                          '\$${(widget.food.price * quantity).toStringAsFixed(0)}',
                                          style: GoogleFonts.cormorantGaramond(
                                            color: Colors.black,
                                            fontSize: 38,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                )
                                .animate(
                                  onPlay: (controller) =>
                                      controller.repeat(reverse: true),
                                )
                                .shimmer(duration: 2500.ms),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget ingredient(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(.04),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Text(text, style: TextStyle(color: Colors.white)),
    );
  }

  Widget infoCard(String value, String label) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(.05),
          borderRadius: BorderRadius.circular(24),
        ),
        child: Column(
          children: [
            Text(
              value,
              style: const TextStyle(
                color: Palette.warmOrange,
                fontWeight: FontWeight.bold,
                fontSize: 20,
              ),
            ),
            const SizedBox(height: 8),
            Text(label, style: TextStyle(color: Colors.white)),
          ],
        ),
      ),
    );
  }

  Widget qtyButton(IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 54,
        height: 54,
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(.05),
          borderRadius: BorderRadius.circular(18),
        ),
        child: Icon(icon),
      ),
    );
  }

  Widget backButton(
    BuildContext context, {
    IconData icon = Icons.arrow_back_ios_new,
  }) {
    return GestureDetector(
      onTap: () => Navigator.pop(context),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
          child: Container(
            width: 54,
            height: 54,
            color: Colors.black.withOpacity(.2),
            child: Icon(icon, color: Colors.white),
          ),
        ),
      ),
    );
  }
}

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final cart = Provider.of<CartProvider>(context);

    final items = allFoods.where((e) => cart.items.containsKey(e.id)).toList();

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        title: const Text('Your Cart'),
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              itemCount: items.length,
              itemBuilder: (_, i) {
                final item = items[i];
                final qty = cart.quantity(item.id);

                return ListTile(
                  leading: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: CachedNetworkImage(
                      imageUrl: item.image,
                      width: 70,
                      height: 70,
                      fit: BoxFit.cover,
                    ),
                  ),
                  title: Text(item.title),
                  subtitle: Text('Qty: $qty'),
                  trailing: Text('\$${(item.price * qty).toStringAsFixed(0)}'),
                );
              },
            ),
          ),
          Container(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Total',
                      style: TextStyle(
                        color: Palette.warmOrange,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      '\$${cart.total().toStringAsFixed(0)}',
                      style: const TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                        color: Palette.warmOrange,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Container(
                  height: 70,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(24),
                    gradient: const LinearGradient(
                      colors: [Palette.warmOrange, Palette.goldBeige],
                    ),
                  ),
                  child: const Center(
                    child: Text(
                      'Proceed to Checkout',
                      style: TextStyle(
                        color: Colors.black,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final favorites = Provider.of<FavoritesProvider>(context);

    final items = allFoods.where((e) => favorites.isFavorite(e.id)).toList();

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        title: const Text('Favorites'),
      ),
      body: ListView.builder(
        itemCount: items.length,
        itemBuilder: (_, i) {
          final item = items[i];

          return ListTile(
            leading: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: CachedNetworkImage(
                imageUrl: item.image,
                width: 70,
                height: 70,
                fit: BoxFit.cover,
              ),
            ),
            title: Text(item.title),
            subtitle: Text(item.subtitle),
          );
        },
      ),
    );
  }
}

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  String query = '';

  @override
  Widget build(BuildContext context) {
    final results = allFoods.where((e) {
      return e.title.toLowerCase().contains(query.toLowerCase());
    }).toList();

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        title: const Text('Search'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(20),
            child: TextField(
              onChanged: (v) {
                setState(() {
                  query = v;
                });
              },
              decoration: InputDecoration(
                filled: true,
                fillColor: Colors.white.withOpacity(.05),
                hintText: 'Search premium food...',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(24),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: results.length,
              itemBuilder: (_, i) {
                final item = results[i];

                return ListTile(
                  leading: ClipRRect(
                    borderRadius: BorderRadius.circular(14),
                    child: CachedNetworkImage(
                      imageUrl: item.image,
                      width: 70,
                      height: 70,
                      fit: BoxFit.cover,
                    ),
                  ),
                  title: Text(item.title),
                  subtitle: Text(item.subtitle),
                  trailing: Text('\$${item.price.toStringAsFixed(0)}'),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
