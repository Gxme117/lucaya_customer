import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_stripe/flutter_stripe.dart';
import 'package:geolocator/geolocator.dart';
import 'package:go_router/go_router.dart';
import 'package:lucaya_customer/core/constants/api_constants.dart';
import 'package:lucaya_customer/core/constants/app_colors.dart';
import 'package:lucaya_customer/core/network/api_client.dart';
import 'package:lucaya_customer/features/cart/providers/cart_provider.dart';
import 'package:lucaya_customer/features/orders/models/order_model.dart';
import 'package:lucaya_customer/features/orders/services/order_service.dart';
import 'package:lucaya_customer/features/payments/services/payment_service.dart';

enum _PayMethod { cod, card }

class CheckoutScreen extends ConsumerStatefulWidget {
  const CheckoutScreen({super.key});

  @override
  ConsumerState<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends ConsumerState<CheckoutScreen> {
  final _addressCtrl    = TextEditingController();
  final _notesCtrl      = TextEditingController();
  final _promoCtrl      = TextEditingController();

  _PayMethod  _method        = _PayMethod.cod;
  bool        _placing       = false;
  bool        _locating      = false;
  bool        _promoLoading  = false;
  String?     _promoCode;
  double?     _promoDiscount;
  String?     _promoLabel;
  double?     _deliveryLat;
  double?     _deliveryLng;
  OrderModel? _placedOrder;

  static const _deliveryFee = 3.50;
  static const _taxRate     = 0.075;

  double get _subtotal => ref.read(cartProvider).subtotal;
  double get _tax      => _subtotal * _taxRate;
  double get _discount => _promoDiscount ?? 0;
  double get _total    => _subtotal + _deliveryFee + _tax - _discount;

  @override
  void dispose() {
    _addressCtrl.dispose();
    _notesCtrl.dispose();
    _promoCtrl.dispose();
    super.dispose();
  }

  Future<void> _useLocation() async {
    setState(() => _locating = true);
    try {
      final perm = await Geolocator.checkPermission();
      LocationPermission granted = perm;
      if (perm == LocationPermission.denied) {
        granted = await Geolocator.requestPermission();
      }
      if (granted == LocationPermission.denied ||
          granted == LocationPermission.deniedForever) {
        _showError('Location permission denied');
        return;
      }
      final pos = await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.high);
      setState(() {
        _deliveryLat = pos.latitude;
        _deliveryLng = pos.longitude;
        _addressCtrl.text =
            '${pos.latitude.toStringAsFixed(5)}, ${pos.longitude.toStringAsFixed(5)}';
      });
    } catch (e) {
      _showError('Could not get location');
    } finally {
      setState(() => _locating = false);
    }
  }

  Future<void> _applyPromo() async {
    final code = _promoCtrl.text.trim().toUpperCase();
    if (code.isEmpty) return;
    setState(() => _promoLoading = true);
    try {
      final res = await ref.read(apiClientProvider)
          .post('/promotions/validate', data: {'code': code, 'subtotal': _subtotal});
      final data = res.data as Map<String, dynamic>;
      setState(() {
        _promoCode     = code;
        _promoDiscount = (data['discount_amount'] as num).toDouble();
        _promoLabel    = data['description'] as String? ??
            (data['discount_type'] == 'percentage'
                ? '${data['discount_value']}% off'
                : '\$${data['discount_value']} off');
      });
    } catch (_) {
      _showError('Invalid promo code');
    } finally {
      setState(() => _promoLoading = false);
    }
  }

