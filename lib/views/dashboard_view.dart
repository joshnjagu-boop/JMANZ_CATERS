import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../configs/app_colors.dart';
import '../configs/app_routes.dart';
import '../controllers/auth_controller.dart';
import '../controllers/cart_controller.dart';
import '../controllers/dish_controller.dart';
import '../controllers/order_controller.dart';
import '../models/dish_model.dart';
import 'cart_view.dart';
import 'dish_details_view.dart';
import 'orders_tab.dart';
import 'widgets/dish_card.dart';

class DashboardView extends StatefulWidget {
  const DashboardView({super.key});

  @override
  State<DashboardView> createState() => _DashboardViewState();
}

class _DashboardViewState extends State<DashboardView> {
  int _tab = 0;

  void _loadOrders() {
    final user = context.read<AuthController>().user;
    if (user != null) {
      context.read<OrderController>().loadOrders(user.id);
    }
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<DishController>().loadDishes();
      _loadOrders();
    });
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      const _HomeTab(),
      const _ComingSoon(
          icon: Icons.restaurant_menu, title: 'Full menu coming next'),
      const OrdersTab(),
      const _ProfileTab(),
    ];

    return Scaffold(
      body: SafeArea(child: IndexedStack(index: _tab, children: pages)),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        backgroundColor: Colors.white,
        indicatorColor: AppColors.orange.withValues(alpha: 0.15),
        onDestinationSelected: (i) {
          setState(() => _tab = i);
          if (i == 2) _loadOrders();
        },
        destinations: const [
          NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home, color: AppColors.orange),
              label: 'Home'),
          NavigationDestination(
              icon: Icon(Icons.restaurant_menu_outlined),
              selectedIcon:
                  Icon(Icons.restaurant_menu, color: AppColors.orange),
              label: 'Menu'),
          NavigationDestination(
              icon: Icon(Icons.receipt_long_outlined),
              selectedIcon: Icon(Icons.receipt_long, color: AppColors.orange),
              label: 'Orders'),
          NavigationDestination(
              icon: Icon(Icons.person_outline),
              selectedIcon: Icon(Icons.person, color: AppColors.orange),
              label: 'Profile'),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------- Home tab

class _HomeTab extends StatelessWidget {
  const _HomeTab();

