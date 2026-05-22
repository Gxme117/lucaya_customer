import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';
import 'package:lucaya_customer/core/constants/app_colors.dart';
import 'package:lucaya_customer/features/restaurants/models/restaurant_model.dart';

class RestaurantCard extends StatelessWidget {
  final RestaurantModel restaurant;
  final VoidCallback    onTap;

  const RestaurantCard({
    super.key,
    required this.restaurant,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color:        AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border:       Border.all(color: AppColors.divider),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _Banner(url: restaurant.bannerUrl, isOpen: restaurant.isOpen),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _Header(restaurant: restaurant),
                  const SizedBox(height: 8),
                  _InfoRow(restaurant: restaurant),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Banner extends StatelessWidget {
  final String? url;
  final bool    isOpen;

  const _Banner({this.url, required this.isOpen});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        ClipRRect(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
          child: url != null
              ? CachedNetworkImage(
                  imageUrl:    url!,
                  height:      150,
                  width:       double.infinity,
                  fit:         BoxFit.cover,
                  placeholder: (_, __) => Shimmer.fromColors(
                    baseColor:     Colors.grey.shade300,
                    highlightColor: Colors.grey.shade100,
                    child: Container(height: 150, color: Colors.white),
                  ),
                  errorWidget: (_, __, ___) => _PlaceholderBanner(),
                )
              : _PlaceholderBanner(),
        ),
        Positioned(
          top: 10,
          right: 10,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color:        isOpen ? AppColors.success : AppColors.error,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              isOpen ? 'Open' : 'Closed',
              style: const TextStyle(
                color:      Colors.white,
                fontSize:   11,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _PlaceholderBanner extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Container(
    height: 150,
    color:  AppColors.divider,
    child:  const Center(
      child: Icon(Icons.restaurant, color: AppColors.textHint, size: 40),
    ),
  );
}

class _Header extends StatelessWidget {
  final RestaurantModel restaurant;
  const _Header({required this.restaurant});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        // Logo
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: restaurant.logoUrl != null
              ? CachedNetworkImage(
                  imageUrl: restaurant.logoUrl!,
                  width: 42, height: 42,
                  fit: BoxFit.cover,
                  errorWidget: (_, __, ___) => _LogoFallback(restaurant.name),
                )
              : _LogoFallback(restaurant.name),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                restaurant.name,
                style: const TextStyle(
                  fontSize: 15, fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 2),
              Text(
                _formatCategory(restaurant.category),
                style: const TextStyle(
                  fontSize: 12, color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
        // Rating
        Row(
          children: [
            const Icon(Icons.star_rounded, size: 16, color: AppColors.warning),
            const SizedBox(width: 2),
            Text(
              restaurant.rating.toStringAsFixed(1),
              style: const TextStyle(
                fontSize: 13, fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
          ],
        ),
      ],
    );
  }

  String _formatCategory(String cat) =>
      cat.replaceAll('_', ' ').split(' ')
          .map((w) => w.isEmpty ? w : '${w[0].toUpperCase()}${w.substring(1)}')
          .join(' ');
}

class _LogoFallback extends StatelessWidget {
  final String name;
  const _LogoFallback(this.name);

  @override
  Widget build(BuildContext context) => Container(
    width: 42, height: 42,
    color: AppColors.primary.withOpacity(0.1),
    child: Center(
      child: Text(
        name.isNotEmpty ? name[0].toUpperCase() : '?',
        style: const TextStyle(
          fontSize: 18, fontWeight: FontWeight.w700,
          color: AppColors.primary,
        ),
      ),
    ),
  );
}

class _InfoRow extends StatelessWidget {
  final RestaurantModel restaurant;
  const _InfoRow({required this.restaurant});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _Chip(
          icon:  Icons.access_time_rounded,
          label: restaurant.deliveryTimeText,
        ),
        const SizedBox(width: 8),
        _Chip(
          icon:  Icons.delivery_dining_rounded,
          label: restaurant.deliveryFeeText,
        ),
        if (restaurant.minOrder > 0) ...[
          const SizedBox(width: 8),
          _Chip(
            icon:  Icons.shopping_bag_outlined,
            label: 'Min \$${restaurant.minOrder.toStringAsFixed(0)}',
          ),
        ],
      ],
    );
  }
}

class _Chip extends StatelessWidget {
  final IconData icon;
  final String   label;
  const _Chip({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
    decoration: BoxDecoration(
      color:        AppColors.background,
      borderRadius: BorderRadius.circular(20),
      border:       Border.all(color: AppColors.divider),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 12, color: AppColors.textSecondary),
        const SizedBox(width: 4),
        Text(
          label,
          style: const TextStyle(
            fontSize: 11, color: AppColors.textSecondary,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    ),
  );
}