  Future<void> _placeOrder() async {
    if (_addressCtrl.text.trim().isEmpty) {
      _showError('Please enter a delivery address');
      return;
    }
    final cart = ref.read(cartProvider);
    if (cart.restaurantId == null) return;

    setState(() => _placing = true);
    try {
      final order = await ref.read(orderServiceProvider).createOrder(
        restaurantId:    cart.restaurantId!,
        deliveryAddress: _addressCtrl.text.trim(),
        items:           cart.items,
        deliveryLatitude:  _deliveryLat,
        deliveryLongitude: _deliveryLng,
        notes:     _notesCtrl.text.isNotEmpty ? _notesCtrl.text : null,
        promoCode: _promoCode,
      );

      if (_method == _PayMethod.cod) {
        await ref.read(paymentServiceProvider).createCOD(order.id);
        await ref.read(cartProvider.notifier).clear();
        setState(() => _placedOrder = order);
      } else {
        // Stripe card payment
        final clientSecret =
            await ref.read(paymentServiceProvider).createIntent(order.id);
        Stripe.publishableKey = ApiConstants.stripeKey;
        await Stripe.instance.initPaymentSheet(
          paymentSheetParameters: SetupPaymentSheetParameters(
            paymentIntentClientSecret: clientSecret,
            merchantDisplayName:       'LUCAYA',
          ),
        );
        await Stripe.instance.presentPaymentSheet();
        await ref.read(cartProvider.notifier).clear();
        setState(() => _placedOrder = order);
      }
    } catch (e) {
      if (e is StripeException) {
        _showError(e.error.localizedMessage ?? 'Payment cancelled');
      } else {
        _showError(e.toString().replaceAll('Exception: ', ''));
      }
    } finally {
      setState(() => _placing = false);
    }
  }