  String _greeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    return 'Good evening';
  }

  void _openDetails(BuildContext context, DishModel dish) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => DishDetailsView(dish: dish)),
    );
  }

  void _addToCart(BuildContext context, DishModel dish) {
    context.read<CartController>().add(dish);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        content: Text('${dish.name} added to cart'),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ));
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthController>();
    final dishes = context.watch<DishController>();
    final cart = context.watch<CartController>();
    final firstName = (auth.user?.name ?? '').split(' ').first;

    return RefreshIndicator(
      color: AppColors.orange,
      onRefresh: () => context.read<DishController>().loadDishes(),
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          // Greeting
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${_greeting()}, $firstName',
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: AppColors.charcoal,
                          ),
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'What are we serving at your next event?',
                          style: TextStyle(color: AppColors.grey),
                        ),
                      ],
                    ),
                  ),
                  Badge(
                    isLabelVisible: cart.count > 0,
                    label: Text('${cart.count}'),
                    backgroundColor: AppColors.orange,
                    child: IconButton(
                      icon: const Icon(Icons.shopping_bag_outlined),
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const CartView()),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  CircleAvatar(
                    backgroundColor: AppColors.orange,
                    child: Text(
                      firstName.isEmpty ? '?' : firstName[0].toUpperCase(),
                      style: const TextStyle(
                          color: Colors.white, fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Search
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
              child: TextField(
                onChanged: (v) => context.read<DishController>().search(v),
                decoration: const InputDecoration(
                  hintText: 'Search dishes and packages',
                  prefixIcon: Icon(Icons.search),
                ),
              ),
            ),
          ),

          // Category chips
          SliverToBoxAdapter(
            child: SizedBox(
              height: 62,
              child: ListView.separated(
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                scrollDirection: Axis.horizontal,
                itemCount: dishes.categories.length,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (_, i) {
                  final category = dishes.categories[i];
                  final selected = category == dishes.selectedCategory;
                  return ChoiceChip(
                    label: Text(category),
                    selected: selected,
                    showCheckmark: false,
                    selectedColor: AppColors.orange,
                    backgroundColor: Colors.white,
                    side: BorderSide.none,
                    labelStyle: TextStyle(
                      color: selected ? Colors.white : AppColors.charcoal,
                      fontWeight: FontWeight.w600,
                    ),
                    onSelected: (_) => context
                        .read<DishController>()
                        .selectCategory(category),
                  );
                },
              ),
            ),
          ),

          // Loading / error states
          if (dishes.isLoading && dishes.filtered.isEmpty)
            const SliverFillRemaining(
              hasScrollBody: false,
              child: Center(
                  child: CircularProgressIndicator(color: AppColors.orange)),
            )
          else if (dishes.error != null && dishes.filtered.isEmpty)
            SliverFillRemaining(
              hasScrollBody: false,
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(32),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.wifi_off,
                          size: 48, color: AppColors.grey),
                      const SizedBox(height: 12),
                      Text(dishes.error!, textAlign: TextAlign.center),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                            minimumSize: const Size(140, 46)),
                        onPressed: () =>
                            context.read<DishController>().loadDishes(),
                        child: const Text('Try again'),
                      ),
                    ],
                  ),
                ),
              ),
            )
          else ...[
            // Featured carousel (hidden while searching or filtering)
            if (!dishes.isFiltering && dishes.featured.isNotEmpty) ...[
              const SliverToBoxAdapter(
                  child: _SectionTitle('Featured for your event')),
              SliverToBoxAdapter(
                child: SizedBox(
                  height: 190,
                  child: ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    scrollDirection: Axis.horizontal,
                    itemCount: dishes.featured.length,
                    itemBuilder: (_, i) => FeaturedCard(
                      dish: dishes.featured[i],
                      onTap: () => _openDetails(context, dishes.featured[i]),
                    ),
                  ),
                ),
              ),
            ],

            // Grid
            SliverToBoxAdapter(
              child: _SectionTitle(
                dishes.isFiltering ? 'Results' : 'All dishes',
              ),
            ),
            if (dishes.filtered.isEmpty)
              const SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.all(40),
                  child: Center(
                    child: Text('No dishes match your search.',
                        style: TextStyle(color: AppColors.grey)),
                  ),
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                sliver: SliverGrid(
                  gridDelegate:
                      const SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: 240,
                    mainAxisSpacing: 14,
                    crossAxisSpacing: 14,
                    childAspectRatio: 0.82,
                  ),
                  delegate: SliverChildBuilderDelegate(
                    (_, i) {
                      final dish = dishes.filtered[i];
                      return DishCard(
                        dish: dish,
                        onTap: () => _openDetails(context, dish),
                        onAdd: () => _addToCart(context, dish),
                      );
                    },
                    childCount: dishes.filtered.length,
                  ),
                ),
              ),
          ],
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String text;
  const _SectionTitle(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: AppColors.charcoal,
        ),
      ),
    );
  }
}

// ------------------------------------------------------------ Other tabs

class _ComingSoon extends StatelessWidget {
  final IconData icon;
  final String title;
  const _ComingSoon({required this.icon, required this.title});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 56, color: AppColors.orange),
          const SizedBox(height: 12),
          Text(title, style: const TextStyle(color: AppColors.grey)),
        ],
      ),
    );
  }
}

class _ProfileTab extends StatelessWidget {
  const _ProfileTab();

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthController>();
    final user = auth.user;

    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          const SizedBox(height: 16),
          CircleAvatar(
            radius: 44,
            backgroundColor: AppColors.orange,
            child: Text(
              (user?.name.isNotEmpty ?? false)
                  ? user!.name[0].toUpperCase()
                  : '?',
              style: const TextStyle(
                  fontSize: 36,
                  color: Colors.white,
                  fontWeight: FontWeight.bold),
            ),
          ),
          const SizedBox(height: 16),
          Text(user?.name ?? '',
              style:
                  const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          Text(user?.email ?? '',
              style: const TextStyle(color: AppColors.grey)),
          const SizedBox(height: 4),
          Text(user?.phone ?? '',
              style: const TextStyle(color: AppColors.grey)),
          const Spacer(),
          ElevatedButton.icon(
            icon: const Icon(Icons.logout),
            label: const Text('Log Out'),
            onPressed: () async {
              await auth.logout();
              if (context.mounted) {
                Navigator.pushReplacementNamed(context, AppRoutes.login);
              }
            },
          ),
        ],
      ),
    );
  }
}