import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:lucaya_customer/core/constants/api_constants.dart';
import 'package:lucaya_customer/core/constants/app_colors.dart';
import 'package:lucaya_customer/core/storage/secure_storage.dart';
import 'package:lucaya_customer/features/orders/models/order_model.dart';
import 'package:lucaya_customer/features/orders/services/order_service.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

class TrackingScreen extends ConsumerStatefulWidget {
  final int orderId;
  const TrackingScreen({super.key, required this.orderId});

  @override
  ConsumerState<TrackingScreen> createState() => _TrackingScreenState();
}

class _TrackingScreenState extends ConsumerState<TrackingScreen> {
  GoogleMapController? _mapController;
  WebSocketChannel?    _channel;
  StreamSubscription?  _sub;

  OrderModel? _order;
  bool        _loading   = true;
  LatLng?     _riderPos;
  LatLng?     _deliveryPos;

  final Set<Marker>    _markers    = {};
  final Set<Polyline>  _polylines  = {};

  @override
  void initState() {
    super.initState();
    _loadOrder();
    _connectWS();
  }

  Future<void> _loadOrder() async {
    try {
      final order = await ref.read(orderServiceProvider).getOrder(widget.orderId);
      setState(() {
        _order   = order;
        _loading = false;
      });
    } catch (_) {
      setState(() => _loading = false);
    }
  }

  Future<void> _connectWS() async {
    final token = await SecureStorage.getAccessToken();
    if (token == null) return;

    final wsUrl = ApiConstants.wsBaseUrl +
        ApiConstants.wsTrack(widget.orderId, token);

    _channel = WebSocketChannel.connect(Uri.parse(wsUrl));
    _sub     = _channel!.stream.listen(
      (msg) {
        final data = jsonDecode(msg as String) as Map<String, dynamic>;
        _handleWsMessage(data);
      },
      onDone: () => Future.delayed(
          const Duration(seconds: 5), _connectWS), // auto-reconnect
    );
  }

  void _handleWsMessage(Map<String, dynamic> data) {
    final type = data['type'] as String?;

    if (type == 'location_update' || type == 'initial_state') {
      final lat = (data['latitude'] as num?)?.toDouble();
      final lng = (data['longitude'] as num?)?.toDouble();
      if (lat != null && lng != null) {
        final pos = LatLng(lat, lng);
        setState(() {
          _riderPos = pos;
          _markers.removeWhere((m) => m.markerId == const MarkerId('rider'));
          _markers.add(Marker(
            markerId: const MarkerId('rider'),
            position: pos,
            icon: BitmapDescriptor.defaultMarkerWithHue(
                BitmapDescriptor.hueOrange),
            infoWindow: const InfoWindow(title: 'Rider'),
          ));
        });
        _mapController?.animateCamera(CameraUpdate.newLatLng(pos));
      }
    }

    if (type == 'status_update') {
      final status = data['status'] as String?;
      if (status != null && _order != null) {
        setState(() {
          _order = OrderModel(
            id:             _order!.id,
            orderNumber:    _order!.orderNumber,
            status:         status,
            restaurantName: _order!.restaurantName,
            deliveryAddress: _order!.deliveryAddress,
            subtotal:       _order!.subtotal,
            deliveryFee:    _order!.deliveryFee,
            taxAmount:      _order!.taxAmount,
            discountAmount: _order!.discountAmount,
            total:          _order!.total,
            promoCode:      _order!.promoCode,
            items:          _order!.items,
            createdAt:      _order!.createdAt,
            deliveredAt:    _order!.deliveredAt,
          );
        });
      }
    }
  }