  void _showError(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: AppColors.error,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  // ── Success screen ──────────────────────────────────────────────────────────

  Widget _buildSuccess() {
    final order = _placedOrder!;
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 100, height: 100,
                  decoration: BoxDecoration(
                    color: AppColors.success.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.check_circle_rounded,
                      size: 56, color: AppColors.success),
                ),
                const SizedBox(height: 24),
                const Text('Order placed!',
                    style: TextStyle(fontSize: 26, fontWeight: FontWeight.w900,
                        color: AppColors.textPrimary)),
                const SizedBox(height: 8),
                Text('Order ${order.orderNumber}',
                    style: const TextStyle(
                        fontSize: 15, color: AppColors.textSecondary)),
                const SizedBox(height: 4),
                Text(
                  _method == _PayMethod.cod
                      ? 'Have your cash ready when the rider arrives.'
                      : 'Your payment was confirmed.',
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: AppColors.textSecondary),
                ),
                const SizedBox(height: 40),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => context.push('/track/${order.id}'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14)),
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    child: const Text('Track my order',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: () => context.go('/orders'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.textPrimary,
                      side: const BorderSide(color: AppColors.divider),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14)),
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    child: const Text('View all orders',
                        style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ── Main build ─────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    if (_placedOrder != null) return _buildSuccess();

    final cart = ref.watch(cartProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        title: const Text('Checkout',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800,
                color: AppColors.textPrimary)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded,
              size: 18, color: AppColors.textPrimary),
          onPressed: () => context.pop(),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Delivery address
          _Section(
            icon: Icons.location_on_rounded,
            title: 'Delivery address',
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _addressCtrl,
                        decoration: _inputDecoration('Street address, building…'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    GestureDetector(
                      onTap: _locating ? null : _useLocation,
                      child: Container(
                        width: 44, height: 44,
                        decoration: BoxDecoration(
                          color: AppColors.primary.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                              color: AppColors.primary.withOpacity(0.3)),
                        ),
                        child: _locating
                            ? const Padding(
                                padding: EdgeInsets.all(10),
                                child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: AppColors.primary))
                            : const Icon(Icons.my_location_rounded,
                                size: 20, color: AppColors.primary),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _notesCtrl,
                  decoration:
                      _inputDecoration('Delivery instructions (optional)'),
                ),
              ],
            ),
          ),

          const SizedBox(height: 12),

          // Payment method
          _Section(
            icon: Icons.payment_rounded,
            title: 'Payment method',
            child: Column(
              children: [
                _PayOption(
                  selected: _method == _PayMethod.cod,
                  onTap: () => setState(() => _method = _PayMethod.cod),
                  icon: Icons.money_rounded,
                  iconColor: AppColors.success,
                  title: 'Cash on delivery',
                  subtitle: 'Pay in cash when your order arrives',
                ),
                const SizedBox(height: 8),
                _PayOption(
                  selected: _method == _PayMethod.card,
                  onTap: () => setState(() => _method = _PayMethod.card),
                  icon: Icons.credit_card_rounded,
                  iconColor: AppColors.info,
                  title: 'Credit / Debit card',
                  subtitle: 'Secure payment via Stripe',
                ),
              ],
            ),
          ),

          const SizedBox(height: 12),

          // Order summary
          _Section(
            icon: Icons.receipt_long_rounded,
            title: 'Order summary',
            child: Column(
              children: [
                // Items
                ...cart.items.map((item) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(item.name,
                            style: const TextStyle(
                                fontSize: 13, color: AppColors.textPrimary,
                                fontWeight: FontWeight.w600)),
                      ),
                      Text('${item.quantity}×',
                          style: const TextStyle(
                              fontSize: 13, color: AppColors.textSecondary)),
                      const SizedBox(width: 8),
                      Text('\$${item.subtotal.toStringAsFixed(2)}',
                          style: const TextStyle(
                              fontSize: 13, fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary)),
                    ],
                  ),
                )),

                const Divider(height: 20),

                // Promo
                if (_promoCode != null)
                  _PromoApplied(
                    code:    _promoCode!,
                    label:   _promoLabel ?? '',
                    discount: _promoDiscount ?? 0,
                    onRemove: () => setState(() {
                      _promoCode     = null;
                      _promoDiscount = null;
                      _promoLabel    = null;
                      _promoCtrl.clear();
                    }),
                  )
                else
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _promoCtrl,
                          textCapitalization: TextCapitalization.characters,
                          decoration: _inputDecoration('Promo code'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      SizedBox(
                        height: 44,
                        child: ElevatedButton(
                          onPressed: _promoLoading ? null : _applyPromo,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12)),
                          ),
                          child: _promoLoading
                              ? const SizedBox(
                                  width: 16, height: 16,
                                  child: CircularProgressIndicator(
                                      strokeWidth: 2, color: Colors.white))
                              : const Text('Apply',
                                  style: TextStyle(fontWeight: FontWeight.w700)),
                        ),
                      ),
                    ],
                  ),

                const SizedBox(height: 12),

                // Totals
                _TotalRow('Subtotal (${cart.count} items)',
                    '\$${_subtotal.toStringAsFixed(2)}'),
                const SizedBox(height: 6),
                _TotalRow('Delivery fee',
                    '\$${_deliveryFee.toStringAsFixed(2)}'),
                const SizedBox(height: 6),
                _TotalRow('Tax (7.5%)', '\$${_tax.toStringAsFixed(2)}'),
                if (_discount > 0) ...[
                  const SizedBox(height: 6),
                  _TotalRow('Discount ($_promoCode)',
                      '-\$${_discount.toStringAsFixed(2)}',
                      color: AppColors.success),
                ],
                const Divider(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Total',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800,
                            color: AppColors.textPrimary)),
                    Text('\$${_total.toStringAsFixed(2)}',
                        style: const TextStyle(fontSize: 18,
                            fontWeight: FontWeight.w900, color: AppColors.primary)),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          // Place order button
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _placing ? null : _placeOrder,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14)),
                padding: const EdgeInsets.symmetric(vertical: 18),
              ),
              child: _placing
                  ? const SizedBox(
                      width: 20, height: 20,
                      child: CircularProgressIndicator(
                          strokeWidth: 2, color: Colors.white))
                  : Text(
                      _method == _PayMethod.card
                          ? 'Pay \$${_total.toStringAsFixed(2)}'
                          : 'Place order',
                      style: const TextStyle(
                          fontSize: 17, fontWeight: FontWeight.w700)),
            ),
          ),

          const SizedBox(height: 8),
          const Text(
            'By placing your order you agree to our Terms & Privacy Policy',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 11, color: AppColors.textHint),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

// ── Helpers ────────────────────────────────────────────────────────────────────

