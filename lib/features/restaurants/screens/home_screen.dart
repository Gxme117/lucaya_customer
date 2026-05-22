import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucaya_customer/core/constants/app_colors.dart';
import 'package:lucaya_customer/core/router/app_router.dart';
import 'package:lucaya_customer/features/auth/providers/auth_provider.dart';
import 'package:lucaya_customer/features/restaurants/models/restaurant_model.dart';
import 'package:lucaya_customer/features/restaurants/providers/restaurant_provider.dart';
import 'package:lucaya_customer/shared/widgets/app_error_widget.dart';
import 'package:lucaya_customer/shared/widgets/loading_widget.dart';
import 'package:lucaya_customer/shared/widgets/restaurant_card.dart';

// ── Category data ──────────────────────────────────────────────────────────────

const _categories = [
  {'id': '',           'label': 'All',         'icon': '🍽️'},
  {'id': 'fast_food',  'label': 'Fast Food',   'icon': '🍔'},
  {'id': 'local',      'label': 'Local',       'icon': '🥘'},
  {'id': 'pizza',      'label': 'Pizza',       'icon': '🍕'},
  {'id': 'seafood',    'label': 'Seafood',     'icon': '🦞'},
  {'id': 'chinese',    'label': 'Chinese',     'icon': '🥡'},
  {'id': 'groceries',  'label': 'Groceries',   'icon': '🛒'},
  {'id': 'bakery',     'label': 'Bakery',      'icon': '🥐'},
  {'id': 'drinks',     'label': 'Drinks',      'icon': '🧃'},
];

// ── Screen ─────────────────────────────────────────────────────────────────────

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final _searchCtrl = TextEditingController();

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void _onSearchChanged(String q) {
    ref.read(restaurantFilterProvider.notifier)
        .update((f) => f.copyWith(search: q));
  }

  void _onCategoryTap(String categoryId) {
    ref.read(restaurantFilterProvider.notifier).update((f) => categoryId.isEmpty
        ? f.copyWith(clearCategory: true)
        : f.copyWith(category: categoryId));
  }

  @override
  Widget build(BuildContext context) {
    final user   = ref.watch(authProvider).user;
    final filter = ref.watch(restaurantFilterProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: RefreshIndicator(
          color:       AppColors.primary,
          onRefresh:   () async => ref.invalidate(restaurantsProvider),
          child: CustomScrollView(
            slivers: [
              // ── Header ──────────────────────────────────────────────────────
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _TopBar(user: user),
                      const SizedBox(height: 20),
                      _Greeting(name: user?.fullName.split(' ').first ?? ''),
                      const SizedBox(height: 20),
                      _SearchBar(
                        controller: _searchCtrl,
                        onChanged:  _onSearchChanged,
                      ),
                      const SizedBox(height: 20),
                      _CategoryRow(
                        selected:  filter.category ?? '',
                        onTap:     _onCategoryTap,
                      ),
                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ),

              // ── Featured banner ──────────────────────────────────────────────
              const SliverToBoxAdapter(child: _FeaturedSection()),

              // ── Section title ────────────────────────────────────────────────
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 24, 16, 12),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        filter.category != null && filter.category!.isNotEmpty
                            ? _categories.firstWhere(
                                (c) => c['id'] == filter.category,
                                orElse: () => {'label': 'Restaurants'},
                              )['label']!
                            : filter.search.isNotEmpty
                                ? 'Search results'
                                : 'Nearby restaurants',
                        style: const TextStyle(
                          fontSize: 17, fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      // Open-now toggle
                      _OpenToggle(
                        isOn:     filter.isOpen == true,
                        onToggle: (v) => ref
                            .read(restaurantFilterProvider.notifier)
                            .update((f) => v
                                ? f.copyWith(isOpen: true)
                                : f.copyWith(clearIsOpen: true)),
                      ),
                    ],
                  ),
                ),
              ),

              // ── Restaurant list ──────────────────────────────────────────────
              _RestaurantList(filter: filter),

              const SliverToBoxAdapter(child: SizedBox(height: 32)),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Sub-widgets ────────────────────────────────────────────────────────────────