  @override
  void dispose() {
    _sub?.cancel();
    _channel?.sink.close();
    _mapController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        title: Text(
          _order != null ? 'Order ${_order!.orderNumber}' : 'Tracking',
          style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800,
              color: AppColors.textPrimary),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded,
              size: 18, color: AppColors.textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
          : Column(
              children: [
                // Status bar
                if (_order != null) _StatusBar(order: _order!),

                // Map
                Expanded(
                  child: GoogleMap(
                    initialCameraPosition: CameraPosition(
                      target: _riderPos ?? const LatLng(21.46, -71.14),
                      zoom: 14,
                    ),
                    markers: _markers,
                    polylines: _polylines,
                    myLocationEnabled: true,
                    myLocationButtonEnabled: false,
                    zoomControlsEnabled: false,
                    onMapCreated: (ctrl) {
                      _mapController = ctrl;
                      if (_riderPos != null) {
                        ctrl.animateCamera(
                            CameraUpdate.newLatLng(_riderPos!));
                      }
                    },
                  ),
                ),

                // Order details
                if (_order != null) _OrderDetails(order: _order!),
              ],
            ),
    );
  }
}

// ── Status progress bar ────────────────────────────────────────────────────────

class _StatusBar extends StatelessWidget {
  final OrderModel order;
  const _StatusBar({required this.order});

  static const _steps = [
    ('confirmed', 'Confirmed'),
    ('preparing', 'Preparing'),
    ('on_the_way', 'On the way'),
    ('delivered', 'Delivered'),
  ];

  int get _currentStep {
    switch (order.status) {
      case 'confirmed':        return 0;
      case 'preparing':        return 1;
      case 'ready_for_pickup':
      case 'picked_up':
      case 'on_the_way':       return 2;
      case 'delivered':        return 3;
      default:                 return -1;
    }
  }

  @override
  Widget build(BuildContext context) {
    final step = _currentStep;
    if (step < 0) return const SizedBox.shrink();

    return Container(
      color: AppColors.surface,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: List.generate(_steps.length * 2 - 1, (i) {
          if (i.isOdd) {
            final filled = (i ~/ 2) < step;
            return Expanded(
              child: Container(
                height: 3,
                color: filled ? AppColors.primary : AppColors.divider,
              ),
            );
          }
          final idx     = i ~/ 2;
          final done    = idx <= step;
          final current = idx == step;
          return Column(
            children: [
              Container(
                width: 28, height: 28,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: done ? AppColors.primary : AppColors.divider,
                  border: current ? Border.all(
                      color: AppColors.primary, width: 2) : null,
                ),
                child: done
                    ? const Icon(Icons.check, size: 14, color: Colors.white)
                    : null,
              ),
              const SizedBox(height: 4),
              Text(_steps[idx].$2,
                  style: TextStyle(
                      fontSize: 9,
                      fontWeight: current ? FontWeight.w700 : FontWeight.normal,
                      color: done ? AppColors.primary : AppColors.textHint)),
            ],
          );
        }),
      ),
    );
  }
}

// ── Order details panel ────────────────────────────────────────────────────────

class _OrderDetails extends StatelessWidget {
  final OrderModel order;
  const _OrderDetails({required this.order});

  @override
  Widget build(BuildContext context) => Container(
    decoration: const BoxDecoration(
      color: AppColors.surface,
      border: Border(top: BorderSide(color: AppColors.divider)),
    ),
    padding: const EdgeInsets.all(16),
    child: SafeArea(
      top: false,
      child: Column(
        children: [
          Row(
            children: [
              const Icon(Icons.location_on_rounded,
                  size: 16, color: AppColors.textSecondary),
              const SizedBox(width: 6),
              Expanded(
                child: Text(order.deliveryAddress,
                    style: const TextStyle(
                        fontSize: 13, color: AppColors.textSecondary),
                    maxLines: 1, overflow: TextOverflow.ellipsis),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.statusColor(order.status).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(order.statusLabel,
                    style: TextStyle(
                        fontSize: 12, fontWeight: FontWeight.w700,
                        color: AppColors.statusColor(order.status))),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('${order.items.length} item${order.items.length == 1 ? '' : 's'}',
                  style: const TextStyle(
                      fontSize: 13, color: AppColors.textSecondary)),
              Text('\$${order.total.toStringAsFixed(2)}',
                  style: const TextStyle(
                      fontSize: 15, fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary)),
            ],
          ),
        ],
      ),
    ),
  );
}