InputDecoration _inputDecoration(String hint) => InputDecoration(
  hintText: hint,
  hintStyle: const TextStyle(fontSize: 13, color: AppColors.textHint),
  filled: true,
  fillColor: AppColors.background,
  border: OutlineInputBorder(
    borderRadius: BorderRadius.circular(12),
    borderSide: const BorderSide(color: AppColors.divider),
  ),
  enabledBorder: OutlineInputBorder(
    borderRadius: BorderRadius.circular(12),
    borderSide: const BorderSide(color: AppColors.divider),
  ),
  focusedBorder: OutlineInputBorder(
    borderRadius: BorderRadius.circular(12),
    borderSide: const BorderSide(color: AppColors.primary),
  ),
  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
);

class _Section extends StatelessWidget {
  final IconData icon;
  final String   title;
  final Widget   child;
  const _Section({required this.icon, required this.title, required this.child});

  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: AppColors.divider),
    ),
    padding: const EdgeInsets.all(16),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 16, color: AppColors.primary),
            const SizedBox(width: 8),
            Text(title,
                style: const TextStyle(
                    fontSize: 14, fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary)),
          ],
        ),
        const SizedBox(height: 14),
        child,
      ],
    ),
  );
}

class _PayOption extends StatelessWidget {
  final bool     selected;
  final VoidCallback onTap;
  final IconData icon;
  final Color    iconColor;
  final String   title;
  final String   subtitle;
  const _PayOption({
    required this.selected, required this.onTap,
    required this.icon, required this.iconColor,
    required this.title, required this.subtitle,
  });

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
            color: selected ? AppColors.primary : AppColors.divider,
            width: selected ? 2 : 1),
        color: selected ? AppColors.primary.withOpacity(0.05) : AppColors.surface,
      ),
      child: Row(
        children: [
          Container(
            width: 40, height: 40,
            decoration: BoxDecoration(
              color: iconColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: iconColor, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: const TextStyle(
                        fontSize: 14, fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary)),
                Text(subtitle,
                    style: const TextStyle(
                        fontSize: 12, color: AppColors.textSecondary)),
              ],
            ),
          ),
          Container(
            width: 20, height: 20,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                  color: selected ? AppColors.primary : AppColors.divider,
                  width: 2),
              color: selected ? AppColors.primary : Colors.transparent,
            ),
            child: selected
                ? const Icon(Icons.check, size: 12, color: Colors.white)
                : null,
          ),
        ],
      ),
    ),
  );
}

class _PromoApplied extends StatelessWidget {
  final String   code;
  final String   label;
  final double   discount;
  final VoidCallback onRemove;
  const _PromoApplied({
    required this.code, required this.label,
    required this.discount, required this.onRemove,
  });

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
    decoration: BoxDecoration(
      color: AppColors.success.withOpacity(0.08),
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: AppColors.success.withOpacity(0.3)),
    ),
    child: Row(
      children: [
        const Icon(Icons.local_offer_rounded, size: 16, color: AppColors.success),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(code,
                  style: const TextStyle(
                      fontSize: 13, fontWeight: FontWeight.w800,
                      color: AppColors.success)),
              Text(label,
                  style: const TextStyle(
                      fontSize: 11, color: AppColors.textSecondary)),
            ],
          ),
        ),
        Text('-\$${discount.toStringAsFixed(2)}',
            style: const TextStyle(
                fontSize: 13, fontWeight: FontWeight.w800,
                color: AppColors.success)),
        const SizedBox(width: 8),
        GestureDetector(
          onTap: onRemove,
          child: const Icon(Icons.close, size: 16, color: AppColors.error),
        ),
      ],
    ),
  );
}

class _TotalRow extends StatelessWidget {
  final String label;
  final String value;
  final Color? color;
  const _TotalRow(this.label, this.value, {this.color});

  @override
  Widget build(BuildContext context) => Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      Text(label,
          style: const TextStyle(fontSize: 13, color: AppColors.textSecondary)),
      Text(value,
          style: TextStyle(
              fontSize: 13, fontWeight: FontWeight.w600,
              color: color ?? AppColors.textPrimary)),
    ],
  );
}
