import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucaya_customer/core/constants/api_constants.dart';
import 'package:lucaya_customer/core/errors/api_exception.dart';
import 'package:lucaya_customer/core/network/api_client.dart';

final paymentServiceProvider = Provider<PaymentService>(
  (ref) => PaymentService(ref.read(apiClientProvider)),
);

class PaymentService {
  final ApiClient _client;
  PaymentService(this._client);

  Future<String> createIntent(int orderId) async {
    try {
      final res = await _client.post(
        ApiConstants.createIntent,
        data: {'order_id': orderId},
      );
      return (res.data as Map<String, dynamic>)['client_secret'] as String;
    } catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  Future<void> createCOD(int orderId) async {
    try {
      await _client.post(
        ApiConstants.cashOnDelivery,
        data: {'order_id': orderId},
      );
    } catch (e) {
      throw ApiException.fromDioError(e);
    }
  }
}
