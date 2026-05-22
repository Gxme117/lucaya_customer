import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucaya_customer/core/constants/app_colors.dart';
import 'package:lucaya_customer/features/cart/providers/cart_provider.dart';
import 'package:lucaya_customer/features/restaurants/models/menu_item_model.dart';
import 'package:lucaya_customer/features/restaurants/models/restaurant_model.dart';
import 'package:lucaya_customer/features/restaurants/providers/restaurant_provider.dart';
import 'package:lucaya_customer/shared/widgets/app_error_widget.dart';
import 'package:lucaya_customer/shared/widgets/loading_widget.dart';

class RestaurantDetailScreen extends ConsumerWidget {
  final int restaurantId;
  const RestaurantDetailScreen({super.key, required this.restaurantId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(restaurantDetailProvider(restaurantId));

    return async.when(
      loading: () => const Scaffold(body: LoadingWidget()),
      error:   (e, _) => Scaffold(
        body: AppErrorWidget(
          message: e.toString(),
          onRetry: () => ref.invalidate(restaurantDetailProvider(restaurantId)),
        ),
      ),
      data: (restaurant) => _DetailBody(restaurant: restaurant),
    );
  }
}

class _DetailBody extends StatelessWidget {
  final RestaurantModel restaurant;
  const _DetailBody({required this.restaurant});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          _AppBar(restaurant: restaurant),
          SliverToBoxAdapter(child: _InfoSection(restaurant: restaurant)),
          if (restaurant.menuCategories.isNotEmpty) ...[
            for (final cat in restaurant.menuCategories) ...[
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
                  child: Text(cat.name,
                      style: const TextStyle(
                          fontSize: 16, fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary)),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (_, i) => _MenuItemTile(item: cat.items[i]),
                    childCount: cat.items.length,
                  ),
                ),
              ),
            ],
          ],
          const SliverToBoxAdapter(child: SizedBox(height: 100)),
        ],
      ),
      bottomNavigationBar: _CartBar(),
    );
  }
}

class _AppBar extends StatelessWidget {
  final RestaurantModel restaurant;
  const _AppBar({required this.restaurant});

  @override
  Widget build(BuildContext context) {
    return SliverAppBar(
      expandedHeight: 220,
      pinned:         true,
      backgroundColor: AppColors.surface,
      leading: GestureDetector(
        onTap: () => Navigator.pop(context),
        child: Container(
          margin:      const EdgeInsets.all(8),
          decoration:  BoxDecoration(
              color: Colors.white, borderRadius: BorderRadius.circular(10)),
          child: const Icon(Icons.arrow_back_ios_new_rounded,
              size: 18, color: AppColors.textPrimary),
        ),
      ),
      flexibleSpace: FlexibleSpaceBar(
        background: restaurant.bannerUrl != null
            ? CachedNetworkImage(
                imageUrl: restaurant.bannerUrl!,
                fit:      BoxFit.cover)
            : Container(color: AppColors.primary.withOpacity(0.15),
                child: const Icon(Icons.restaurant, size: 60, color: AppColors.primary)),
      ),
    );
  }
}

class _InfoSection extends StatelessWidget {
  final RestaurantModel restaurant;
  const _InfoSection({required this.restaurant});

  @override
  Widget build(BuildContext context) {
    return Container(
      color:   AppColors.surface,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(restaurant.name,
                    style: const TextStyle(
                        fontSize: 20, fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary)),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color:        restaurant.isOpen
                      ? AppColors.success.withOpacity(0.1)
                      : AppColors.error.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  restaurant.isOpen ? 'Open' : 'Closed',
                  style: TextStyle(
                    color:      restaurant.isOpen ? AppColors.success : AppColors.error,
                    fontSize:   12, fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          if (restaurant.description != null)
            Text(restaurant.description!,
                style: const TextStyle(
                    color: AppColors.textSecondary, fontSize: 13, height: 1.5)),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8, runSpacing: 8,
            children: [
              _InfoChip(Icons.star_rounded, AppColors.warning,
                  '${restaurant.rating.toStringAsFixed(1)} (${restaurant.totalReviews})'),
              _InfoChip(Icons.access_time_rounded, AppColors.info,
                  restaurant.deliveryTimeText),
              _InfoChip(Icons.delivery_dining_rounded, AppColors.success,
                  restaurant.deliveryFeeText),
              if (restaurant.minOrder > 0)
                _InfoChip(Icons.shopping_bag_outlined, AppColors.primary,
                    'Min \$${restaurant.minOrder.toStringAsFixed(2)}'),
            ],
          ),
        ],
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  final IconData icon;
  final Color    color;
  final String   label;
  const _InfoChip(this.icon, this.color, this.label);

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
    decoration: BoxDecoration(
      color:        color.withOpacity(0.08),
      borderRadius: BorderRadius.circular(20),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 13, color: color),
        const SizedBox(width: 4),
        Text(label, style: TextStyle(fontSize: 12, color: color, fontWeight: FontWeight.w600)),
      ],
    ),
  );
}