class _TopBar extends StatelessWidget {
  final dynamic user;
  const _TopBar({this.user});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Icon(Icons.location_on_rounded, color: AppColors.primary, size: 18),
        const SizedBox(width: 4),
        const Expanded(
          child: Text(
            'Nassau, Bahamas',
            style: TextStyle(
              fontSize: 13, fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
        ),
        // Notifications
        Stack(
          children: [
            Container(
              width: 38, height: 38,
              decoration: BoxDecoration(
                color:        AppColors.surface,
                borderRadius: BorderRadius.circular(10),
                border:       Border.all(color: AppColors.divider),
              ),
              child: const Icon(Icons.notifications_outlined,
                  size: 20, color: AppColors.textPrimary),
            ),
            Positioned(
              top: 6, right: 6,
              child: Container(
                width: 8, height: 8,
                decoration: const BoxDecoration(
                    color: AppColors.primary, shape: BoxShape.circle),
              ),
            ),
          ],
        ),
        const SizedBox(width: 8),
        // Avatar
        Consumer(builder: (_, ref, __) {
          return GestureDetector(
            onTap: () {},
            child: CircleAvatar(
              radius:          18,
              backgroundColor: AppColors.primary.withOpacity(0.1),
              child: user?.avatarUrl != null
                  ? ClipOval(
                      child: CachedNetworkImage(
                          imageUrl: user!.avatarUrl!, fit: BoxFit.cover))
                  : Text(
                      user?.initials ?? '?',
                      style: const TextStyle(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w700,
                          fontSize: 14),
                    ),
            ),
          );
        }),
      ],
    );
  }
}

class _Greeting extends StatelessWidget {
  final String name;
  const _Greeting({required this.name});

  @override
  Widget build(BuildContext context) {
    final hour = DateTime.now().hour;
    final greeting = hour < 12 ? 'Good morning' :
                     hour < 17 ? 'Good afternoon' : 'Good evening';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '$greeting${name.isNotEmpty ? ', $name' : ''} 👋',
          style: const TextStyle(
            fontSize: 22, fontWeight: FontWeight.w800,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 4),
        const Text(
          'What are you craving today?',
          style: TextStyle(color: AppColors.textSecondary, fontSize: 14),
        ),
      ],
    );
  }
}

class _SearchBar extends StatelessWidget {
  final TextEditingController controller;
  final ValueChanged<String>  onChanged;
  const _SearchBar({required this.controller, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      onChanged:  onChanged,
      decoration: InputDecoration(
        hintText:    'Search restaurants or cuisines...',
        prefixIcon:  const Icon(Icons.search_rounded, color: AppColors.textHint),
        suffixIcon:  controller.text.isNotEmpty
            ? IconButton(
                icon:      const Icon(Icons.close_rounded, size: 18),
                onPressed: () {
                  controller.clear();
                  onChanged('');
                },
              )
            : null,
        filled:      true,
        fillColor:   AppColors.surface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide:   const BorderSide(color: AppColors.divider),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide:   const BorderSide(color: AppColors.divider),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide:   const BorderSide(color: AppColors.primary, width: 1.5),
        ),
      ),
    );
  }
}