class _MenuItemTile extends StatelessWidget {
  final MenuItemModel item;
  const _MenuItemTile({required this.item});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color:        AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border:       Border.all(color: AppColors.divider),
      ),
      child: Row(
        children: [
          // Details
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      if (item.isVegetarian)
                        const Text('🌱 ', style: TextStyle(fontSize: 12)),
                      if (item.isSpicy)
                        const Text('🌶️ ', style: TextStyle(fontSize: 12)),
                      Expanded(
                        child: Text(item.name,
                            style: const TextStyle(
                                fontSize: 14, fontWeight: FontWeight.w700,
                                color: AppColors.textPrimary)),
                      ),
                    ],
                  ),
                  if (item.description != null) ...[
                    const SizedBox(height: 4),
                    Text(item.description!,
                        maxLines: 2, overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            fontSize: 12, color: AppColors.textSecondary, height: 1.4)),
                  ],
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Text(item.priceText,
                          style: const TextStyle(
                              fontSize: 15, fontWeight: FontWeight.w700,
                              color: AppColors.primary)),
                      if (item.hasDiscount) ...[
                        const SizedBox(width: 6),
                        Text(item.originalPriceText,
                            style: const TextStyle(
                                fontSize: 12, color: AppColors.textHint,
                                decoration: TextDecoration.lineThrough)),
                      ],
                      if (item.calories != null) ...[
                        const Spacer(),
                        Text('${item.calories} cal',
                            style: const TextStyle(
                                fontSize: 11, color: AppColors.textHint)),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ),

          // Image + Add button
          Stack(
            children: [
              ClipRRect(
                borderRadius: const BorderRadius.horizontal(right: Radius.circular(14)),
                child: item.imageUrl != null
                    ? CachedNetworkImage(
                        imageUrl: item.imageUrl!,
                        width: 100, height: 100, fit: BoxFit.cover)
                    : Container(
                        width: 100, height: 100,
                        color: AppColors.primary.withOpacity(0.06),
                        child: const Icon(Icons.fastfood_rounded,
                            color: AppColors.primary, size: 32)),
              ),
              Positioned(
                bottom: 8, right: 8,
                child: _AddButton(item: item),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ── Add-to-cart button that also shows item quantity ───────────────────────────

class _AddButton extends ConsumerStatefulWidget {
  final MenuItemModel item;
  const _AddButton({required this.item});

  @override
  ConsumerState<_AddButton> createState() => _AddButtonState();
}

class _AddButtonState extends ConsumerState<_AddButton> {
  void _onTap(RestaurantDetailScreen screen, WidgetRef ref) {
    // We need the restaurant context — get it from the nearest ancestor
  }

  @override
  Widget build(BuildContext context) {
    final cart     = ref.watch(cartProvider);
    final existing = cart.items.where((i) => i.menuItemId == widget.item.id).firstOrNull;

    if (existing != null) {
      return Container(
        height: 30,
        decoration: BoxDecoration(
          color: AppColors.primary, borderRadius: BorderRadius.circular(20)),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            GestureDetector(
              onTap: () => ref.read(cartProvider.notifier).decrement(widget.item.id),
              child: const Padding(
                padding: EdgeInsets.symmetric(horizontal: 8),
                child: Icon(Icons.remove, size: 14, color: Colors.white),
              ),
            ),
            Text('${existing.quantity}',
                style: const TextStyle(color: Colors.white, fontSize: 13,
                    fontWeight: FontWeight.w800)),
            GestureDetector(
              onTap: () => ref.read(cartProvider.notifier).increment(widget.item.id),
              child: const Padding(
                padding: EdgeInsets.symmetric(horizontal: 8),
                child: Icon(Icons.add, size: 14, color: Colors.white),
              ),
            ),
          ],
        ),
      );
    }

    return GestureDetector(
      onTap: () {
        final restaurant = (context
            .findAncestorWidgetOfExactType<_DetailBody>())?.restaurant;
        if (restaurant == null) return;
        final added = ref.read(cartProvider.notifier)
            .add(widget.item, restaurant.id, restaurant.name);
        if (!added) {
          showDialog(
            context: context,
            builder: (_) => AlertDialog(
              title: const Text('Start new cart?'),
              content: Text(
                'Your cart has items from ${ref.read(cartProvider).restaurantName}. '
                'Clear it and add items from this restaurant?'),
              actions: [
                TextButton(onPressed: () => Navigator.pop(context),
                    child: const Text('Cancel')),
                TextButton(
                  onPressed: () {
                    Navigator.pop(context);
                    ref.read(cartProvider.notifier).clear();
                    ref.read(cartProvider.notifier)
                        .add(widget.item, restaurant.id, restaurant.name);
                  },
                  child: const Text('Clear & add',
                      style: TextStyle(color: AppColors.error)),
                ),
              ],
            ),
          );
        }
      },
      child: Container(
        width: 30, height: 30,
        decoration: const BoxDecoration(
            color: AppColors.primary, shape: BoxShape.circle),
        child: const Icon(Icons.add, color: Colors.white, size: 18),
      ),
    );
  }
}

// ── Cart bar ───────────────────────────────────────────────────────────────────

class _CartBar extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cart = ref.watch(cartProvider);
    if (cart.isEmpty) return const SizedBox.shrink();

    const deliveryFee = 3.50;
    const taxRate     = 0.075;
    final total       = cart.subtotal + deliveryFee + cart.subtotal * taxRate;

    return SafeArea(
      top: false,
      child: GestureDetector(
        onTap: () => context.push('/cart'),
        child: Container(
          margin:  const EdgeInsets.all(16),
          height:  56,
          decoration: BoxDecoration(
            color:        AppColors.primary,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: AppColors.primary.withOpacity(0.35),
                blurRadius: 12, offset: const Offset(0, 4)),
            ],
          ),
          child: Row(
            children: [
              Container(
                margin: const EdgeInsets.all(8),
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.25),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text('${cart.count}',
                    style: const TextStyle(
                        color: Colors.white, fontSize: 13,
                        fontWeight: FontWeight.w800)),
              ),
              const Expanded(
                child: Text('View cart',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                        color: Colors.white, fontSize: 15,
                        fontWeight: FontWeight.w700)),
              ),
              Padding(
                padding: const EdgeInsets.only(right: 16),
                child: Text('\$${total.toStringAsFixed(2)}',
                    style: const TextStyle(
                        color: Colors.white, fontSize: 15,
                        fontWeight: FontWeight.w800)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