class _CategoryRow extends StatelessWidget {
  final String   selected;
  final void Function(String) onTap;
  const _CategoryRow({required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 80,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: _categories.length,
        separatorBuilder: (_, __) => const SizedBox(width: 10),
        itemBuilder: (_, i) {
          final cat     = _categories[i];
          final isActive = selected == cat['id'];
          return GestureDetector(
            onTap: () => onTap(cat['id']!),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 66,
              decoration: BoxDecoration(
                color:        isActive ? AppColors.primary : AppColors.surface,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: isActive ? AppColors.primary : AppColors.divider,
                  width: 1.5,
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(cat['icon']!, style: const TextStyle(fontSize: 22)),
                  const SizedBox(height: 4),
                  Text(
                    cat['label']!,
                    style: TextStyle(
                      fontSize:   10,
                      fontWeight: FontWeight.w600,
                      color: isActive ? Colors.white : AppColors.textSecondary,
                    ),
                    textAlign: TextAlign.center,
                    maxLines:  1,
                    overflow:  TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _OpenToggle extends StatelessWidget {
  final bool isOn;
  final ValueChanged<bool> onToggle;
  const _OpenToggle({required this.isOn, required this.onToggle});

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Text('Open now',
          style: TextStyle(
              fontSize: 12,
              color: isOn ? AppColors.primary : AppColors.textSecondary,
              fontWeight: FontWeight.w500)),
      const SizedBox(width: 6),
      Switch.adaptive(
        value:          isOn,
        onChanged:      onToggle,
        activeColor:    AppColors.primary,
        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
    ],
  );
}

class _FeaturedSection extends ConsumerWidget {
  const _FeaturedSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final featured = ref.watch(featuredRestaurantsProvider);

    return featured.when(
      loading: () => const SizedBox.shrink(),
      error:   (_, __) => const SizedBox.shrink(),
      data: (list) {
        if (list.isEmpty) return const SizedBox.shrink();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(16, 0, 16, 12),
              child: Text('Featured',
                  style: TextStyle(
                      fontSize: 17, fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary)),
            ),
            SizedBox(
              height: 200,
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                scrollDirection: Axis.horizontal,
                itemCount: list.length,
                separatorBuilder: (_, __) => const SizedBox(width: 12),
                itemBuilder: (_, i) => _FeaturedCard(restaurant: list[i]),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _FeaturedCard extends StatelessWidget {
  final RestaurantModel restaurant;
  const _FeaturedCard({required this.restaurant});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => context.push('/restaurant/${restaurant.id}'),
      child: Container(
        width: 260,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          border:       Border.all(color: AppColors.divider),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: Stack(
            fit: StackFit.expand,
            children: [
              restaurant.bannerUrl != null
                  ? CachedNetworkImage(
                      imageUrl: restaurant.bannerUrl!,
                      fit:      BoxFit.cover)
                  : Container(color: AppColors.primary.withOpacity(0.15)),

              // Gradient overlay
              Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end:   Alignment.bottomCenter,
                    colors: [
                      Colors.transparent,
                      Colors.black.withOpacity(0.7),
                    ],
                  ),
                ),
              ),

              // Labels
              Positioned(
                left: 12, right: 12, bottom: 12,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(restaurant.name,
                        style: const TextStyle(
                            color: Colors.white, fontSize: 15,
                            fontWeight: FontWeight.w700)),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(Icons.star_rounded,
                            color: AppColors.warning, size: 14),
                        const SizedBox(width: 3),
                        Text(restaurant.rating.toStringAsFixed(1),
                            style: const TextStyle(
                                color: Colors.white, fontSize: 12)),
                        const SizedBox(width: 8),
                        const Icon(Icons.access_time_rounded,
                            color: Colors.white70, size: 13),
                        const SizedBox(width: 3),
                        Text(restaurant.deliveryTimeText,
                            style: const TextStyle(
                                color: Colors.white70, fontSize: 12)),
                      ],
                    ),
                  ],
                ),
              ),

              // Featured badge
              const Positioned(
                top: 10, left: 10,
                child: _Badge(label: '⭐ Featured'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  final String label;
  const _Badge({required this.label});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
    decoration: BoxDecoration(
      color:        AppColors.primary,
      borderRadius: BorderRadius.circular(20),
    ),
    child: Text(label,
        style: const TextStyle(
            color: Colors.white, fontSize: 11, fontWeight: FontWeight.w600)),
  );
}

class _RestaurantList extends ConsumerWidget {
  final RestaurantFilter filter;
  const _RestaurantList({required this.filter});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(restaurantsProvider(filter));

    return async.when(
      loading: () => const SliverToBoxAdapter(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 16),
          child: RestaurantListShimmer(),
        ),
      ),
      error: (e, _) => SliverToBoxAdapter(
        child: AppErrorWidget(
          message: e.toString(),
          onRetry: () => ref.invalidate(restaurantsProvider),
        ),
      ),
      data: (restaurants) {
        if (restaurants.isEmpty) {
          return const SliverToBoxAdapter(child: _EmptyState());
        }
        return SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          sliver: SliverList(
            delegate: SliverChildBuilderDelegate(
              (_, i) {
                if (i.isOdd) return const SizedBox(height: 16);
                final r = restaurants[i ~/ 2];
                return RestaurantCard(
                  restaurant: r,
                  onTap:      () => context.push('/restaurant/${r.id}'),
                );
              },
              childCount: restaurants.length * 2 - 1,
            ),
          ),
        );
      },
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) => const Padding(
    padding: EdgeInsets.symmetric(vertical: 48, horizontal: 32),
    child: Column(
      children: [
        Text('🍽️', style: TextStyle(fontSize: 56)),
        SizedBox(height: 16),
        Text('No restaurants found',
            style: TextStyle(
                fontSize: 16, fontWeight: FontWeight.w700,
                color: AppColors.textPrimary)),
        SizedBox(height: 8),
        Text('Try a different category or search term',
            textAlign: TextAlign.center,
            style: TextStyle(color: AppColors.textSecondary, fontSize: 13)),
      ],
    ),
  );
}
